from threading import Event, Lock
from time import monotonic
from typing import Any

from PyQt6.QtCore import QObject, QThread, pyqtSignal

from utils.controller import RGBController


class KeyboardWorker(QThread):
    """Own the USB controller and monitor profile changes on a worker thread."""

    connectionChanged = pyqtSignal(bool, str)
    profileApplied = pyqtSignal(str)
    hotkeyPressed = pyqtSignal()
    failed = pyqtSignal(str)

    # All polling, retry and hardware settling intervals are in seconds.
    POLL_INTERVAL = 0.1
    RETRY_INTERVAL = 2.0
    SETTLE_INTERVAL = 0.25
    HOTKEY_RESPONSE_TIMEOUT = 1.0

    def __init__(self, parent: QObject | None = None) -> None:
        """Initialize thread-safe profile state and the shutdown event."""
        super().__init__(parent)
        self._stop_event = Event()
        self._lock = Lock()
        self._profile: dict[str, Any] = {}
        self._revision = 0

    def set_profile(self, profile: dict[str, Any]) -> None:
        """Publish the requested profile and acknowledge a new revision."""
        with self._lock:
            self._profile = dict(profile)
            self._revision += 1

    def stop(self) -> None:
        """Request cooperative worker shutdown."""
        self._stop_event.set()

    def _snapshot(self) -> tuple[int, dict[str, Any]]:
        """Read the current profile and revision under the same lock."""
        with self._lock:
            return self._revision, self._profile

    @staticmethod
    def _signature(profile: dict[str, Any]) -> tuple[Any, ...] | None:
        """Identify hardware-relevant profile values, excluding display metadata."""
        if not profile:
            return None
        return (
            profile["id"], tuple(profile["colors"]),
            profile["effect"], profile["speed"], profile["brightness"],
            profile["wave_direction"],
        )

    def _apply_profile(self, controller: RGBController, profile: dict[str, Any]) -> bool:
        """Write the requested RGB values and wait for the hardware to settle."""
        controller.set_colors(
            profile["colors"], effect=profile["effect"],
            speed=profile["speed"], brightness=profile["brightness"],
            wave_direction=profile["wave_direction"],
        )
        return not self._stop_event.wait(self.SETTLE_INTERVAL)

    def _disconnect(self, controller: RGBController, last_error: str | None) -> None:
        """Release the controller and report cleanup errors when appropriate."""
        try:
            controller.disconnect()
        except Exception as error:
            if not self._stop_event.is_set() and last_error is None:
                self.failed.emit(f"Could not release RGB controller: {error}")

    def run(self) -> None:
        """Maintain the connection and retry after controller failures."""
        controller = RGBController()
        last_error = None

        while not self._stop_event.is_set():
            try:
                controller.connect()
                # Establish a fresh state baseline on every connection.
                state = controller.read_state()
                applied = None
                waiting = None

                while not self._stop_event.is_set():
                    revision, profile = self._snapshot()
                    signature = self._signature(profile)

                    # Wait for the GUI to select the next profile before writing.
                    if waiting is not None:
                        old_revision, deadline = waiting
                        if revision == old_revision and monotonic() < deadline:
                            self._stop_event.wait(self.POLL_INTERVAL)
                            continue
                        waiting = None
                        applied = None

                    if signature != applied:
                        if signature is not None:
                            if not self._apply_profile(controller, profile):
                                break
                            # Our own writes change the device state; establish
                            # a fresh baseline rather than treating that as Fn+Space.
                            state = controller.read_state()
                            self.profileApplied.emit(profile["id"])
                        else:
                            self.profileApplied.emit("")
                            state = controller.read_state()
                        applied = signature

                    # A state change after settling is treated as a profile-cycle request.
                    observed = controller.read_state()
                    self.connectionChanged.emit(True, "Connected")
                    last_error = None
                    if observed != state:
                        state = observed
                        if signature is not None:
                            waiting = (revision, monotonic() + self.HOTKEY_RESPONSE_TIMEOUT)
                            self.hotkeyPressed.emit()

                    self._stop_event.wait(self.POLL_INTERVAL)

            except Exception as error:
                message = str(error) or type(error).__name__
                self.connectionChanged.emit(False, message)
                self.profileApplied.emit("")
                # Avoid repeating the same failure until a successful poll.
                if message != last_error:
                    self.failed.emit(message)
                    last_error = message
            finally:
                self._disconnect(controller, last_error)

            if not self._stop_event.is_set():
                self._stop_event.wait(self.RETRY_INTERVAL)
