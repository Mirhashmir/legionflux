import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../controls"

// Displays a profile summary and emits requests for profile actions.
Rectangle {
    id: card
    required property var theme
    required property int profileCount
    signal selectRequested()
    signal moveRequested(int newIndex)
    signal editRequested()
    signal duplicateRequested()
    signal deleteRequested()
    required property var modelData
    required property int index
    readonly property bool usesZoneColors: modelData.effect === 1 || modelData.effect === 3
    readonly property string effectName: ({1: "Static", 3: "Breath", 4: "Wave", 6: "Hue"})[modelData.effect] || "Unknown"
    height: 138
    radius: 12
    color: card.theme.card
    border.width: 1
    border.color: modelData.is_active ? card.theme.accent : card.theme.border

    // Defines compact icon-only buttons for profile actions.
    component ActionButton: AppButton {
        theme: card.theme
        Layout.preferredWidth: 32
        Layout.preferredHeight: 32
        padding: 6
        display: AbstractButton.IconOnly
    }

    // Stacks the profile identity, color preview, details and actions.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 11
        spacing: 7

        // Aligns the profile name with its selection status.
        RowLayout {
            Layout.fillWidth: true
            // Displays the saved profile name.
            Text {
                Layout.fillWidth: true
                text: card.modelData.name
                elide: Text.ElideRight
                font.pixelSize: 15
                font.bold: true
                color: card.theme.text
            }
            // Indicates that this profile is currently selected.
            Text {
                visible: card.modelData.is_active
                text: "Selected"
                color: card.theme.accent
                font.pixelSize: 11
                font.bold: true
            }
        }

        // Shows the four saved RGB zone colors.
        ColorPreview {
            theme: card.theme
            visible: card.usesZoneColors
            colors: card.modelData.colors
            Layout.fillWidth: true
        }

        // Indicates firmware-generated colors rather than unused saved zone values.
        Text {
            visible: !card.usesZoneColors
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            verticalAlignment: Text.AlignVCenter
            text: "Automatic RGB colors"
            color: card.theme.accent
            font.pixelSize: 12
        }

        // Summarizes the effect, brightness, speed and direction settings.
        Text {
            Layout.fillWidth: true
            text: card.effectName + "  |  Brightness " + card.modelData.brightness
                  + (card.modelData.effect !== 1 ? "  |  Speed " + card.modelData.speed : "")
                  + (card.modelData.effect === 4 ? "  |  " + (card.modelData.wave_direction === "rtl" ? "RTL" : "LTR") : "")
            color: card.theme.subText
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        // Arranges selection, ordering and editing actions in one row.
        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            // Requests activation of this profile.
            AppButton {
                theme: card.theme
                variant: card.modelData.is_active ? "selected" : "primary"
                text: card.modelData.is_active ? "Selected" : "Select"
                icon.source: ASSETS_URL + (card.modelData.is_active ? "icons/check.svg" : "icons/power.svg")
                enabled: !card.modelData.is_active
                Layout.preferredHeight: 32
                leftPadding: 8
                rightPadding: 8
                onClicked: card.selectRequested()
            }
            // Separates the selection button from the compact action buttons.
            Item { Layout.fillWidth: true }
            // Requests moving the profile one position up.
            ActionButton {
                hint: "Move up"
                icon.source: ASSETS_URL + "icons/arrow-up.svg"
                enabled: card.index > 0
                onClicked: card.moveRequested(card.index - 1)
            }
            // Requests moving the profile one position down.
            ActionButton {
                hint: "Move down"
                icon.source: ASSETS_URL + "icons/arrow-down.svg"
                enabled: card.index < card.profileCount - 1
                onClicked: card.moveRequested(card.index + 1)
            }
            // Requests opening the editor for this profile.
            ActionButton {
                hint: "Edit"
                icon.source: ASSETS_URL + "icons/edit.svg"
                onClicked: card.editRequested()
            }
            // Requests creating a copy of this profile.
            ActionButton {
                hint: "Duplicate"
                icon.source: ASSETS_URL + "icons/copy.svg"
                onClicked: card.duplicateRequested()
            }
            // Requests deleting this profile.
            ActionButton {
                hint: "Delete"
                variant: "danger"
                icon.source: ASSETS_URL + "icons/trash.svg"
                onClicked: card.deleteRequested()
            }
        }
    }
}
