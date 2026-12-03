import importlib
import os
import sys
from pathlib import Path

from PyQt6.QtCore import QPoint, QUrl
from PyQt6.QtGui import QIcon, QWindow
from PyQt6.QtQml import QQmlApplicationEngine, QQmlComponent
from PyQt6.QtWidgets import QApplication, QMenu, QSystemTrayIcon

from core.privilege import PrivilegeManager

# Load the settings module selected by the environment, or use the default.
settings_module = os.environ.get("APP_SETTINGS", "config.settings")
settings = importlib.import_module(settings_module)


class AppEngine:
    """Bootstrap a configurable PyQt application with QML windows and managers."""

    def __init__(self, argv: list[str] | None = None) -> None:
        """Prepare the platform, application, engine and object references."""
        self.argv = argv if argv is not None else sys.argv
        # Prepare privileges and platform settings before creating Qt objects.
        self._setup_platform()

        # Create the Qt application and its QML engine.
        self.app = QApplication(self.argv)
        self.engine = QQmlApplicationEngine()

        # Forward QML quit requests to the application event loop.
        self.engine.quit.connect(self.app.quit)

        # Keep Python references to managers, windows and the tray icon.
        self._managers_cache = {}
        self.windows = {}
        self.tray_icon = None

    def _setup_platform(self) -> None:
        """Prepare optional privileges and platform defaults before Qt starts."""
        # Request elevated privileges only when enabled in settings.
        if getattr(settings, "PRIVILEGE", False):
            PrivilegeManager.require()

        if sys.platform.startswith("linux"):
            # Default to xcb on Linux without overriding an existing platform choice.
            os.environ.setdefault("QT_QPA_PLATFORM", "xcb")

    def _load_class_from_string(self, class_path: str) -> type:
        """Import a class from a dotted Python path."""
        # Split the dotted class path into its module and class name.
        module_path, class_name = class_path.rsplit('.', 1)
        module = importlib.import_module(module_path)
        return getattr(module, class_name)

    def _resolve_qml_path(self, address: str | Path) -> Path:
        """Resolve a configured QML address to a file path."""
        # Accept Path objects directly or convert dotted addresses into QML paths.
        if isinstance(address, Path):
            return address
        parts = address.split('.')
        return (settings.BASE_DIR / Path(*parts)).with_suffix('.qml')

    def _on_tray_activated(self, reason: QSystemTrayIcon.ActivationReason) -> None:
        """Toggle the custom tray window for supported activation events."""
        # Only regular clicks and context-menu requests toggle the tray window.
        if reason not in (QSystemTrayIcon.ActivationReason.Trigger, QSystemTrayIcon.ActivationReason.Context):
            return

        tray_window = self.windows.get('tray')
        if not tray_window:
            return

        # Hide an already visible tray window.
        if tray_window.isVisible():
            tray_window.hide()
            return

        # Show and activate the tray window at the calculated position.
        tray_window.setPosition(self._tray_position(tray_window))
        tray_window.show()
        tray_window.raise_()
        tray_window.requestActivate()

    def _tray_position(self, tray_window: QWindow) -> QPoint:
        """Calculate the tray window position near the primary screen's panel."""
        w = int(tray_window.width())
        h = int(tray_window.height())

        screen = self.app.primaryScreen()
        full_geo = screen.geometry()
        avail_geo = screen.availableGeometry()

        # Infer the panel edge from the difference between full and available screen geometry.
        insets = {
            'top': avail_geo.top() - full_geo.top(),
            'bottom': full_geo.bottom() - avail_geo.bottom(),
            'left': avail_geo.left() - full_geo.left(),
            'right': full_geo.right() - avail_geo.right(),
        }

        panel_position = max(insets, key=insets.get)
        # Assume a top panel when no screen edge reserves space.
        if insets[panel_position] <= 0:
            panel_position = 'top'

        # Position the window ten pixels inside the available screen edge.
        if panel_position == 'top':
            x = avail_geo.right() - w - 10
            y = avail_geo.top() + 10
        elif panel_position == 'left':
            x = avail_geo.left() + 10
            y = avail_geo.bottom() - h - 10
        else:
            x = avail_geo.right() - w - 10
            y = avail_geo.bottom() - h - 10

        # Clamp the position to the available screen area.
        x = max(avail_geo.left() + 10, min(x, avail_geo.right() - w - 10))
        y = max(avail_geo.top() + 10, min(y, avail_geo.bottom() - h - 10))

        return QPoint(int(x), int(y))

    def setup_constants(self) -> None:
        """Expose application constants and the assets URL to QML."""
        context = self.engine.rootContext()

        # Expose the local assets directory as a QML-compatible URL.
        if hasattr(settings, "ASSETS_DIR"):
            assets_url = QUrl.fromLocalFile(str(settings.ASSETS_DIR)).toString() + "/"
            context.setContextProperty("ASSETS_URL", assets_url)

        # Expose uppercase settings to QML, converting Path values to strings.
        for attr_name in dir(settings):
            if attr_name.isupper() and not attr_name.startswith("_"):
                value = getattr(settings, attr_name)
                if isinstance(value, Path):
                    value = str(value)
                context.setContextProperty(attr_name, value)

    def load_dynamic_managers(self) -> None:
        """Instantiate configured managers and register them in the QML context."""
        # Read each manager's context name and class path from settings.
        context = self.engine.rootContext()
        context_props = getattr(settings, "QML_CONTEXT_PROPERTIES", {})
        for prop_name, class_path in context_props.items():
            try:
                manager_class = self._load_class_from_string(class_path)
                instance = manager_class()

                if hasattr(instance, "setParent"):
                    # Parent Qt managers to the application for consistent object lifetime.
                    instance.setParent(self.app)

                # Retain the Python reference and expose the same instance to QML.
                self._managers_cache[prop_name] = instance
                context.setContextProperty(prop_name, instance)

                if getattr(settings, "DEBUG", False):
                    print(f"✅ Manager Loaded: {prop_name} -> {class_path}")

            except (ImportError, AttributeError) as e:
                # Stop startup if a manager module or class cannot be imported.
                print(f"❌ Failed to load manager '{class_path}': {e}")
                sys.exit(-1)

    def load_ui(self) -> None:
        """Instantiate configured QML windows and link them to the main window."""
        # Create windows from the QML files registered in settings.
        ui_files = getattr(settings, "QML_FILE_ADDRESS", {})
        for win_name, address in ui_files.items():
            qml_path = self._resolve_qml_path(address)

            if not qml_path.exists():
                print(f"❌ QML file missing for '{win_name}': {qml_path}")
                sys.exit(-1)

            # Compile each QML file and instantiate its root object.
            component = QQmlComponent(self.engine, QUrl.fromLocalFile(str(qml_path)))
            window_obj = component.create()

            if not window_obj:
                # Report QML errors before terminating an unsuccessful startup.
                print(f"❌ Failed to load QML '{win_name}':")
                for err in component.errors():
                    print(f"    -> {err.toString()}")
                sys.exit(-1)

            self.windows[win_name] = window_obj

            if getattr(settings, "DEBUG", False):
                print(f"✅ Window Loaded: '{win_name}' -> {qml_path.relative_to(settings.BASE_DIR)}")

        # Show the main window and link it to the other windows.
        for name, window in self.windows.items():
            if name == 'main':
                window.show()
            else:
                window.setProperty("mainWindow", self.windows.get('main'))
                window.hide()

    def setup_tray(self) -> None:
        """Create the system tray icon for the configured custom tray window."""
        # Create a tray icon only when a tray window and application logo are configured.
        if 'tray' not in self.windows or not hasattr(settings, "APP_LOGO"):
            return

        # Keep the application running when its last window closes.
        self.app.setQuitOnLastWindowClosed(False)

        self.tray_icon = QSystemTrayIcon(QIcon(str(settings.APP_LOGO)), self.app)

        # Attach an empty menu and use activation signals to open the custom tray window.
        dummy_menu = QMenu()
        self.tray_icon.setContextMenu(dummy_menu)

        self.tray_icon.activated.connect(self._on_tray_activated)
        self.tray_icon.show()

    def initialize(self) -> QQmlApplicationEngine:
        """Initialize context properties, managers, windows and the tray icon."""
        # Expose constants and managers before creating the UI.
        self.setup_constants()
        self.load_dynamic_managers()
        self.load_ui()
        self.setup_tray()
        return self.engine

    def run(self) -> int:
        """Run the Qt event loop until application exit."""
        # Run the Qt event loop and return its exit code.
        return self.app.exec()


def get_application(argv: list[str] | None = None) -> int:
    """Initialize the application and return its event-loop exit code."""
    # Create, initialize and run the application engine.
    app = AppEngine(argv)
    app.initialize()
    return app.run()
