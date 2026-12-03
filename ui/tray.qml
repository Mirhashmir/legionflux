import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components/controls"
import "components/profile"
import "theme"

// Hosts the compact system tray window and quick profile actions.
Window {
    id: trayWin
    objectName: "trayWindow"
    width: 288
    height: content.implicitHeight + 24
    visible: false
    color: "transparent"
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint

    property var mainWindow: null
    // Provides the tray theme using the same palette as the main window.
    Theme {
        id: appTheme
        isDark: settingManager.theme === "Dark Mode"
    }
    property string actionError: ""
    readonly property bool connecting: keyboardManager.statusMessage === "Connecting..."
    readonly property color statusColor: keyboardManager.connected ? appTheme.accent
                                         : connecting ? appTheme.subText : appTheme.error
    readonly property string statusText: keyboardManager.connected ? "Connected"
                                        : connecting ? "Connecting" : "Disconnected"
    readonly property bool mainWindowOpen: mainWindow !== null && mainWindow.visible
                                           && mainWindow.visibility !== Window.Minimized

    // Hides the tray when it loses focus.
    onActiveChanged: {
        if (!active)
            hide()
    }

    // Scrolls the list to the selected profile when the tray opens.
    onVisibleChanged: {
        if (visible) {
            Qt.callLater(function() {
                if (!trayWin.visible)
                    return
                const profiles = profileManager.profiles
                for (let i = 0; i < profiles.length; i++) {
                    if (profiles[i].is_active) {
                        profileList.positionViewAtIndex(i, ListView.Contain)
                        break
                    }
                }
            })
        }
    }

    // Defines a thin divider between tray sections.
    component Separator: Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: appTheme.border
    }

    // Draws the rounded tray surface and border.
    Rectangle {
        anchors.fill: parent
        color: appTheme.card
        radius: 14
        border.color: appTheme.border
        border.width: 1

        // Stacks connection status, profile selection and window actions.
        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            // Aligns the application branding with controller status.
            RowLayout {
                Layout.fillWidth: true
                spacing: 7
                // Displays the application logo in the tray header.
                Image {
                    source: ASSETS_URL + "images/logo.svg"
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    fillMode: Image.PreserveAspectFit
                }
                // Displays the application name next to the status indicator.
                Text {
                    text: APP_NAME
                    color: appTheme.text
                    font.pixelSize: 14
                    font.bold: true
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                // Contains the controller connection status badge.
                Rectangle {
                    Layout.preferredWidth: connectionLabel.implicitWidth + 30
                    Layout.preferredHeight: 24
                    radius: 7
                    color: Qt.rgba(trayWin.statusColor.r, trayWin.statusColor.g, trayWin.statusColor.b, 0.10)
                    border.width: 1
                    border.color: Qt.rgba(trayWin.statusColor.r, trayWin.statusColor.g, trayWin.statusColor.b, 0.28)

                    // Aligns the status dot with the connection label.
                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 5
                        // Indicates the current controller connection state by color.
                        Rectangle {
                            Layout.preferredWidth: 7
                            Layout.preferredHeight: 7
                            radius: 4
                            color: trayWin.statusColor
                        }
                        // Displays the current connection status.
                        Text {
                            id: connectionLabel
                            text: trayWin.statusText
                            color: trayWin.statusColor
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            // Displays controller errors when the device is disconnected.
            Text {
                Layout.fillWidth: true
                visible: !keyboardManager.connected && !trayWin.connecting
                text: keyboardManager.statusMessage
                color: appTheme.subText
                font.pixelSize: 11
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            // Displays temporary profile operation errors within the tray.
            Text {
                visible: trayWin.actionError.length > 0
                Layout.fillWidth: true
                text: trayWin.actionError
                color: appTheme.error
                font.pixelSize: 11
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            // Separates connection feedback from the profile list.
            Separator {}

            // Aligns the profile list heading with its item count.
            RowLayout {
                Layout.fillWidth: true
                // Labels the profile selection section.
                Text {
                    text: "Profiles"
                    color: appTheme.text
                    font.pixelSize: 12
                    font.bold: true
                    Layout.fillWidth: true
                }
                // Displays the number of saved profiles.
                Text {
                    text: profileManager.profiles.length
                    color: appTheme.subText
                    font.pixelSize: 11
                }
            }

            // Displays an empty state when no profiles are available.
            Text {
                visible: profileList.count === 0
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                text: "No profiles yet"
                color: appTheme.subText
                font.pixelSize: 12
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }

            // Lists saved profiles with scrolling after four visible rows.
            ListView {
                id: profileList
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(count, 4) * 38 + Math.max(0, Math.min(count, 4) - 1) * spacing
                visible: count > 0
                clip: true
                spacing: 5
                boundsBehavior: Flickable.StopAtBounds
                model: profileManager.profiles
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                // Connects each tray profile row to the hardware state and selection action.
                delegate: TrayProfileItem {
                    id: trayProfile
                    theme: appTheme
                    width: profileList.width - (profileList.count > 4 ? 7 : 0)
                    applied: keyboardManager.connected && keyboardManager.appliedProfileId === trayProfile.modelData.id
                    onSelectRequested: profileManager.applyProfile(trayProfile.modelData.id)
                }
            }

            // Separates profile selection from the tray action buttons.
            Separator {}

            // Advances to the next saved profile.
            AppButton {
                theme: appTheme
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                text: "Next profile"
                icon.source: ASSETS_URL + "icons/arrow-right.svg"
                enabled: profileList.count > 1
                onClicked: profileManager.nextProfile()
            }

            // Arranges the window visibility and exit actions horizontally.
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                // Shows or hides the main application window.
                AppButton {
                    theme: appTheme
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    text: trayWin.mainWindowOpen ? "Hide Window" : "Open Window"
                    icon.source: ASSETS_URL + (trayWin.mainWindowOpen ? "icons/eye-off.svg" : "icons/eye.svg")
                    onClicked: {
                        if (!mainWindow)
                            return
                        const wasOpen = trayWin.mainWindowOpen
                        trayWin.hide()
                        if (wasOpen) {
                            mainWindow.hide()
                        } else {
                            mainWindow.showNormal()
                            mainWindow.raise()
                            mainWindow.requestActivate()
                        }
                    }
                }

                // Exits the application from the tray.
                AppButton {
                    theme: appTheme
                    Layout.preferredWidth: 76
                    Layout.preferredHeight: 34
                    text: "Exit"
                    variant: "danger"
                    icon.source: ASSETS_URL + "icons/power.svg"
                    onClicked: Qt.quit()
                }
            }
        }
    }

    // Listens for errors from profile operations.
    Connections {
        target: profileManager
        // Shows an operation error while the tray is visible.
        function onErrorMessage(message) {
            if (trayWin.visible) {
                trayWin.actionError = message
                errorTimer.restart()
            }
        }
    }

    // Clears the tray error message after its display interval.
    Timer {
        id: errorTimer
        interval: 3000
        onTriggered: trayWin.actionError = ""
    }
}
