import QtQuick
import QtQuick.Controls.Basic as Basic

// Reusable themed switch for boolean preferences.
Basic.Switch {
    id: control
    required property var theme

    // Draws the switch track and reflects the checked state.
    indicator: Rectangle {
        implicitWidth: 46
        implicitHeight: 26
        x: control.leftPadding
        y: (control.height - height) / 2
        radius: 13
        color: control.checked ? control.theme.accent : Qt.rgba(control.theme.border.r, control.theme.border.g, control.theme.border.b, 0.2)
        border.color: control.checked ? control.theme.accent : control.theme.border

        // Moves the switch thumb between the off and on positions.
        Rectangle {
            x: control.checked ? parent.width - width - 2 : 2
            y: 2
            width: 22
            height: 22
            radius: 11
            color: control.theme.text
            // Animates the thumb when the checked state changes.
            Behavior on x { NumberAnimation { duration: 200 } }
        }
    }
}
