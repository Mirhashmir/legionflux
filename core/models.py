import json
import os
import stat
import tempfile
from dataclasses import asdict, fields, is_dataclass
from pathlib import Path
from threading import RLock
from typing import Any, TypeVar
from uuid import uuid4


BASE_DIR = Path(__file__).resolve().parent.parent
# The lock coordinates threads within this process, not separate processes.
LOCK = RLock()
ModelT = TypeVar("ModelT", bound="Model")


class QuerySet(list):
    """In-memory collection of model instances with basic query helpers."""

    def filter(self, **kwargs: Any) -> "QuerySet":
        """Return objects matching every supplied field value."""
        return QuerySet(
            obj for obj in self
            if all(
                hasattr(obj, key) and getattr(obj, key) == value
                for key, value in kwargs.items()
            )
        )

    def first(self) -> Any | None:
        """Return the first matching object, or None for an empty collection."""
        return self[0] if self else None

    def last(self) -> Any | None:
        """Return the last matching object, or None for an empty collection."""
        return self[-1] if self else None


class Model:
    """Dataclass-based model backed by a JSON list at Meta.path."""

    @classmethod
    def _path(cls) -> Path:
        """Resolve the configured storage path relative to the project if needed."""
        path = Path(cls.Meta.path)
        return path if path.is_absolute() else BASE_DIR / path

    @classmethod
    def _pk(cls) -> str:
        """Use Meta.pk, the id field, or an internal _id as the primary key."""
        names = {field.name for field in fields(cls)}
        return getattr(
            cls.Meta, "pk",
            "id" if "id" in names else "_id",
        )

    @classmethod
    def _read(cls) -> list[dict[str, Any]]:
        """Read the JSON records, returning an empty list for missing storage."""
        path = cls._path()

        if not path.exists() or path.stat().st_size == 0:
            return []

        with path.open("r", encoding="utf-8") as file:
            data = json.load(file)

        if not isinstance(data, list):
            raise ValueError("JSON storage must be a list")

        return data

    @classmethod
    def _write(cls, data: list[dict[str, Any]]) -> None:
        """Atomically replace JSON storage; callers coordinate writes with LOCK."""
        path = cls._path()
        path.parent.mkdir(parents=True, exist_ok=True)
        existing = path.stat() if path.exists() else None
        temp_path = None

        try:
            # Write in the destination directory so replacement stays on the same filesystem.
            with tempfile.NamedTemporaryFile(
                mode="w",
                encoding="utf-8",
                dir=path.parent,
                delete=False,
            ) as file:
                temp_path = file.name
                json.dump(data, file, ensure_ascii=False, indent=2)
                file.flush()

                # Preserve file permissions and the intended owner when running as root.
                if os.name == "posix":
                    if os.geteuid() == 0:
                        owner = existing or path.parent.stat()
                        project_owner = BASE_DIR.stat()
                        if project_owner.st_uid != 0:
                            owner = project_owner
                        os.fchown(file.fileno(), owner.st_uid, owner.st_gid)

                    os.fchmod(
                        file.fileno(),
                        stat.S_IMODE(existing.st_mode) if existing else 0o600,
                    )

                os.fsync(file.fileno())

            # Replace the destination only after flushing and syncing the temporary file.
            os.replace(temp_path, path)

        finally:
            if temp_path and os.path.exists(temp_path):
                os.unlink(temp_path)

    @classmethod
    def all(cls) -> QuerySet:
        """Load all stored rows as model instances and retain their saved identities."""
        if not is_dataclass(cls):
            raise TypeError("Model must be a dataclass")

        result = QuerySet()
        pk = cls._pk()

        with LOCK:
            rows = cls._read()

        for row in rows:
            obj = cls(**{
                field.name: row[field.name]
                for field in fields(cls)
                if field.init and field.name in row
            })
            obj._saved_pk = row.get(pk)
            result.append(obj)

        return result

    @classmethod
    def filter(cls, **kwargs: Any) -> QuerySet:
        """Return all stored models matching the supplied field values."""
        return cls.all().filter(**kwargs)

    @classmethod
    def get(cls: type[ModelT], **kwargs: Any) -> ModelT:
        """Return exactly one matching model or raise LookupError."""
        result = cls.filter(**kwargs)

        if len(result) != 1:
            raise LookupError(
                f"Expected one {cls.__name__}, found {len(result)}"
            )

        return result[0]

    @classmethod
    def clear(cls) -> None:
        """Remove every stored record under the process-local lock."""
        with LOCK:
            cls._write([])

    @classmethod
    def create(cls: type[ModelT], **kwargs: Any) -> ModelT:
        """Instantiate and persist a new model."""
        return cls(**kwargs).save()

    def save(self: ModelT) -> ModelT:
        """Insert or update this instance while preserving its stored identity."""
        cls = type(self)
        pk = cls._pk()
        # Use the saved key to locate the original row even if its primary key changes.
        previous = getattr(self, "_saved_pk", None)

        data = asdict(self)

        if pk == "_id":
            key = previous or str(uuid4())
            data["_id"] = key
        else:
            key = data.get(pk)

            if key is None and pk == "id":
                key = str(uuid4())
                setattr(self, "id", key)
                data["id"] = key

            if key is None or key == "":
                raise ValueError(f"{pk} cannot be empty")

        with LOCK:
            rows = cls._read()

            index = next(
                (
                    i for i, row in enumerate(rows)
                    if previous is not None
                    and row.get(pk) == previous
                ),
                None,
            )

            if previous is not None and index is None:
                raise LookupError("Record no longer exists")

            if any(
                row.get(pk) == key
                for i, row in enumerate(rows)
                if i != index
            ):
                raise ValueError(f"Duplicate primary key: {key}")

            if index is None:
                rows.append(data)
            else:
                rows[index] = data

            cls._write(rows)
            self._saved_pk = key

        return self

    def delete(self) -> None:
        """Remove this instance by its saved primary key."""
        cls = type(self)
        pk = cls._pk()
        key = getattr(self, "_saved_pk", None)

        if key is None:
            raise ValueError("Model has not been saved")

        with LOCK:
            rows = cls._read()
            remaining = [
                row for row in rows
                if row.get(pk) != key
            ]

            if len(remaining) == len(rows):
                raise LookupError("Record does not exist")

            cls._write(remaining)

        self._saved_pk = None
