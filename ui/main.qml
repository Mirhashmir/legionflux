import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components/feedback"
import "components/layout"
import "theme"
import "pages"

// Owns the main application window and coordinates UI interactions.
ApplicationWindow {
    id: mainWindow
    visible: true
    width: 380
    height: 600
    title: APP_NAME

    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint

    // The engine shows the main window during initialization.
    // Apply the saved startup preference once initialization is complete.
    Component.onCompleted: Qt.callLater(function() {
        keyboardManager.setProfile(profileManager.activeProfile)
        if (settingManager.hideOnStartup)
            mainWindow.hide()
    })

    // Provides the shared theme for the main window and its children.
    Theme {
        id: appTheme
        isDark: settingManager.theme === "Dark Mode"
    }

    // Draws the rounded outer surface of the frameless window.
    Rectangle {
        anchors.fill: parent
        anchors.margins: 10
        color: appTheme.bg
        radius: 20
        clip: true

        border.color: appTheme.border
        border.width: 1

        // Stacks the title bar, page content and bottom navigation.
        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Displays the title bar and forwards window actions.
            HeaderBar {
                theme: appTheme
                onMoveRequested: mainWindow.startSystemMove()
                onMinimizeRequested: mainWindow.showMinimized()
                onHideRequested: mainWindow.hide()
                onQuitRequested: Qt.quit()
            }

            // Hosts the active page and handles navigation transitions.
            StackView {
                id: pageRouter
                Layout.fillWidth: true
                Layout.fillHeight: true
                // Creates the default page when the stack is initialized.
                initialItem: Component {
                    // Displays the profile management page at startup.
                    ProfilePage { theme: appTheme }
                }
            }

            // Displays navigation destinations and requests page changes.
            NavigationBar {
                theme: appTheme
                currentPage: pageRouter.currentItem ? pageRouter.currentItem.objectName : ""
                onPageRequested: function(pageFile) {
                    pageRouter.replace(Qt.resolvedUrl("pages/" + pageFile), {theme: appTheme})
                }
            }
        }
    }

    // Displays feedback from settings and other manager operations.
    ToastNotification {
        id: toastNotification
        signalSource: typeof settingManager !== "undefined" ? settingManager : null
        theme: appTheme
    }
    // Coordinates profile changes and profile operation feedback.
    Connections {
        target: profileManager
        // Applies the selected profile through the keyboard manager.
        function onActiveProfileChanged() {
            keyboardManager.setProfile(profileManager.activeProfile)
        }
        // Displays profile operation failures in the toast.
        function onErrorMessage(message) {
            toastNotification.showMessage(message, true)
        }
        // Displays successful profile operations in the toast.
        function onSuccessMessage(message) {
            toastNotification.showMessage(message, false)
        }
    }
    // Handles keyboard hotkeys and controller error feedback.
    Connections {
        target: keyboardManager
        // Advances the profile cycle and acknowledges the hardware hotkey.
        function onNextProfileRequested() {
            if (profileManager.profiles.length > 0)
                profileManager.nextProfile()
            // Also acknowledge the hotkey when only one profile exists.
            keyboardManager.setProfile(profileManager.activeProfile)
        }
        // Displays controller failures while the main window is visible.
        function onErrorMessage(message) {
            if (mainWindow.visible)
                toastNotification.showMessage(message, true)
        }
    }
}
