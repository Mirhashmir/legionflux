import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Controls.impl
import QtQuick.Layouts

// Displays a compact selectable profile row in the system tray.
Basic.Button {
    id: profileButton
    required property var theme
    required property bool applied
    signal selectRequested()
    required property var modelData
    height: 38
    padding: 8
    hoverEnabled: true
    Accessible.name: modelData.name
    readonly property bool selected: modelData.is_active

    // Aligns the applied indicator, profile name and RGB preview.
    contentItem: RowLayout {
        spacing: 8
        // Shows whether the profile is selected or applied to hardware.
        Rectangle {
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            radius: 5
            color: profileButton.applied ? profileButton.theme.accent : "transparent"
            border.width: 1
            border.color: profileButton.selected ? profileButton.theme.accent : profileButton.theme.border

            // Marks a profile that has been applied to the connected keyboard.
            IconImage {
                anchors.centerIn: parent
                color: profileButton.theme.accentForeground
                source: ASSETS_URL + "icons/check.svg"
                width: 12
                height: 12
                visible: profileButton.applied
            }
            // Marks a selected profile that has not yet been applied.
            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: profileButton.theme.accent
                visible: profileButton.selected && !profileButton.applied
            }
        }
        // Displays the profile name and highlights its selected state.
        Text {
            Layout.fillWidth: true
            text: profileButton.modelData.name
            elide: Text.ElideRight
            font.pixelSize: 13
            font.weight: profileButton.selected ? Font.DemiBold : Font.Normal
            color: profileButton.selected ? profileButton.theme.accent : profileButton.theme.text
        }
        // Shows compact swatches of the four RGB zone colors.
        ColorPreview {
            theme: profileButton.theme
            visible: profileButton.modelData.effect === 1 || profileButton.modelData.effect === 3
            colors: profileButton.modelData.colors
            swatchWidth: 15
            swatchHeight: 18
            swatchRadius: 3
        }
        // Labels effects that generate their colors automatically.
        Text {
            visible: profileButton.modelData.effect === 4 || profileButton.modelData.effect === 6
            text: profileButton.modelData.effect === 4 ? "Wave" : "Hue"
            font.pixelSize: 11
            color: profileButton.theme.subText
        }
    }
    // Draws the row background and selection or focus border.
    background: Rectangle {
        radius: 8
        color: profileButton.down || profileButton.hovered
               ? profileButton.theme.border
               : profileButton.selected
                 ? Qt.rgba(profileButton.theme.accent.r, profileButton.theme.accent.g, profileButton.theme.accent.b, 0.07)
                 : profileButton.theme.bg
        border.color: profileButton.selected || profileButton.activeFocus
                      ? profileButton.theme.accent : profileButton.theme.border
        border.width: 1
    }
    onClicked: profileButton.selectRequested()
}
