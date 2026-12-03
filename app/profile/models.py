from dataclasses import dataclass, field

from config import settings
from core.models import Model


@dataclass
class ProfileModel(Model):
    """Persist a named four-zone RGB lighting profile."""

    # User-defined profile label and stable identifier.
    name: str
    id: str | None = None
    # Store four RGB colors as six-digit HEX strings without a prefix.
    colors: list[str] = field(default_factory=lambda: ["FFFFFF"] * 4)
    # Lighting effect, animation speed and brightness defaults.
    effect: int = 1
    speed: int = 1
    brightness: int = 2
    # Position in the profile cycle and current selection state.
    order: int = 0
    is_active: bool = False
    # Direction of the firmware-generated Wave effect.
    wave_direction: str = "ltr"

    class Meta:
        """Configure the JSON storage location."""
        path = settings.STORAGE_DIR / "profile" / "profiles.json"
