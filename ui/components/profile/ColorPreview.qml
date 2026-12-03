import QtQuick
import QtQuick.Layouts

// Displays the RGB zone colors as a reusable horizontal preview.
RowLayout {
    id: preview
    required property var theme
    required property var colors
    property int swatchWidth: 0
    property int swatchHeight: 24
    property int swatchRadius: 4
    spacing: 3

    // Creates one swatch for each supplied color.
    Repeater {
        model: preview.colors
        // Draws a color swatch with a fallback for incomplete HEX values.
        Rectangle {
            required property string modelData
            Layout.fillWidth: preview.swatchWidth === 0
            Layout.preferredWidth: preview.swatchWidth > 0 ? preview.swatchWidth : 1
            Layout.preferredHeight: preview.swatchHeight
            radius: preview.swatchRadius
            color: /^[0-9a-fA-F]{6}$/.test(modelData) ? "#" + modelData : preview.theme.bg
            border.color: preview.theme.border
            border.width: 1
        }
    }
}
