import QtQuick
import QtQuick.Layouts

// Displays application version information and developer credits.
Item {
    id: infoPageRoot
    objectName: "InfoPage"
    required property var theme

    // Arranges the branding, version and developer details vertically.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Displays the application logo at the top of the page.
        Image {
            source: ASSETS_URL + "images/logo.svg"
            sourceSize.width: 100
            sourceSize.height: 100
            fillMode: Image.PreserveAspectFit
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 100
            Layout.preferredHeight: 100
            Layout.bottomMargin: 10
        }

        // Displays the application name.
        Text {
            text: APP_NAME
            color: theme.text
            font.pixelSize: 22
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        // Displays the version supplied by application configuration.
        Text {
            text: "Version " + APP_VERSION
            color: theme.subText
            font.pixelSize: 14
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 20
        }

        // Contains the developer information in a themed card.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 110
            color: theme.card
            radius: 12
            border.color: theme.border
            border.width: 2

            // Centers the developer details within the card.
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8

                // Displays the developer credit.
                Text {
                    text: "Developed by Mirhashmi"
                    color: theme.accent
                    font.pixelSize: 16
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                // Displays the developer role and academic field.
                Text {
                    text: "Full Stack Developer | Computer Engineering"
                    color: theme.subText
                    font.pixelSize: 12
                    Layout.alignment: Qt.AlignHCenter
                }

                // Displays the contact email as a clickable link.
                Text {
                    text: "Email: mirhashmi.ir@gmail.com"
                    color: "#4095D6"
                    font.pixelSize: 13
                    font.underline: true
                    Layout.alignment: Qt.AlignHCenter

                    // Opens the default email client when the address is clicked.
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Qt.openUrlExternally("mailto:mirhashmi.ir@gmail.com")
                    }
                }
            }
        }
    }
}
