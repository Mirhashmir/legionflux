from typing import Any

from PyQt6.QtCore import QCoreApplication, pyqtProperty, pyqtSignal, pyqtSlot

from app.keyboard.helpers import KeyboardWorker
from core.manager import BaseManager


class KeyboardManager(BaseManager):
    """Bridge the keyboard worker's state and signals to QML."""

    connectionChanged = pyqtSignal()
    appliedProfileChanged = pyqtSignal()
    nextProfileRequested = pyqtSignal()

    def __init__(self) -> None:
        """Create the worker and connect its signals and shutdown hook."""
        super().__init__()
        self._connected = False
        self._status = "Connecting..."
        self._applied_id = ""
        self._worker = KeyboardWorker(self)
        self._worker.connectionChanged.connect(self._update_connection)
        self._worker.profileApplied.connect(self._update_applied)
        self._worker.hotkeyPressed.connect(self.nextProfileRequested)
        self._worker.failed.connect(self._report_error)
        QCoreApplication.instance().aboutToQuit.connect(self.shutdown)

    @pyqtProperty(bool, notify=connectionChanged)
    def connected(self) -> bool:
        """Return whether the USB controller is connected."""
        return self._connected

    @pyqtProperty(str, notify=connectionChanged)
    def statusMessage(self) -> str:
        """Return the latest controller connection status."""
        return self._status

    @pyqtProperty(str, notify=appliedProfileChanged)
    def appliedProfileId(self) -> str:
        """Return the identifier of the last applied hardware profile."""
        return self._applied_id

    @pyqtSlot("QVariantMap")
    def setProfile(self, profile: dict[str, Any]) -> None:
        """Publish a profile to the worker and start it if needed."""
        self._worker.set_profile(profile)
        if not self._worker.isRunning():
            self._worker.start()

    @pyqtSlot(bool, str)
    def _update_connection(self, connected: bool, message: str) -> None:
        """Notify QML only when the connection state or message changes."""
        if (connected, message) != (self._connected, self._status):
            self._connected = connected
            self._status = message
            self.connectionChanged.emit()

    @pyqtSlot(str)
    def _update_applied(self, profile_id: str) -> None:
        """Notify QML when the applied profile identifier changes."""
        if profile_id != self._applied_id:
            self._applied_id = profile_id
            self.appliedProfileChanged.emit()

    @pyqtSlot(str)
    def _report_error(self, message: str) -> None:
        """Forward controller errors to the application feedback signal."""
        self.errorMessage.emit(f"RGB controller: {message}")

    @pyqtSlot()
    def shutdown(self) -> None:
        """Stop the worker and wait for it to release USB resources."""
        self._worker.stop()
        self._worker.wait()
