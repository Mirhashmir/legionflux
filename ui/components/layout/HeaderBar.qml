import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../controls"

// Displays the application branding and window controls.
Rectangle {
    id: header
    required property var theme
    signal moveRequested()
    signal minimizeRequested()
    signal hideRequested()
    signal quitRequested()

    Layout.fillWidth: true
    Layout.preferredHeight: 52
    color: "transparent"

    // Defines the shared compact style for title bar buttons.
    component HeaderButton: AppButton {
        theme: header.theme
        variant: "ghost"
        display: AbstractButton.IconOnly
        icon.width: 18
        icon.height: 18
        padding: 6
        Layout.preferredWidth: 32
        Layout.preferredHeight: 32
    }

    // Allows the frameless window to be dragged from the header.
    MouseArea {
        anchors.fill: parent
        onPressed: header.moveRequested()
    }

    // Arranges the logo, title and window actions horizontally.
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 6

        // Displays the application logo.
        Image {
            source: ASSETS_URL + "images/logo.svg"
            sourceSize.width: 26
            sourceSize.height: 26
            fillMode: Image.PreserveAspectFit
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26
        }
        // Displays the application name and fills the remaining space.
        Text {
            text: APP_NAME
            color: header.theme.text
            font.pixelSize: 14
            font.bold: true
            Layout.fillWidth: true
        }
        // Requests minimization of the main window.
        HeaderButton {
            icon.source: ASSETS_URL + "icons/minimize.svg"
            onClicked: header.minimizeRequested()
        }
        // Requests hiding the main window without quitting.
        HeaderButton {
            icon.source: ASSETS_URL + "icons/eye-off.svg"
            onClicked: header.hideRequested()
        }
        // Requests application shutdown.
        HeaderButton {
            variant: "ghost-danger"
            icon.source: ASSETS_URL + "icons/close.svg"
            onClicked: header.quitRequested()
        }
    }
}
