import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../controls"

// Combines the HEX input and color picker for one RGB zone.
RowLayout {
    id: zone
    required property int index
    required property var theme
    required property string hexColor
    signal colorEdited(string value)
    signal chooseRequested()
    readonly property bool validColor: /^[0-9a-fA-F]{6}$/.test(hexColor)
    Layout.fillWidth: true
    spacing: 8
    // Identifies the zone by its one-based number.
    Label {
        text: "Zone " + (zone.index + 1)
        color: zone.theme.text
        Layout.fillWidth: true
    }
    // Accepts a six-digit HEX color and reports text edits.
    AppTextField {
        theme: zone.theme
        Layout.preferredWidth: 100
        horizontalAlignment: TextInput.AlignHCenter
        text: zone.hexColor
        maximumLength: 6
        font.family: "monospace"
        selectByMouse: true
        // Restricts input to up to six hexadecimal characters.
        validator: RegularExpressionValidator { regularExpression: /[0-9a-fA-F]{0,6}/ }
        onTextEdited: zone.colorEdited(text)
    }
    // Requests the color dialog and previews the current zone color.
    AppButton {
        id: pickButton
        theme: zone.theme
        Layout.preferredWidth: 36
        Layout.preferredHeight: 34
        padding: 6
        hint: "Choose color"
        display: AbstractButton.IconOnly
        icon.source: ASSETS_URL + "icons/pipette.svg"
        icon.color: {
            if (!zone.validColor)
                return zone.theme.text
            const hex = zone.hexColor
            const luminance = 0.299 * parseInt(hex.slice(0, 2), 16)
                            + 0.587 * parseInt(hex.slice(2, 4), 16)
                            + 0.114 * parseInt(hex.slice(4, 6), 16)
            return luminance > 145 ? "#11111B" : "#FFFFFF"
        }
        // Draws the zone color behind the picker icon and highlights focus.
        background: Rectangle {
            radius: 8
            color: zone.validColor ? "#" + zone.hexColor : zone.theme.bg
            border.color: pickButton.hovered || pickButton.activeFocus ? zone.theme.accent : zone.theme.border
            border.width: pickButton.hovered || pickButton.activeFocus ? 2 : 1
        }
        Accessible.name: "Choose color for zone " + (zone.index + 1)
        onClicked: zone.chooseRequested()
    }
}
