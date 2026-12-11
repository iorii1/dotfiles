import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../config"
import "../../services"

PanelWindow {
    id: root

    // UiState key this panel opens/closes under. Empty = drive `open` directly.
    property string name: ""
    property bool open: root.name !== "" ? UiState.isOpen(root.name) : false

    // Standard `qs ipc call <target> toggle|open|close` verbs. Empty = none.
    property string ipcTarget: ""

    default property alias content: contentScope.data

    signal dismissed()
    signal escapePressed()

    visible: root._mapped
    property bool _mapped: false
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-popup"
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors { top: true; bottom: true; left: true; right: true }

    // Latch the screen before mapping: binding it live feeds back through the
    // keyboard grab, which makes Hyprland re-derive the focused output.
    screen: root._latchedScreen
    property var _latchedScreen: null

    onOpenChanged: {
        if (root.open) root._latchedScreen = FocusedScreen.screen
        root._mapped = root.open
        root._grabSettled = false
        if (root.open) grabSettle.restart()
        else grabSettle.stop()
    }

    function close() {
        if (root.name !== "") UiState.hide(root.name)
        root.dismissed()
    }

    Loader {
        active: root.ipcTarget !== "" && root.name !== ""
        sourceComponent: ipcHandler
    }

    Component {
        id: ipcHandler
        IpcHandler {
            target: root.ipcTarget
            function toggle(): void { UiState.toggle(root.name) }
            function open(): void { UiState.show(root.name) }
            function close(): void { UiState.hide(root.name) }
        }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.open
        // Ignore an instantly-cleared grab: the compositor declining a grab
        // with no input event behind it (panels that appear on their own).
        onCleared: if (root.open && root._grabSettled) root.close()
    }

    property bool _grabSettled: false

    Timer {
        id: grabSettle
        interval: Appearance.animNormal
        onTriggered: root._grabSettled = true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
    }

    FocusScope {
        id: contentScope
        anchors.fill: parent
        focus: root.open

        Keys.onEscapePressed: (event) => {
            root.escapePressed()
            root.close()
            event.accepted = true
        }
    }
}
