import QtQuick
import QtQuick.Controls.Basic as Basic

// Reusable themed text input with selection and focus styling.
Basic.TextField {
    required property var theme
    id: field
    implicitHeight: 34
    font.pixelSize: 13
    padding: 9
    verticalAlignment: TextInput.AlignVCenter
    color: theme.text
    placeholderTextColor: theme.subText
    selectionColor: theme.accent
    selectedTextColor: theme.accentForeground
    selectByMouse: true
    hoverEnabled: true
    // Draws the field surface and focus or hover border.
    background: Rectangle {
        radius: 8
        color: theme.bg
        border.width: 1
        border.color: field.activeFocus || field.hovered ? theme.accent : theme.border
    }
}

