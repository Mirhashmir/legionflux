import QtQuick
import QtQuick.Controls

// Displays temporary success and error messages above the current page.
Popup {
    id: toastRoot
    anchors.centerIn: Overlay.overlay
    width: Math.min(parent ? parent.width * 0.8 : 280, 280)
    padding: 12
    modal: false
    focus: false
    closePolicy: Popup.CloseOnPressOutside

    property var signalSource: null
    required property var theme
    property color bannerColor: theme.accent

    // Opens a message with the appropriate color and restarts its timer.
    function showMessage(message, isError) {
        toastText.text = message
        toastRoot.bannerColor = isError ? theme.error : theme.accent
        toastRoot.open()
        msgTimer.restart()
    }

    // Listens for feedback signals from the configured manager.
    Connections {
        target: toastRoot.signalSource
        ignoreUnknownSignals: true

        // Displays an error received from the manager.
        function onErrorMessage(message) {
            toastRoot.showMessage(message, true)
        }

        // Displays a success message received from the manager.
        function onSuccessMessage(message) {
            toastRoot.showMessage(message, false)
        }
    }

    // Automatically dismisses the toast after its display interval.
    Timer {
        id: msgTimer
        interval: 2500
        onTriggered: toastRoot.close()
    }

    // Draws the colored notification banner.
    background: Rectangle {
        color: toastRoot.bannerColor
        radius: 12
        border.color: Qt.lighter(toastRoot.bannerColor, 1.2)
        border.width: 1

        // Adds a subtle outline around the notification.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            color: "transparent"
            border.color: Qt.rgba(0, 0, 0, 0.2)
            radius: 14
            z: -1
        }
    }

    // Displays the message with centered, wrapped text.
    contentItem: Text {
        id: toastText
        color: "#FFFFFF"
        font.pixelSize: 12
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }

    // Defines the fade-in transition when the toast opens.
    enter: Transition {
        // Animates opacity from transparent to visible.
        NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 200 }
    }
    // Defines the fade-out transition when the toast closes.
    exit: Transition {
        // Animates opacity from visible to transparent.
        NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 200 }
    }
}
