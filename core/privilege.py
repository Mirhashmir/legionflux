import os
import sys


class PrivilegeManager:
    """Manage optional Linux privilege elevation through PolicyKit."""

    @classmethod
    def is_elevated(cls) -> bool:
        """Return whether the Linux process is running as root."""
        if sys.platform.startswith("linux"):
            return os.geteuid() == 0

        raise NotImplementedError(f"Platform '{sys.platform}' is not supported.")

    @classmethod
    def elevate(cls) -> bool:
        """Restart with elevated privileges if the process is not already root."""
        if cls.is_elevated():
            return True

        # is_elevated already rejects unsupported platforms.
        return cls._elevate_linux()

    @classmethod
    def require(cls) -> None:
        """Require root privileges or raise PermissionError if elevation fails."""
        if not cls.is_elevated() and not cls.elevate():
            raise PermissionError("Administrator/root privileges are required.")

    @staticmethod
    def _application_command() -> list[str]:
        """Reconstruct the command for a packaged or script-based application."""
        if getattr(sys, "frozen", False):
            return [sys.executable, *sys.argv[1:]]

        return [sys.executable, os.path.abspath(sys.argv[0]), *sys.argv[1:]]

    @classmethod
    def _elevate_linux(cls) -> bool:
        """Replace the process with pkexec while forwarding desktop session variables."""
        # Forward only the desktop session variables needed by the Qt application.
        env = []
        for name in (
            "DISPLAY",
            "XAUTHORITY",
            "WAYLAND_DISPLAY",
            "XDG_RUNTIME_DIR",
            "DBUS_SESSION_BUS_ADDRESS",
        ):
            value = os.environ.get(name)
            if value:
                env.append(f"{name}={value}")

        try:
            command = ["pkexec", "env", *env, *cls._application_command()]
            os.execvp("pkexec", command)
        except Exception:
            return False
