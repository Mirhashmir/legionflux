import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Controls.impl

// Reusable themed dropdown with a custom option list.
Basic.ComboBox {
    id: control
    required property var theme

    property bool accentText: false
    property color fieldColor: theme.bg

    implicitHeight: 34
    implicitWidth: 138
    leftPadding: 11
    rightPadding: 30
    topPadding: 6
    bottomPadding: 6
    font.pixelSize: 12
    hoverEnabled: true

    // Displays the currently selected option.
    contentItem: Text {
        text: control.displayText
        font: control.font
        color: control.accentText ? control.theme.accent : control.theme.text
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Shows an animated chevron indicating whether the list is open.
    indicator: IconImage {
        x: control.width - width - 10
        y: (control.height - height) / 2
        width: 15
        height: 15
        source: ASSETS_URL + "icons/chevron-down.svg"
        color: control.popup.visible || control.hovered ? control.theme.accent : control.theme.subText
        rotation: control.popup.visible ? 180 : 0
        // Rotates the chevron when the popup opens or closes.
        Behavior on rotation { NumberAnimation { duration: 120 } }
    }

    // Draws the dropdown field and highlights focus or hover.
    background: Rectangle {
        radius: 8
        color: control.fieldColor
        border.width: 1
        border.color: control.activeFocus || control.hovered || control.popup.visible
                      ? control.theme.accent : control.theme.border
    }

    // Represents one selectable option in the dropdown.
    delegate: Basic.ItemDelegate {
        id: option
        required property int index
        width: control.popup.availableWidth
        height: 34
        padding: 8
        hoverEnabled: true
        highlighted: control.highlightedIndex === index

        // Aligns each option label with its selection indicator.
        contentItem: Row {
            spacing: 6
            // Displays the option text using the current selection color.
            Text {
                width: Math.max(0, parent.width - 20)
                height: parent.height
                text: control.textAt(option.index)
                color: option.index === control.currentIndex ? control.theme.accent : control.theme.text
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                font.pixelSize: 12
            }
            // Marks the selected option with a check icon.
            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                visible: option.index === control.currentIndex
                width: 14
                height: 14
                source: ASSETS_URL + "icons/check.svg"
                color: control.theme.accent
            }
        }

        // Highlights the hovered or selected option.
        background: Rectangle {
            radius: 6
            color: option.highlighted || option.hovered
                   ? control.theme.border
                   : option.index === control.currentIndex
                     ? Qt.rgba(control.theme.accent.r, control.theme.accent.g, control.theme.accent.b, 0.10)
                     : "transparent"
        }
    }

    // Contains the dropdown options below the field.
    popup: Basic.Popup {
        y: control.height + 4
        width: control.width
        padding: 4
        implicitHeight: Math.min(optionList.contentHeight + 8, 160)
        // Displays the scrollable option list while the popup is open.
        contentItem: ListView {
            id: optionList
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        }
        // Draws the themed dropdown popup surface.
        background: Rectangle {
            radius: 9
            color: control.theme.card
            border.color: control.theme.border
            border.width: 1
        }
    }
}
