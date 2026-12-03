import subprocess

from PyQt6.QtCore import pyqtProperty, pyqtSignal
from PyQt6.QtWidgets import QSystemTrayIcon

from app.setting.helpers import load_settings, save_setting, update_autostart
from core.manager import BaseManager


class SettingManager(BaseManager):
    """Expose persisted application preferences to QML."""

    themeChanged = pyqtSignal()
    autoStartChanged = pyqtSignal()
    startMinimizedChanged = pyqtSignal()

    def __init__(self) -> None:
        """Load the current preferences when the manager is created."""
        super().__init__()
        self._settings = load_settings()

    @pyqtProperty(str, notify=themeChanged)
    def theme(self) -> str:
        """Return the selected color theme."""
        return self._settings.theme

    @theme.setter
    def theme(self, value: str) -> None:
        """Validate and persist a new color theme."""
        if value == self.theme or value not in ("Dark Mode", "Light Mode"):
            return
        try:
            save_setting(self._settings, "theme", value)
        except (OSError, ValueError, TypeError, LookupError) as error:
            self.errorMessage.emit(f"Could not save theme: {error}")
        self.themeChanged.emit()

    @pyqtProperty(bool, notify=autoStartChanged)
    def autoStart(self) -> bool:
        """Return the current autostart preference."""
        return self._settings.auto_start

    @autoStart.setter
    def autoStart(self, value: bool) -> None:
        """Synchronize the desktop entry and saved autostart preference."""
        if value == self.autoStart:
            return
        try:
            update_autostart(self._settings, value)
        except (OSError, ValueError, TypeError, LookupError, subprocess.SubprocessError) as error:
            self.errorMessage.emit(f"Could not update autostart: {error}")
        else:
            self.successMessage.emit("Autostart enabled." if value else "Autostart disabled.")
        self.autoStartChanged.emit()

    @pyqtProperty(bool, notify=startMinimizedChanged)
    def startMinimized(self) -> bool:
        """Return whether the main window should start hidden."""
        return self._settings.start_minimized

    @startMinimized.setter
    def startMinimized(self, value: bool) -> None:
        """Persist the minimized startup preference."""
        if value == self.startMinimized:
            return
        try:
            save_setting(self._settings, "start_minimized", value)
        except (OSError, ValueError, TypeError, LookupError) as error:
            self.errorMessage.emit(f"Could not save startup preference: {error}")
        self.startMinimizedChanged.emit()

    @pyqtProperty(bool, constant=True)
    def hideOnStartup(self) -> bool:
        """Hide on startup only when the system tray can restore the window."""
        return self.startMinimized and QSystemTrayIcon.isSystemTrayAvailable()
