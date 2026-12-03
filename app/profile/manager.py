from collections.abc import Callable
from dataclasses import asdict
from typing import Any

from PyQt6.QtCore import pyqtProperty, pyqtSignal, pyqtSlot

from app.profile import helpers
from app.profile.models import ProfileModel
from core.manager import BaseManager


class ProfileManager(BaseManager):
    """Expose profile data and profile operations to QML."""

    profilesChanged = pyqtSignal()
    activeProfileChanged = pyqtSignal()

    def __init__(self) -> None:
        """Load the initial profile cache."""
        super().__init__()
        self._profiles: list[ProfileModel] = []
        try:
            self._profiles = helpers.load_profiles()
        except (OSError, ValueError, TypeError, AttributeError) as error:
            self.errorMessage.emit(f"Could not load profiles: {error}")

    @pyqtProperty("QVariantList", notify=profilesChanged)
    def profiles(self) -> list[dict[str, Any]]:
        """Return all cached profiles as QML-compatible dictionaries."""
        return [asdict(profile) for profile in self._profiles]

    @pyqtProperty("QVariantMap", notify=activeProfileChanged)
    def activeProfile(self) -> dict[str, Any]:
        """Return the selected profile, or an empty map if none exists."""
        profile = next((p for p in self._profiles if p.is_active), None)
        return asdict(profile) if profile is not None else {}

    def _run(self, operation: Callable[..., Any], *args: Any) -> bool:
        """Run a helper, refresh the cache and notify QML of changes."""
        previous = self.activeProfile
        try:
            operation(*args)
            self._profiles = helpers.load_profiles()
        except (OSError, ValueError, TypeError, LookupError, AttributeError) as error:
            self.errorMessage.emit(str(error))
            return False

        # Notify active-profile listeners only when the selected data changes.
        self.profilesChanged.emit()
        if previous != self.activeProfile:
            self.activeProfileChanged.emit()
        return True

    @pyqtSlot("QVariantMap", result=bool)
    def createProfile(self, values: dict[str, Any]) -> bool:
        """Create a profile from the editor values."""
        return self._run(helpers.create_profile, values)

    @pyqtSlot(str, "QVariantMap", result=bool)
    def updateProfile(self, profile_id: str, values: dict[str, Any]) -> bool:
        """Update the selected profile's editable fields."""
        return self._run(helpers.update_profile, profile_id, values)

    @pyqtSlot(str, result=bool)
    def deleteProfile(self, profile_id: str) -> bool:
        """Delete a stored profile."""
        return self._run(helpers.delete_profile, profile_id)

    @pyqtSlot(str, result=bool)
    def duplicateProfile(self, profile_id: str) -> bool:
        """Create an independent profile copy."""
        return self._run(helpers.duplicate_profile, profile_id)

    @pyqtSlot(str, result=bool)
    def applyProfile(self, profile_id: str) -> bool:
        """Select a profile for application by the keyboard manager."""
        return self._run(helpers.apply_profile, profile_id)

    @pyqtSlot(result=bool)
    def nextProfile(self) -> bool:
        """Select the next profile in the cycle."""
        return self._run(helpers.next_profile)

    @pyqtSlot(str, int, result=bool)
    def moveProfile(self, profile_id: str, new_index: int) -> bool:
        """Change the profile position in the cycle."""
        return self._run(helpers.move_profile, profile_id, new_index)
