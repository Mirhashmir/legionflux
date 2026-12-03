from dataclasses import asdict
from typing import Any
from uuid import uuid4

from app.profile.models import ProfileModel
from core.models import LOCK


ALLOWED_FIELDS = frozenset({"name", "colors", "effect", "speed", "brightness", "wave_direction"})
ZONE_COUNT = 4
HEX_DIGITS = "0123456789abcdefABCDEF"
LIGHTING_CHOICES = (
    ("effect", (1, 3, 4, 6)),
    ("speed", (1, 2, 3, 4)),
    ("brightness", (0, 1, 2)),
)


def load_profiles() -> list[ProfileModel]:
    """Load stored profiles in their saved cycle order."""
    return sorted(ProfileModel.all(), key=lambda profile: profile.order)


def _find(profiles: list[ProfileModel], profile_id: str) -> ProfileModel:
    """Find a profile by its identifier or raise LookupError."""
    for profile in profiles:
        if profile.id == profile_id:
            return profile
    raise LookupError("Profile not found")


def _validate_name(name: Any) -> str:
    """Require a nonempty name and remove surrounding whitespace."""
    if not isinstance(name, str) or not name.strip():
        raise ValueError("Profile name cannot be empty")
    return name.strip()


def _validate_colors(colors: Any) -> list[str]:
    """Validate four HEX colors and normalize them to uppercase."""
    if not isinstance(colors, (list, tuple)) or len(colors) != ZONE_COUNT:
        raise ValueError("Exactly four colors are required")

    normalized = []
    for color in colors:
        if not isinstance(color, str):
            raise ValueError("Invalid RGB color")
        color = color.removeprefix("#")
        if len(color) != 6 or any(c not in HEX_DIGITS for c in color):
            raise ValueError("Invalid RGB color")
        normalized.append(color.upper())
    return normalized


def _validate_lighting(values: dict[str, Any]) -> None:
    """Check supplied effect, speed and brightness values."""
    for key, choices in LIGHTING_CHOICES:
        if key in values and (type(values[key]) is not int or values[key] not in choices):
            raise ValueError(f"Invalid {key}")


def _validate(values: dict[str, Any]) -> dict[str, Any]:
    """Validate only supplied editable fields without modifying the input."""
    if set(values) - ALLOWED_FIELDS:
        raise ValueError("Unknown profile field")

    values = dict(values)
    if "name" in values:
        values["name"] = _validate_name(values["name"])
    if "colors" in values:
        values["colors"] = _validate_colors(values["colors"])
    _validate_lighting(values)
    if "wave_direction" in values and values["wave_direction"] not in ("ltr", "rtl"):
        raise ValueError("Invalid wave direction")

    return values


def _save_profiles(profiles: list[ProfileModel], active_id: str | None = None) -> list[ProfileModel]:
    """Persist contiguous ordering and active selection in one write."""
    # Order and active selection are persisted together in one atomic write.
    if profiles and active_id is None:
        active_id = next((p.id for p in profiles if p.is_active), profiles[0].id)

    for index, profile in enumerate(profiles):
        profile.order = index
        profile.is_active = profile.id == active_id

    ProfileModel._write([asdict(profile) for profile in profiles])
    return profiles


def create_profile(values: dict[str, Any]) -> str:
    """Append a new profile and return its identifier."""
    values = _validate(values)
    with LOCK:
        profiles = load_profiles()
        profile = ProfileModel(id=str(uuid4()), **values)
        profiles.append(profile)
        _save_profiles(profiles)
        return profile.id


def update_profile(profile_id: str, values: dict[str, Any]) -> str:
    """Update editable fields while retaining the profile identifier."""
    values = _validate(values)
    with LOCK:
        profiles = load_profiles()
        profile = _find(profiles, profile_id)
        for key, value in values.items():
            setattr(profile, key, value)
        _save_profiles(profiles)
        return profile.id


def delete_profile(profile_id: str) -> None:
    """Delete a profile and select the next one if it was active."""
    with LOCK:
        profiles = load_profiles()
        profile = _find(profiles, profile_id)
        index = profiles.index(profile)
        profiles.remove(profile)
        # Continue from the deleted position, wrapping when it was the last item.
        active_id = profiles[index % len(profiles)].id if profile.is_active and profiles else None
        _save_profiles(profiles, active_id)


def duplicate_profile(profile_id: str) -> str:
    """Insert an independent copy with a unique copy name."""
    with LOCK:
        profiles = load_profiles()
        original = _find(profiles, profile_id)
        # Allocate a copy name without altering existing profiles.
        names = {profile.name for profile in profiles}
        name = f"{original.name} Copy"
        suffix = 2
        while name in names:
            name = f"{original.name} Copy {suffix}"
            suffix += 1

        profile = ProfileModel(
            id=str(uuid4()),
            name=name,
            colors=list(original.colors),
            effect=original.effect,
            speed=original.speed,
            brightness=original.brightness,
            wave_direction=original.wave_direction,
        )
        profiles.insert(profiles.index(original) + 1, profile)
        _save_profiles(profiles)
        return profile.id


def apply_profile(profile_id: str) -> str:
    """Persist the selected profile as the active one."""
    with LOCK:
        profiles = load_profiles()
        _find(profiles, profile_id)
        _save_profiles(profiles, profile_id)
        return profile_id


def next_profile() -> str:
    """Advance to the next profile, wrapping at the end of the cycle."""
    with LOCK:
        profiles = load_profiles()
        if not profiles:
            raise LookupError("No profiles available")
        index = next((i for i, profile in enumerate(profiles) if profile.is_active), -1)
        profile = profiles[(index + 1) % len(profiles)]
        _save_profiles(profiles, profile.id)
        return profile.id


def move_profile(profile_id: str, new_index: int) -> None:
    """Move a profile to a valid position in the cycle."""
    with LOCK:
        profiles = load_profiles()
        profile = _find(profiles, profile_id)
        if not 0 <= new_index < len(profiles):
            raise ValueError("Invalid profile position")
        profiles.remove(profile)
        profiles.insert(new_index, profile)
        _save_profiles(profiles)
