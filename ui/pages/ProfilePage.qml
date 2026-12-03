import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components/controls"
import "../components/profile"

// Hosts profile management and forwards actions to the profile manager.
Item {
    id: page
    objectName: "ProfilePage"
    required property var theme

    // Stacks the page header, profile summary and list area.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        // Aligns the page title with the create-profile action.
        RowLayout {
            Layout.fillWidth: true
            // Displays the profile management page title.
            Text {
                text: "Profiles"
                font.pixelSize: 22
                font.bold: true
                color: page.theme.text
                Layout.fillWidth: true
            }
            // Opens the editor with a new profile draft.
            AppButton {
                theme: page.theme
                variant: "primary"
                text: "Add Profile"
                icon.source: ASSETS_URL + "icons/plus.svg"
                onClicked: editor.openFor(null)
            }
        }

        // Aligns the profile count with the next-profile action.
        RowLayout {
            Layout.fillWidth: true
            // Displays the number of saved profiles with the correct plural form.
            Text {
                text: profileManager.profiles.length + (profileManager.profiles.length === 1 ? " profile" : " profiles")
                color: page.theme.subText
                font.pixelSize: 12
                Layout.fillWidth: true
            }
            // Advances to the next saved profile when cycling is available.
            AppButton {
                theme: page.theme
                text: "Next profile"
                icon.source: ASSETS_URL + "icons/arrow-right.svg"
                enabled: profileManager.profiles.length > 1
                onClicked: profileManager.nextProfile()
            }
        }

        // Contains the empty state or the scrollable profile list.
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Centers the empty-state message when no profiles exist.
            ColumnLayout {
                anchors.centerIn: parent
                width: parent.width
                visible: profileList.count === 0
                spacing: 8

                // Displays the application logo in the empty state.
                Image {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 54
                    Layout.preferredHeight: 54
                    source: ASSETS_URL + "images/logo.svg"
                    fillMode: Image.PreserveAspectFit
                }
                // Informs the user that no profiles have been created.
                Text {
                    Layout.fillWidth: true
                    text: "No profiles yet"
                    color: page.theme.text
                    font.bold: true
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                }
                // Explains how to create the first RGB profile.
                Text {
                    Layout.fillWidth: true
                    text: "Create a profile to customize your four RGB zones."
                    color: page.theme.subText
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 12
                }
                // Opens the editor from the empty state.
                AppButton {
                    theme: page.theme
                    Layout.alignment: Qt.AlignHCenter
                    variant: "primary"
                    text: "Create profile"
                    icon.source: ASSETS_URL + "icons/plus.svg"
                    onClicked: editor.openFor(null)
                }
            }

            // Displays saved profiles in their current order.
            ListView {
                id: profileList
                anchors.fill: parent
                model: profileManager.profiles
                visible: count > 0
                clip: true
                spacing: 9
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                // Connects a profile card's action signals to the manager and editor.
                delegate: ProfileCard {
                    id: profileCard
                    theme: page.theme
                    profileCount: profileList.count
                    width: profileList.width - 7
                    onSelectRequested: profileManager.applyProfile(profileCard.modelData.id)
                    onMoveRequested: function(newIndex) { profileManager.moveProfile(profileCard.modelData.id, newIndex) }
                    onEditRequested: editor.openFor(profileCard.modelData)
                    onDuplicateRequested: profileManager.duplicateProfile(profileCard.modelData.id)
                    onDeleteRequested: profileManager.deleteProfile(profileCard.modelData.id)
                }
            }
        }
    }

    // Provides the shared create-and-edit popup for this page.
    ProfileEditor {
        id: editor
        theme: page.theme
        manager: profileManager
    }

}
