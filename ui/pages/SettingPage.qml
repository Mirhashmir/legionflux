import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components/controls"

// Displays the application's theme and startup preferences.
Item {
    id: settingsPageRoot
    objectName: "SettingsPage"
    required property var theme
    readonly property var manager: typeof settingManager !== "undefined" ? settingManager : null
    readonly property bool themeAvailable: manager !== null && typeof manager.theme !== "undefined"
    readonly property bool autoStartAvailable: manager !== null && typeof manager.autoStart !== "undefined"
    readonly property bool startMinimizedAvailable: manager !== null && typeof manager.startMinimized !== "undefined"

    // Stacks the settings header and scrollable preference cards.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Contains the settings page heading.
        RowLayout {
            Layout.fillWidth: true

            // Displays the settings page title.
            Text {
                text: "Settings"
                color: theme.text
                font.pixelSize: 22
                font.bold: true
                Layout.fillWidth: true
            }
        }

        // Allows the preference cards to scroll when space is limited.
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            // Arranges the preference cards vertically.
            ColumnLayout {
                width: parent.width
                spacing: 15

                // Contains the color theme preference.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    color: theme.card
                    radius: 14
                    border.color: theme.border
                    border.width: 1

                    // Aligns the theme label with its dropdown.
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 15

                        // Identifies the application theme preference.
                        Text {
                            text: "Color Theme"
                            color: theme.text
                            font.pixelSize: 15
                            Layout.fillWidth: true
                        }

                        // Selects and persists the light or dark theme.
                        AppComboBox {
                            id: themeCombo
                            theme: settingsPageRoot.theme
                            Layout.preferredWidth: 130
                            Layout.preferredHeight: 30
                            fieldColor: settingsPageRoot.theme.card
                            accentText: true
                            font.pixelSize: 13
                            model: ["Dark Mode", "Light Mode"]
                            enabled: settingsPageRoot.themeAvailable
                            currentIndex: settingsPageRoot.themeAvailable && settingsPageRoot.manager.theme === "Light Mode" ? 1 : 0

                            onActivated: {
                                if (settingsPageRoot.themeAvailable)
                                    settingsPageRoot.manager.theme = currentText
                            }
                        }
                    }
                }

                // Contains the automatic startup preference.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    color: theme.card
                    radius: 14
                    border.color: theme.border
                    border.width: 1

                    // Aligns the startup label with its switch.
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 15

                        // Identifies the automatic startup preference.
                        Text {
                            text: "Auto start"
                            color: theme.text
                            font.pixelSize: 15
                            Layout.fillWidth: true
                        }

                        // Toggles automatic startup through the settings manager.
                        AppSwitch {
                            id: autoStartSwitch
                            theme: settingsPageRoot.theme
                            enabled: settingsPageRoot.autoStartAvailable
                            checked: settingsPageRoot.autoStartAvailable ? settingsPageRoot.manager.autoStart : false

                            onToggled: {
                                if (settingsPageRoot.autoStartAvailable) {
                                    settingsPageRoot.manager.autoStart = checked
                                }
                            }
                        }
                    }
                }

                // Contains the minimized startup preference.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    color: theme.card
                    radius: 14
                    border.color: theme.border
                    border.width: 1

                    // Aligns the minimized startup label with its switch.
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 15

                        // Identifies the minimized startup preference.
                        Text {
                            text: "Start Minimized"
                            color: theme.text
                            font.pixelSize: 15
                            Layout.fillWidth: true
                        }

                        // Toggles whether the application starts with its main window hidden.
                        AppSwitch {
                            id: startMinimizedSwitch
                            theme: settingsPageRoot.theme
                            enabled: settingsPageRoot.startMinimizedAvailable
                            checked: settingsPageRoot.startMinimizedAvailable ? settingsPageRoot.manager.startMinimized : false

                            onToggled: {
                                if (settingsPageRoot.startMinimizedAvailable) {
                                    settingsPageRoot.manager.startMinimized = checked
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
