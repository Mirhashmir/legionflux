from PyQt6.QtCore import QObject, pyqtSignal


class BaseManager(QObject):
    """Base class for QML-facing application managers."""

    errorMessage = pyqtSignal(str)
    successMessage = pyqtSignal(str)
