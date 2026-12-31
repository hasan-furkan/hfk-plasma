import QtQuick
import "core/i18n.js" as Lang
import "core/ui" as Ui
// The grid rises above; the search field lies in the strip, beside the button that opened it.
FocusScope {
    id: p
    property var d
    property var dock
    required property var look
    readonly property var list: d.apps || []
    property int rows: 3
    property real tallest: 10000         // room above the dock
    readonly property int shownRows: Math.max(1, Math.min(rows, Math.floor((tallest - 28 - power.height) / 108)))
    function fit() { if (!d.appQuery) rows = Math.max(2, Math.min(4, Math.ceil(list.length / 5))) }
    onListChanged: fit()
    implicitHeight: 18 + shownRows * 108 + 10 + power.height
    Component.onCompleted: { d.appQuery = ""; fit(); input.forceActiveFocus() }
    Component.onDestruction: d.appQuery = ""
    function run(i) { if (i >= 0 && i < list.length) { d.launchApp(list[i].id); dock.close() } }
    Ui.SessionRow { id: power; look: p.look; session: p.d.session; x: 20; y: grid.y + grid.height + 4; width: p.width - 40; onChosen: p.dock.close(); onBack: input.forceActiveFocus() }
    GridView {
        id: grid
        x: 20; y: 18; width: 5 * 108; height: p.shownRows * 108
        cellWidth: 108; cellHeight: 108; clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: p.list
        delegate: Item {
            id: app
            required property var modelData
            required property int index
            width: 108; height: 108
            Accessible.role: Accessible.Button; Accessible.name: modelData.name
            Rectangle { anchors.fill: parent; anchors.margins: 2; radius: Style.unit / 2; color: am.containsMouse ? "#35363b" : app.index === grid.currentIndex ? "#2f3034" : "#002f3034"
                Behavior on color { ColorAnimation { duration: Style.quick } } }
            AppIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 15; width: 44; height: 44; source: app.modelData.icon; name: app.modelData.name
                scale: am.pressed ? 0.93 : 1
                Behavior on scale { NumberAnimation { duration: Style.quick } } }
            T { x: 8; y: 66; width: parent.width - 16; height: 34; text: app.modelData.name; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: 0.94 }
            MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; onClicked: p.run(app.index) }
        }
    }
    Rectangle { visible: grid.contentHeight > grid.height + 1; x: p.width - 11; width: 3; radius: 1.5; color: "#5a5b60"
        y: grid.y + grid.visibleArea.yPosition * grid.height; height: Math.max(28, grid.visibleArea.heightRatio * grid.height) }
    T { visible: !p.list.length; anchors.centerIn: grid; text: input.text ? Lang.t("No matching programs") : Lang.t("Loading programs"); color: Style.soft }
    Rectangle {
        x: Style.unit; y: p.height + 6; width: p.width - x - 6; height: Style.unit - 12; radius: height / 2; color: "#121315"
        Glyph { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; name: "search"; color: Style.soft }
        TextInput {
            id: input
            anchors.fill: parent; anchors.leftMargin: 42; anchors.rightMargin: 16
            verticalAlignment: TextInput.AlignVCenter
            focus: true; clip: true
            color: Style.text; selectionColor: Style.accent; selectedTextColor: Style.ink
            font.family: Style.sans; font.pixelSize: 15; font.weight: Font.Medium
            Accessible.name: Lang.t("Search programs")
            cursorDelegate: Rectangle { width: 2; radius: 1; color: Style.accent; visible: input.activeFocus }
            onTextChanged: { p.d.appQuery = text; grid.currentIndex = 0 }
            Keys.onReturnPressed: p.run(grid.currentIndex)
            Keys.onEnterPressed: p.run(grid.currentIndex)
            Keys.onDownPressed: { const i = grid.currentIndex; grid.moveCurrentIndexDown(); if (grid.currentIndex === i) power.enter() }
            Keys.onUpPressed: grid.moveCurrentIndexUp()
            Keys.onTabPressed: grid.moveCurrentIndexRight()
            Keys.onRightPressed: e => { if (cursorPosition === text.length) grid.moveCurrentIndexRight(); else e.accepted = false }
            Keys.onLeftPressed: e => { if (text === "") grid.moveCurrentIndexLeft(); else e.accepted = false }
            Keys.onEscapePressed: { if (text) text = ""; else p.dock.close() }
            T { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !input.text; text: Lang.t("Search programs"); color: Style.faint }
        }
    }
}
