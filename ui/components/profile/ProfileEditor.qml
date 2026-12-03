import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs as NativeDialogs
import "../controls"

// Provides a modal form for creating and editing RGB profiles.
Popup {
    id: editor
    required property var theme
    required property var manager
    property string profileId: ""
    property var draftColors: ["FFFFFF", "FFFFFF", "FFFFFF", "FFFFFF"]
    property string errorText: ""
    readonly property var effects: [
        {label: "Static", value: 1},
        {label: "Breath", value: 3},
        {label: "Wave", value: 4},
        {label: "Hue", value: 6}
    ]

    readonly property bool usesZoneColors: effectBox.currentValue === 1 || effectBox.currentValue === 3
    property var savedColors: ["FFFFFF", "FFFFFF", "FFFFFF", "FFFFFF"]

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(parent.width - 28, 340)
    height: Math.min(parent.height - 28, 540)
    padding: 14
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape

    palette.window: theme.card
    palette.windowText: theme.text
    palette.text: theme.text
    palette.base: theme.bg
    palette.button: theme.card
    palette.buttonText: theme.text
    palette.highlight: theme.accent
    palette.highlightedText: theme.accentForeground

    // Checks whether a color contains exactly six hexadecimal digits.
    function validColor(value) {
        return /^[0-9a-fA-F]{6}$/.test(value)
    }

    // Updates one draft color without mutating the existing color array.
    function setColor(index, value) {
        let next = draftColors.slice()
        next[index] = value.replace(/^#/, "").toUpperCase()
        draftColors = next
    }

    // Loads profile values or defaults and opens the editor.
    function openFor(profile) {
        profileId = profile ? profile.id : ""
        nameField.text = profile ? profile.name : ""
        draftColors = profile ? Array.from(profile.colors) : ["FFFFFF", "FFFFFF", "FFFFFF", "FFFFFF"]
        savedColors = draftColors.slice()
        const effectIndex = profile ? effects.findIndex(function(item) { return item.value === profile.effect }) : 0
        effectBox.currentIndex = Math.max(0, effectIndex)
        speedBox.currentIndex = profile ? profile.speed - 1 : 0
        brightnessBox.currentIndex = profile ? profile.brightness : 2
        directionBox.currentIndex = profile && profile.wave_direction === "rtl" ? 1 : 0
        errorText = ""
        formScroll.contentItem.contentY = 0
        open()
    }

    // Validates the draft and saves it through the profile manager.
    function save() {
        if (!nameField.text.trim()) {
            errorText = "Enter a profile name."
            return
        }
        if (usesZoneColors && !draftColors.every(validColor)) {
            errorText = "Enter six hexadecimal digits for each color."
            return
        }
        const values = {
            name: nameField.text.trim(),
            colors: (usesZoneColors || draftColors.every(validColor)) ? draftColors.slice() : savedColors.slice(),
            effect: effectBox.currentValue,
            speed: speedBox.currentIndex + 1,
            brightness: brightnessBox.currentIndex,
            wave_direction: directionBox.currentIndex === 1 ? "rtl" : "ltr"
        }
        const ok = profileId ? editor.manager.updateProfile(profileId, values) : editor.manager.createProfile(values)
        if (ok)
            close()
        else if (!errorText)
            errorText = "Could not save profile."
    }

    // Draws the themed editor panel.
    background: Rectangle {
        color: editor.theme.card
        radius: 14
        border.color: editor.theme.border
        border.width: 1
    }

    // Listens for profile operation errors.
    Connections {
        target: editor.manager
        // Shows manager errors inside the active editor.
        function onErrorMessage(message) {
            if (editor.opened)
                editor.errorText = message
        }
    }

    // Provides the native color picker for the selected RGB zone.
    NativeDialogs.ColorDialog {
        id: colorDialog
        property int zoneIndex: 0
        title: "Choose zone color"
        onAccepted: editor.setColor(zoneIndex, selectedColor.toString())
    }

    // Stacks the editor header, scrollable form, feedback and actions.
    contentItem: ColumnLayout {
        spacing: 10

        // Arranges the editor title and close button.
        RowLayout {
            Layout.fillWidth: true
            // Displays the title for create or edit mode.
            Text {
                Layout.fillWidth: true
                text: editor.profileId ? "Edit profile" : "New profile"
                color: editor.theme.text
                font.bold: true
                font.pixelSize: 19
            }
            // Closes the editor without saving.
            AppButton {
                theme: editor.theme
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                padding: 6
                hint: "Close"
                icon.source: ASSETS_URL + "icons/close.svg"
                display: AbstractButton.IconOnly
                onClicked: editor.close()
            }
        }

        // Keeps the form scrollable within the available popup height.
        ScrollView {
            id: formScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth

            // Stacks all profile input fields vertically.
            ColumnLayout {
                width: formScroll.availableWidth
                spacing: 9

                // Aligns the profile name label with its input.
                RowLayout {
                    Layout.fillWidth: true
                    // Identifies the profile name field.
                    Label {
                        text: "Profile name"
                        color: editor.theme.text
                        Layout.fillWidth: true
                    }
                    // Edits the profile name and clears stale validation errors.
                    AppTextField {
                        id: nameField
                        theme: editor.theme
                        Layout.preferredWidth: 138
                        Layout.minimumWidth: 138
                        Layout.maximumWidth: 138
                        Layout.preferredHeight: 28
                        topPadding: 4
                        bottomPadding: 4
                        placeholderText: "e.g. Ocean"
                        selectByMouse: true
                        onTextEdited: editor.errorText = ""
                    }
                }

                // Aligns the zone preview label with its color swatches.
                RowLayout {
                    visible: editor.usesZoneColors
                    Layout.fillWidth: true
                    // Labels the four-zone RGB preview.
                    Label {
                        text: "Four RGB zones"
                        color: editor.theme.text
                        Layout.fillWidth: true
                    }
                    // Displays the current draft colors before saving.
                    ColorPreview {
                        theme: editor.theme
                        colors: editor.draftColors
                        Layout.preferredWidth: 138
                        Layout.minimumWidth: 138
                        Layout.maximumWidth: 138
                        spacing: 4
                        swatchHeight: 28
                        swatchRadius: 5
                    }
                }

                // Separates the color preview from individual zone inputs.
                Rectangle {
                    visible: editor.usesZoneColors
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    Layout.topMargin: 3
                    Layout.bottomMargin: 3
                    color: editor.theme.border
                }

                // Creates an input row for each of the four RGB zones.
                Repeater {
                    model: 4
                    // Edits one zone color or requests its native color picker.
                    ColorZoneField {
                        id: zoneField
                        visible: editor.usesZoneColors
                        theme: editor.theme
                        hexColor: editor.draftColors[zoneField.index]
                        onColorEdited: function(value) {
                            editor.setColor(zoneField.index, value)
                            editor.errorText = ""
                        }
                        onChooseRequested: {
                            colorDialog.zoneIndex = zoneField.index
                            colorDialog.selectedColor = editor.validColor(zoneField.hexColor) ? "#" + zoneField.hexColor : "#FFFFFF"
                            colorDialog.open()
                        }
                    }
                }

                // Aligns the effect label with its dropdown.
                RowLayout {
                    Layout.fillWidth: true
                    // Identifies the lighting effect field.
                    Label { text: "Effect"; color: editor.theme.text; Layout.fillWidth: true }
                    // Selects the controller lighting effect.
                    AppComboBox {
                        theme: editor.theme
                        id: effectBox
                        Layout.preferredWidth: 138
                        model: editor.effects
                        textRole: "label"
                        valueRole: "value"
                    }
                }
                // Aligns the speed label with its dropdown.
                RowLayout {
                    visible: effectBox.currentValue !== 1
                    Layout.fillWidth: true
                    // Identifies the effect speed field.
                    Label { text: "Speed"; color: editor.theme.text; Layout.fillWidth: true }
                    // Selects the lighting effect speed.
                    AppComboBox {
                        theme: editor.theme
                        id: speedBox
                        Layout.preferredWidth: 138
                        model: ["1", "2", "3", "4"]
                    }
                }
                // Shows the firmware Wave direction only for the Wave effect.
                RowLayout {
                    visible: effectBox.currentValue === 4
                    Layout.fillWidth: true
                    // Identifies the movement direction.
                    Label { text: "Direction"; color: editor.theme.text; Layout.fillWidth: true }
                    // Selects left-to-right or right-to-left motion.
                    AppComboBox {
                        id: directionBox
                        theme: editor.theme
                        Layout.preferredWidth: 138
                        model: ["Left to Right", "Right to Left"]
                    }
                }
                // Aligns the brightness label with its dropdown.
                RowLayout {
                    Layout.fillWidth: true
                    // Identifies the brightness field.
                    Label { text: "Brightness"; color: editor.theme.text; Layout.fillWidth: true }
                    // Selects the controller brightness level.
                    AppComboBox {
                        theme: editor.theme
                        id: brightnessBox
                        Layout.preferredWidth: 138
                        model: ["0", "1", "2"]
                        currentIndex: 2
                    }
                }
            }
        }

        // Displays validation or save errors when present.
        Label {
            visible: editor.errorText.length > 0
            Layout.fillWidth: true
            text: editor.errorText
            color: editor.theme.error
            wrapMode: Text.WordWrap
            font.pixelSize: 12
        }
        // Arranges the cancel and save buttons side by side.
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            // Discards the draft and closes the editor.
            AppButton {
                theme: editor.theme
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                text: "Cancel"
                icon.source: ASSETS_URL + "icons/close.svg"
                onClicked: editor.close()
            }
            // Validates and saves the current profile draft.
            AppButton {
                theme: editor.theme
                variant: "primary"
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                text: "Save"
                icon.source: ASSETS_URL + "icons/check.svg"
                onClicked: editor.save()
            }
        }
    }
}
