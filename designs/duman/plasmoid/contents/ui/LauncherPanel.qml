import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
import "core/ui" as Ui
FocusScope {
    id: p
    property var d
    property var dock
    required property var look
    readonly property int cols: 5
    readonly property var list: d.apps || []
    property int rows: 2
    property real tallest: 10000         // room above the dock
    function fit() { if (!d.appQuery) rows = Math.max(2, Math.min(4, Math.ceil(list.length / cols))) }
    onListChanged: fit()
    implicitWidth: 5 * 112 + 40
    readonly property int shownRows: Math.max(1, Math.min(rows, Math.floor((tallest - 104 - power.height) / 116)))
    implicitHeight: 84 + shownRows * 116 + 20 + power.height
    Component.onCompleted: { d.appQuery = ""; fit(); input.forceActiveFocus() }
    Component.onDestruction: d.appQuery = ""
    function start(i) { if (i >= 0 && i < list.length) { d.launchApp(list[i].id); dock.close() } }
    Rectangle {
        x: 20; y: 20; width: parent.width - 40; height: 48; radius: 24
        color: Qt.rgba(0, 0, 0, 0.26); border.width: 1; border.color: input.activeFocus ? Style.alpha(Style.accent, 0.55) : Style.line
        Glyph { name: "search"; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; color: Style.soft }
        TextInput {
            id: input
            anchors.fill: parent; anchors.leftMargin: 48; anchors.rightMargin: 20
            verticalAlignment: TextInput.AlignVCenter
            focus: true; clip: true
            color: Style.text; selectionColor: Style.accent; selectedTextColor: Style.ink
            font.family: Style.sans; font.pixelSize: 16
            Accessible.name: Lang.t("Search programs")
            onTextChanged: { p.d.appQuery = text; grid.currentIndex = 0 }
            Keys.onReturnPressed: p.start(grid.currentIndex)
            Keys.onEnterPressed: p.start(grid.currentIndex)
            Keys.onDownPressed: { const i = grid.currentIndex; grid.moveCurrentIndexDown(); if (grid.currentIndex === i) power.enter() }
            Keys.onUpPressed: grid.moveCurrentIndexUp()
            Keys.onTabPressed: grid.moveCurrentIndexRight()
            Keys.onRightPressed: e => { if (cursorPosition === text.length) grid.moveCurrentIndexRight(); else e.accepted = false }
            Keys.onLeftPressed: e => { if (text === "") grid.moveCurrentIndexLeft(); else e.accepted = false }
            Keys.onEscapePressed: { if (text) text = ""; else p.dock.close() }
            Label { anchors.fill: parent; visible: !input.text; text: Lang.t("Search programs"); color: Style.faint; font.pixelSize: 16 }
        }
    }
    Ui.SessionRow { id: power; look: p.look; session: p.d.session; x: 20; y: grid.y + grid.height + 8; width: p.width - 40; onChosen: p.dock.close(); onBack: input.forceActiveFocus() }
    GridView {
        id: grid
        x: 20; y: 84; width: p.cols * 112; height: p.shownRows * 116
        cellWidth: 112; cellHeight: 116; clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: p.list
        delegate: Item {
            id: app
            required property var modelData
            required property int index
            width: 112; height: 116
            Accessible.role: Accessible.Button
            Accessible.name: modelData.name
            Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 16
                color: Qt.rgba(1, 1, 1, am.containsMouse ? 0.09 : app.GridView.isCurrentItem ? 0.06 : 0)
                Behavior on color { ColorAnimation { duration: Style.fast } } }
            AppIcon { name: app.modelData.name; anchors.horizontalCenter: parent.horizontalCenter; y: 17; width: 52; height: 52; source: app.modelData.icon
                scale: am.pressed ? 0.93 : 1
                Behavior on scale { NumberAnimation { duration: Style.fast } } }
            Label { x: 6; width: parent.width - 12; y: 76; height: 34; text: app.modelData.name; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignTop; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: 0.95 }
            MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; onClicked: p.start(app.index) }
        }
    }
    Rectangle {   // where we are in a long list
        visible: grid.contentHeight > grid.height + 1
        x: p.width - 12; width: 4; radius: 2; color: Qt.rgba(1, 1, 1, 0.22)
        y: grid.y + grid.visibleArea.yPosition * grid.height; height: Math.max(28, grid.visibleArea.heightRatio * grid.height)
    }
    Label { visible: !p.list.length; anchors.centerIn: grid; text: input.text ? Lang.t("No matching programs") : Lang.t("Loading programs"); color: Style.soft; font.pixelSize: 15 }
}
