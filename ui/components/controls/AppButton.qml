import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Controls.impl

// Reusable themed button with text, icons and visual variants.
Basic.Button {
    id: control
    required property var theme
    property string variant: "secondary"
    property string hint: ""
    property int cornerRadius: 8
    readonly property bool ghost: variant === "ghost" || variant === "ghost-selected" || variant === "ghost-danger"
    readonly property bool ghostActive: variant === "ghost-selected"
    readonly property bool ghostDanger: variant === "ghost-danger"
    readonly property bool primary: variant === "primary"
    readonly property bool danger: variant === "danger"
    readonly property bool selected: variant === "selected"
    readonly property color ink: ghost ? (ghostActive ? theme.accent : hovered ? (ghostDanger ? theme.error : theme.text) : theme.subText)
                                         : primary ? theme.accentForeground : danger ? theme.error : selected ? theme.accent : theme.text
    readonly property color surface: ghost ? "transparent" : primary ? theme.accent : danger ? Qt.rgba(ink.r, ink.g, ink.b, 0.09) : selected ? Qt.rgba(ink.r, ink.g, ink.b, 0.12) : theme.bg

    hoverEnabled: true
    implicitHeight: 34
    leftPadding: 10
    rightPadding: 10
    topPadding: 6
    bottomPadding: 6
    spacing: 6
    font.pixelSize: 12
    font.weight: Font.DemiBold
    icon.width: 16
    icon.height: 16
    icon.color: ink
    palette.buttonText: ink
    opacity: enabled || selected ? 1 : 0.4

    Accessible.name: text.length ? text : hint
    ToolTip.visible: hovered && hint.length > 0
    ToolTip.text: hint
    ToolTip.delay: 450

    // Centers the button content within the available space.
    contentItem: Item {
        implicitWidth: buttonLabel.implicitWidth
        implicitHeight: buttonLabel.implicitHeight

        // Combines the icon and label with consistent alignment.
        IconLabel {
            id: buttonLabel
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            height: implicitHeight
            alignment: Qt.AlignCenter
            display: control.display
            icon: control.icon
            text: control.text
            font: control.font
            color: control.ink
            spacing: control.spacing
            mirrored: control.mirrored
        }
    }

    // Draws the button surface, border and interaction states.
    background: Rectangle {
        radius: control.cornerRadius
        color: control.ghost ? (control.hovered || control.down ? (control.ghostDanger ? control.theme.errorHover : control.theme.hover) : "transparent")
                            : control.down ? Qt.darker(control.surface, 1.18)
                            : control.hovered && control.enabled ? Qt.lighter(control.surface, 1.13)
                            : control.surface
        border.width: control.ghost && !control.activeFocus ? 0 : 1
        border.color: control.activeFocus || control.primary || control.selected ? control.theme.accent
                     : control.danger ? Qt.rgba(control.ink.r, control.ink.g, control.ink.b, 0.45)
                     : control.hovered && control.enabled ? control.theme.accent : control.theme.border

        // Smooths background color changes for non-ghost buttons.
        Behavior on color { enabled: !control.ghost; ColorAnimation { duration: 110 } }
        // Animates border color when the interaction state changes.
        Behavior on border.color { ColorAnimation { duration: 110 } }
    }
}
