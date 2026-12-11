import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../config"
import "../../services"
import "../common"

ShellPanel {
    id: menuWindow

    open: Menu.open
    onDismissed: Menu.hide()
    onEscapePressed: Menu.hide()

    QsMenuOpener {
        id: opener
        menu: Menu.handle
    }

    PopupCard {
        id: card
        width: Math.max(160, menuWindow.widest + Appearance.spacingNormal * 2)
        height: column.implicitHeight + Appearance.spacingSmall * 2
        elevation: 2

        x: Math.max(Appearance.spacingSmall,
             Math.min(Menu.anchorX, menuWindow.width - card.width - Appearance.spacingSmall))
        y: Math.max(Appearance.spacingSmall,
             Math.min(Menu.anchorY, menuWindow.height - card.height - Appearance.spacingSmall))

        shown: Menu.open
        transformOrigin: Item.TopLeft

        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Appearance.spacingSmall
            spacing: 1

            Repeater {
                model: opener.children

                MenuRow {
                    required property var modelData
                    Layout.fillWidth: true
                    entry: modelData
                    onChosen: Menu.hide()
                }
            }

            Text {
                Layout.fillWidth: true
                Layout.margins: Appearance.spacingSmall
                visible: opener.children.values.length === 0
                text: "No menu items"
                color: Colors.textSecondary
                opacity: 0.7
                font.family: Appearance.fontFamily
                font.pixelSize: Appearance.fontSizeSmall
            }
        }
    }

    property real widest: 0

    TextMetrics {
        id: metrics
        font.family: Appearance.fontFamily
        font.pixelSize: Appearance.fontSizeSmall
    }

    Connections {
        target: opener.children
        function onValuesChanged() { menuWindow.measure() }
    }

    onOpenChanged: if (open) menuWindow.measure()

    function measure() {
        let w = 0
        const items = opener.children.values
        for (let i = 0; i < items.length; i++) {
            if (items[i].isSeparator) continue
            metrics.text = items[i].text || ""
            w = Math.max(w, metrics.width + 52)
        }
        menuWindow.widest = w
    }
}
