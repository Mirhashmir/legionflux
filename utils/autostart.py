import os
from collections.abc import Iterable
from pathlib import Path


class Autostart:
    """Manage a per-user XDG autostart desktop entry."""

    def __init__(
        self,
        app_name: str,
        command: Iterable[str | os.PathLike[str]],
        config_home: str | os.PathLike[str] | None = None,
        desktop_id: str | None = None,
    ) -> None:
        """Validate the application command and resolve its autostart entry path."""
        self.app_name = app_name
        self.command = tuple(str(arg) for arg in command)

        if not self.command or not self.command[0]:
            raise ValueError("Autostart command cannot be empty")

        desktop_id = desktop_id or app_name.lower()
        if not desktop_id or any(char in desktop_id for char in ("/", "\\", "\n", "\r")):
            raise ValueError("Invalid desktop entry ID")
        if desktop_id in (".", "..") or "\n" in app_name or "\r" in app_name:
            raise ValueError("Invalid desktop entry")

        if config_home is None:
            # Never infer a desktop user's configuration directory when running as root.
            if os.name == "posix" and os.geteuid() == 0:
                raise PermissionError("Specify the desktop user's configuration directory")
            config_home = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
            if not config_home.is_absolute():
                config_home = Path.home() / ".config"

        self.path = Path(config_home) / "autostart" / f"{desktop_id}.desktop"

    @staticmethod
    def _quote(argument: str) -> str:
        """Quote an Exec argument using desktop-entry escaping, not shell quoting."""
        value = str(argument)
        if any(char in value for char in ("\n", "\r", "\x00")):
            raise ValueError("Invalid desktop entry argument")
        # Escape percent field codes, then apply Exec quoting and desktop-entry escaping.
        value = value.replace("%", "%%")
        escaped = "".join("\\" + char if char in ('\\', '"', '$', '`') else char for char in value)
        return '"' + escaped.replace("\\", "\\\\") + '"'

    def is_enabled(self) -> bool:
        """Return whether the application's autostart entry exists."""
        return self.path.is_file()

    def enable(self) -> None:
        """Create or replace the desktop entry for automatic startup."""
        command = " ".join(self._quote(arg) for arg in self.command)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.path.write_text(
            "[Desktop Entry]\n"
            "Type=Application\n"
            f"Name={self.app_name}\n"
            f"Exec={command}\n"
            "Terminal=false\n"
            "X-GNOME-Autostart-enabled=true\n",
            encoding="utf-8",
        )

    def disable(self) -> None:
        """Remove the desktop entry if it exists."""
        self.path.unlink(missing_ok=True)

    def set_enabled(self, enabled: bool) -> None:
        """Enable or disable automatic startup according to the requested state."""
        if enabled:
            self.enable()
        else:
            self.disable()
