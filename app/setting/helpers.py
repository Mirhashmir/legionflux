import json
import os
import pwd
import subprocess
import sys
from pathlib import Path
from typing import Any

from app.setting.models import SettingModel
from config import settings
from utils.autostart import Autostart


def load_settings() -> SettingModel:
    """Load saved preferences and synchronize the actual autostart state."""
    try:
        model = SettingModel.all().first()
        if model is None:
            model = SettingModel.create()
    except (OSError, ValueError, TypeError) as error:
        if settings.DEBUG:
            print(f"Cannot load settings: {error}")
        model = SettingModel()

    try:
        actual = autostart("status")
        if actual != model.auto_start:
            save_setting(model, "auto_start", actual)
    except (OSError, ValueError, TypeError, LookupError, subprocess.SubprocessError) as error:
        if settings.DEBUG:
            print(f"Cannot read autostart status: {error}")

    return model


def save_setting(model: SettingModel, field: str, value: Any) -> None:
    """Persist one preference and restore its old value if saving fails."""
    previous = getattr(model, field)
    setattr(model, field, value)
    try:
        model.save()
    except (OSError, ValueError, TypeError, LookupError):
        setattr(model, field, previous)
        raise


def autostart(action: str) -> bool:
    """Read or change autostart using the desktop user's privileges."""
    # Installed builds use the stable executable path; source runs keep their interpreter.
    command = [sys.executable]
    if not getattr(sys, "frozen", False):
        command.append(str(settings.BASE_DIR / "main.py"))

    if os.geteuid() != 0:
        return _autostart_as_user(command, action)

    return _autostart_as_root(command, action)


def _autostart_as_user(command: list[str], action: str) -> bool:
    """Manage the desktop entry directly as the current user."""
    entry = Autostart(settings.APP_NAME, command)
    if action == "status":
        return entry.is_enabled()
    entry.set_enabled(action == "enable")
    return action == "enable"


def _autostart_as_root(command: list[str], action: str) -> bool:
    """Run the desktop entry operation under the original user's identity."""
    # pkexec preserves the original user's UID. Perform filesystem
    # operations as that user, never as root in a user-owned directory.
    uid = int(os.environ.get("PKEXEC_UID", "0"))
    if uid <= 0:
        raise PermissionError("Cannot identify the desktop user for autostart.")
    user = pwd.getpwuid(uid)
    config_home = Path(user.pw_dir) / ".config"
    script = (
        "import json, sys\n"
        "from utils.autostart import Autostart\n"
        "name, command, config, action = sys.argv[1:]\n"
        "helper = Autostart(name, json.loads(command), config_home=config)\n"
        "if action != 'status': helper.set_enabled(action == 'enable')\n"
        "print(int(helper.is_enabled()))\n"
    )
    if getattr(sys, "frozen", False):
        raise PermissionError("Elevated autostart requires an unpackaged Python application.")
    result = subprocess.run(
        [sys.executable, "-c", script, settings.APP_NAME,
         json.dumps(command), str(config_home), action],
        cwd=str(settings.BASE_DIR),
        user=uid,
        group=user.pw_gid,
        extra_groups=os.getgrouplist(user.pw_name, user.pw_gid),
        env={"HOME": user.pw_dir, "USER": user.pw_name,
             "LOGNAME": user.pw_name, "PATH": os.defpath},
        capture_output=True,
        text=True,
        check=True,
        timeout=10,
    )
    return result.stdout.strip() == "1"


def update_autostart(model: SettingModel, enabled: bool) -> None:
    """Update the desktop entry and saved preference, rolling back on failure."""
    # Retain the real desktop entry state for rollback.
    previous = autostart("status")
    autostart("enable" if enabled else "disable")
    try:
        save_setting(model, "auto_start", enabled)
    except (OSError, ValueError, TypeError, LookupError):
        try:
            autostart("enable" if previous else "disable")
        except (OSError, ValueError, subprocess.SubprocessError) as error:
            if settings.DEBUG:
                print(f"Could not restore autostart state: {error}")
        raise
