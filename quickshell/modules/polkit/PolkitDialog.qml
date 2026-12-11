import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Polkit
import "../../config"
import "../../services"
import "../common"

ShellPanel {
    id: polkitWindow

    readonly property var flow: agent.flow
    open: !!polkitWindow.flow && !polkitWindow.flow.isCompleted

    onOpenChanged: {
        if (!open) return
        UiState.hideAll()
        password.clear()
        password.forceActiveFocus()
    }

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            password.clear()
        }
    }

    function _submit() {
        if (!polkitWindow.flow) return
        polkitWindow.flow.submit(password.text)
        password.clear()
    }

    function _cancel() {
        if (polkitWindow.flow) polkitWindow.flow.cancelAuthenticationRequest()
    }

    onEscapePressed: polkitWindow._cancel()

    onDismissed: polkitWindow._cancel()

    PopupCard {
        id: card
        anchors.centerIn: parent
        width: 380
        height: contentColumn.implicitHeight + Appearance.spacingLarge * 2
        elevation: 2

        shown: polkitWindow.open
        Behavior on height { Anim {} }

        ColumnLayout {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Appearance.spacingLarge
            spacing: Appearance.spacingNormal

            RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.spacingNormal

                Item {
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 36
                    Layout.alignment: Qt.AlignTop

                    Image {
                        id: actionIcon
                        anchors.fill: parent
                        visible: status === Image.Ready
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        source: (polkitWindow.flow && polkitWindow.flow.iconName)
                            ? "image://icon/" + polkitWindow.flow.iconName : ""
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !actionIcon.visible
                        text: ""
                        color: Colors.primary
                        font.family: Appearance.fontFamilyIcons
                        font.pixelSize: 26
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: "Authentication required"
                        color: Colors.textPrimary
                        font.family: Appearance.fontFamily
                        font.bold: true
                        font.pixelSize: Appearance.fontSizeNormal
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: polkitWindow.flow ? (polkitWindow.flow.message || "") : ""
                        color: Colors.textSecondary
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.fontSizeSmall
                        wrapMode: Text.Wrap
                    }
                }
            }

            TextField {
                id: password
                Layout.fillWidth: true
                visible: !!polkitWindow.flow && polkitWindow.flow.isResponseRequired
                password: polkitWindow.flow ? !polkitWindow.flow.responseVisible : true
                placeholder: (polkitWindow.flow && polkitWindow.flow.inputPrompt)
                    ? polkitWindow.flow.inputPrompt : "Password"
                icon: ""
                error: !!polkitWindow.flow && polkitWindow.flow.supplementaryIsError

                onAccepted: polkitWindow._submit()
                onCancelled: polkitWindow._cancel()
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: polkitWindow.flow ? (polkitWindow.flow.supplementaryMessage || "") : ""
                color: (polkitWindow.flow && polkitWindow.flow.supplementaryIsError)
                    ? Colors.error : Colors.textSecondary
                font.family: Appearance.fontFamily
                font.pixelSize: Appearance.fontSizeSmall
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Appearance.spacingSmall
                spacing: Appearance.spacingNormal

                Item { Layout.fillWidth: true }

                PolkitButton {
                    label: "Cancel"
                    onActivated: polkitWindow._cancel()
                }

                PolkitButton {
                    label: "Authenticate"
                    accent: true
                    enabled: !!polkitWindow.flow && polkitWindow.flow.isResponseRequired
                    onActivated: polkitWindow._submit()
                }
            }
        }
    }
}
