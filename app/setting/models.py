from dataclasses import dataclass

from config import settings
from core.models import Model


@dataclass
class SettingModel(Model):
    """Persist the application's appearance and startup preferences."""

    # Use the dark palette by default.
    theme: str = "Dark Mode"
    # Start the application automatically at desktop login.
    auto_start: bool = False
    # Hide the main window on startup when a system tray is available.
    start_minimized: bool = False

    class Meta:
        """Configure the JSON storage location."""
        path = settings.STORAGE_DIR / "setting" / "setting.json"
