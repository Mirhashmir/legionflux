from pathlib import Path

# Root directory of the application project.
BASE_DIR = Path(__file__).resolve().parent.parent

# Enable diagnostic startup and error messages.
DEBUG = True
# Request root privileges during application startup when enabled.
PRIVILEGE = False

# Directory for persistent application data, outside the installed program.
STORAGE_DIR = Path.home() / ".config" / "legionflux" / "storage"
# Directory containing shared icons and images.
ASSETS_DIR = BASE_DIR / "assets"
# Directory containing QML windows and components.
UI_DIR = BASE_DIR / "ui"

# Application display name.
APP_NAME = "LegionFlux"
# Current application version.
APP_VERSION = "1.0.0"
# Application logo used by the UI and system tray.
APP_LOGO = ASSETS_DIR / "images" / "logo.svg"

# Map window names to their dotted QML file addresses.
QML_FILE_ADDRESS = {
    'main': 'ui.main',
    'tray': 'ui.tray',
}

# Map QML context names to dynamically loaded manager classes.
QML_CONTEXT_PROPERTIES = {
    "settingManager": "app.setting.manager.SettingManager",
    "profileManager": "app.profile.manager.ProfileManager",
    "keyboardManager": "app.keyboard.manager.KeyboardManager",
}
