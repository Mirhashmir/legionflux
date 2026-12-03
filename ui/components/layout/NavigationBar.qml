import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../controls"

// Displays the bottom navigation and emits page change requests.
Item {
    id: navigation
    required property var theme
    required property string currentPage
    signal pageRequested(string pageFile)

    Layout.fillWidth: true
    Layout.preferredHeight: 80

    // Draws the rounded navigation panel.
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.94
        height: 56
        color: navigation.theme.card
        radius: 15
        border.color: navigation.theme.border
        border.width: 1

        // Distributes the navigation buttons across the panel.
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 8

            // Creates one navigation button for each available page.
            Repeater {
                model: [
                    {name: "ProfilePage", file: "ProfilePage.qml", icon: "keyboard.svg"},
                    {name: "InfoPage", file: "InfoPage.qml", icon: "info.svg"},
                    {name: "SettingsPage", file: "SettingPage.qml", icon: "settings.svg"}
                ]
                // Displays a page icon and highlights the current destination.
                AppButton {
                    required property var modelData
                    theme: navigation.theme
                    variant: navigation.currentPage === modelData.name ? "ghost-selected" : "ghost"
                    cornerRadius: 11
                    icon.source: ASSETS_URL + "icons/" + modelData.icon
                    icon.width: 22
                    icon.height: 22
                    display: AbstractButton.IconOnly
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    onClicked: {
                        if (navigation.currentPage !== modelData.name)
                            navigation.pageRequested(modelData.file)
                    }
                }
            }
        }
    }
}
