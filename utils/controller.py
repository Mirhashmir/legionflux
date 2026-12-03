from collections.abc import Iterable
from types import TracebackType

import usb.core
import usb.util


class RGBController:
    """Manage the four-zone RGB keyboard through its USB HID interface."""

    VENDOR_ID = 0x048D
    PRODUCT_ID = 0xC973

    # Known four-zone controllers from LegionAura's devices.json.
    # Prefer the original IdeaPad Gaming controller when multiple devices exist.
    SUPPORTED_PRODUCT_IDS = (
        PRODUCT_ID,  # IdeaPad Gaming (2022)
        0xC995,  # Legion Pro (2024)
        0xC994,  # Legion Regular/Slim (2024)
        0xC993,  # Lenovo LOQ (2024)
        0xC985,  # Legion Pro (2023)
        0xC984,  # Legion Slim (2023)
        0xC983,  # Lenovo LOQ (2023)
        0xC975,  # Legion Pro/Regular (2022)
        0xC965,  # Legion Pro/Regular (2021)
        0xC963,  # IdeaPad Gaming (2021)
        0xC955,  # Legion Pro/Regular (2020)
    )

    INTERFACE = 0
    REPORT_VALUE = 0x03CC

    GET_REPORT_TYPE = 0xA1
    GET_REPORT_REQUEST = 0x01
    SET_REPORT_TYPE = 0x21
    SET_REPORT_REQUEST = 0x09
    REPORT_ID = 0xCC
    COLOR_COMMAND = 0x16
    READ_SIZE = 33
    PAYLOAD_SIZE = 32
    HEADER_SIZE = 5
    ZONE_COUNT = 4
    TIMEOUT_MS = 1000

    STATIC_EFFECT = 0x01
    BREATH_EFFECT = 0x03
    WAVE_EFFECT = 0x04
    HUE_EFFECT = 0x06
    SUPPORTED_EFFECTS = (STATIC_EFFECT, BREATH_EFFECT, WAVE_EFFECT, HUE_EFFECT)
    WAVE_RTL_INDEX = 18
    WAVE_LTR_INDEX = 19

    def __init__(self, vendor_id: int = VENDOR_ID, product_id: int | None = None) -> None:
        """Initialize USB selection; omit the product ID for automatic detection."""
        self.vendor_id = vendor_id
        self.product_id = product_id
        self._device: usb.core.Device | None = None
        self._claimed = False
        self._detached = False

    def connect(self) -> None:
        """Find and claim an available controller from the known product IDs."""
        if self._device is not None:
            return

        # An explicit product ID disables automatic selection.
        product_ids = (
            self.SUPPORTED_PRODUCT_IDS if self.product_id is None
            else (self.product_id,)
        )
        last_error = None

        for product_id in product_ids:
            devices = usb.core.find(
                find_all=True, idVendor=self.vendor_id, idProduct=product_id,
            )
            for device in devices:
                try:
                    self._claim_device(device)
                except usb.core.USBError as error:
                    # A busy or inaccessible candidate must not block other devices.
                    last_error = error
                    continue
                return

        if last_error is not None:
            raise RuntimeError(
                f"RGB controller found but could not be opened: {last_error}"
            ) from last_error

        raise LookupError("RGB controller not found")

    def _claim_device(self, device: usb.core.Device) -> None:
        """Claim one candidate and restore its resources if opening fails."""
        self._device = device
        try:
            if device.is_kernel_driver_active(self.INTERFACE):
                device.detach_kernel_driver(self.INTERFACE)
                self._detached = True

            usb.util.claim_interface(device, self.INTERFACE)
            self._claimed = True
        except BaseException:
            self.disconnect()
            raise

    def disconnect(self) -> None:
        """Release USB resources and restore the kernel driver when detached."""
        device = self._device
        if device is None:
            return

        try:
            try:
                if self._claimed:
                    usb.util.release_interface(device, self.INTERFACE)
            finally:
                if self._detached:
                    device.attach_kernel_driver(self.INTERFACE)
        finally:
            try:
                usb.util.dispose_resources(device)
            finally:
                self._device = None
                self._claimed = False
                self._detached = False

    def __enter__(self) -> "RGBController":
        """Connect when entering a context manager."""
        self.connect()
        return self

    def __exit__(
        self,
        exc_type: type[BaseException] | None,
        exc_value: BaseException | None,
        traceback: TracebackType | None,
    ) -> None:
        """Disconnect on context exit, including when an exception occurs."""
        self.disconnect()

    def _require_device(self) -> usb.core.Device:
        """Return the claimed USB device or raise if disconnected."""
        if self._device is None or not self._claimed:
            raise RuntimeError("RGB controller is not connected")
        return self._device

    def read_state(self) -> int:
        """Read the controller's current firmware profile state byte."""
        device = self._require_device()
        data = bytes(device.ctrl_transfer(
            self.GET_REPORT_TYPE, self.GET_REPORT_REQUEST, self.REPORT_VALUE,
            self.INTERFACE, self.READ_SIZE, timeout=self.TIMEOUT_MS,
        ))
        if len(data) < 2 or data[0] != self.REPORT_ID:
            raise RuntimeError("Invalid RGB controller response")
        return data[1]

    @staticmethod
    def build_payload(
        colors: Iterable[str],
        effect: int = STATIC_EFFECT,
        speed: int = 1,
        brightness: int = 2,
        wave_direction: str = "ltr",
    ) -> bytes:
        """Validate RGB settings and encode the fixed-length USB color report."""
        colors = tuple(colors)
        if len(colors) != RGBController.ZONE_COUNT:
            raise ValueError("Exactly four RGB zone colors are required")

        rgb = bytearray()
        for color in colors:
            if not isinstance(color, str):
                raise ValueError("Colors must be hexadecimal RGB strings")
            color = color.removeprefix("#")
            if len(color) != 6 or any(c not in "0123456789abcdefABCDEF" for c in color):
                raise ValueError("Invalid RGB color")
            rgb.extend(bytes.fromhex(color))

        if effect not in RGBController.SUPPORTED_EFFECTS:
            raise ValueError("Unsupported RGB effect")
        if not isinstance(speed, int) or not 1 <= speed <= 4:
            raise ValueError("Speed must be between 1 and 4")
        if not isinstance(brightness, int) or not 0 <= brightness <= 2:
            raise ValueError("Brightness must be between 0 and 2")

        if wave_direction not in ("ltr", "rtl"):
            raise ValueError("Invalid wave direction")

        # Encode the command header, followed by effect-specific data and zero padding.
        header = bytes((RGBController.REPORT_ID, RGBController.COLOR_COMMAND, effect, speed, brightness))
        payload = bytearray(RGBController.PAYLOAD_SIZE)
        payload[:RGBController.HEADER_SIZE] = header
        # Wave and Hue generate their colors in firmware.
        if effect in (RGBController.STATIC_EFFECT, RGBController.BREATH_EFFECT):
            payload[RGBController.HEADER_SIZE:RGBController.HEADER_SIZE + len(rgb)] = rgb
        elif effect == RGBController.WAVE_EFFECT:
            payload[RGBController.WAVE_RTL_INDEX] = int(wave_direction == "rtl")
            payload[RGBController.WAVE_LTR_INDEX] = int(wave_direction == "ltr")
        return bytes(payload)

    def set_colors(
        self,
        colors: Iterable[str],
        effect: int = STATIC_EFFECT,
        speed: int = 1,
        brightness: int = 2,
        wave_direction: str = "ltr",
    ) -> int:
        """Send a color report and return the number of transferred bytes."""
        device = self._require_device()
        payload = self.build_payload(colors, effect, speed, brightness, wave_direction)
        sent = device.ctrl_transfer(
            self.SET_REPORT_TYPE, self.SET_REPORT_REQUEST, self.REPORT_VALUE,
            self.INTERFACE, payload, timeout=self.TIMEOUT_MS,
        )
        if sent != len(payload):
            raise RuntimeError("Incomplete RGB USB transfer")
        return sent
