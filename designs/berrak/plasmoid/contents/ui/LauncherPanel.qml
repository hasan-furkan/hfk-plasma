import QtQuick
import "core/i18n.js" as Lang
import "core/ui" as Ui
FocusScope {
    id: p
    property var d
    property var dock
    required property var look
    readonly property int cols: 6
    readonly property int cw: 108
    readonly property int ch: 112
    readonly property var list: d.apps || []
    property int rows: 4
    property real tallest: 10000         // room above the dock
    readonly property int shownRows: Math.max(1, Math.min(rows, Math.floor((tallest - 112 - power.height) / ch)))
    implicitWidth: cols * cw + 40
    implicitHeight: 92 + shownRows * ch + 20 + power.height
    function fit() { if (!d.appQuery && list.length) rows = Math.max(2, Math.min(4, Math.ceil(list.length / cols))) }
    onListChanged: fit()
    Component.onCompleted: { d.appQuery = ""; fit(); input.forceActiveFocus() }
    Component.onDestruction: d.appQuery = ""
    function start(i) { if (i >= 0 && i < list.length) { d.launchApp(list[i].id); dock.close() } }
    Symbol { x: 34; y: 31; width: 24; height: 24; name: "search" }
    TextInput {
        id: input
        x: 74; y: 22; width: p.width - 74 - 130; height: 42
        verticalAlignment: TextInput.AlignVCenter
        focus: true; clip: true
        color: Style.text; selectionColor: Style.accent; selectedTextColor: Style.ink
        font.family: Style.sans; font.features: Style.cut; font.pixelSize: 24; font.weight: Font.Light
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
        Label { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !input.text; text: Lang.t("Search programs"); color: Style.soft; font.pixelSize: 24; font.weight: Font.Light }
    }
    Label { y: 22; height: 42; anchors.right: parent.right; anchors.rightMargin: 36; verticalAlignment: Text.AlignVCenter; color: Style.soft; text: p.list.length ? Lang.n(p.list.length, "{n} program", "{n} programs") : "" }
    Rectangle { x: 32; y: 76; width: p.width - 64; height: 1; color: Style.line }
    Ui.SessionRow { id: power; look: p.look; session: p.d.session; x: 20; y: grid.y + grid.height + 8; width: p.width - 40; onChosen: p.dock.close(); onBack: input.forceActiveFocus() }
    GridView {
        id: grid
        x: 20; y: 88; width: p.cols * p.cw; height: p.shownRows * p.ch
        cellWidth: p.cw; cellHeight: p.ch; clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: p.list
        delegate: Item {
            id: app
            required property var modelData
            required property int index
            width: p.cw; height: p.ch
            Accessible.role: Accessible.Button
            Accessible.name: modelData.name
            Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 18
                color: Qt.rgba(1, 1, 1, am.containsMouse ? 0.12 : app.index === grid.currentIndex ? 0.08 : 0)
                Behavior on color { ColorAnimation { duration: Style.fast } } }
            AppIcon { name: app.modelData.name; anchors.horizontalCenter: parent.horizontalCenter; y: 16; width: 48; height: 48; source: app.modelData.icon
                scale: am.pressed ? 0.93 : 1
                Behavior on scale { NumberAnimation { duration: Style.fast } } }
            Label { x: 8; width: parent.width - 16; y: 72; height: 34; text: app.modelData.name; horizontalAlignment: Text.AlignHCenter; font.pixelSize: Style.note; wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: 0.95 }
            MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.start(app.index) }
        }
    }
    Rectangle {   // where we are in a long list
        visible: grid.contentHeight > grid.height + 1
        x: p.width - 14; width: 3; radius: 1.5; color: Qt.rgba(1, 1, 1, 0.4)
        y: grid.y + 4 + grid.visibleArea.yPosition * (grid.height - 8); height: Math.max(28, grid.visibleArea.heightRatio * (grid.height - 8))
    }
    Label { visible: !p.list.length; anchors.centerIn: grid; text: input.text ? Lang.t("No matching programs") : Lang.t("Loading programs"); color: Style.soft }
}
