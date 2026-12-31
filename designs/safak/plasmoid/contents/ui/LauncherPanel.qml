import QtQuick
import "core/i18n.js" as Lang
import "core/ui" as Ui
FocusScope {
    focus: true
    id: p
    property var d
    property var dock
    required property var look
    readonly property int cols: 6
    readonly property var list: d.apps || []
    property int rows: 2
    property real tallest: 10000         // room above the dock
    readonly property int shownRows: Math.max(1, Math.min(rows, Math.floor((tallest - 116 - power.height) / 112)))
    onListChanged: if (!d.appQuery) rows = Math.max(2, Math.min(4, Math.ceil(list.length / cols)))
    implicitWidth: cols * 108 + 40; implicitHeight: 88 + 12 + shownRows * 112 + 16 + power.height
    Component.onCompleted: { d.appQuery = ""; input.forceActiveFocus() }
    Component.onDestruction: d.appQuery = ""
    function start(i) { if (i >= 0 && i < list.length) { d.launchApp(list[i].id); dock.close() } }
    Sky { width: parent.width; height: 88; radius: 24; footRadius: 0; rim: false; high: "#192338"; low: "#101827"; value: 100; strength: 0.55; reach: 0.7 }
    Glyph { name: "search"; x: 28; y: 30; width: 24; height: 24; weight: 1.8; color: Style.soft }
    TextInput {   // the search is the title of this panel: large, without a box
        id: input
        x: 68; y: 20; width: parent.width - 190; height: 44
        verticalAlignment: TextInput.AlignVCenter; focus: true; clip: true
        color: Style.text; selectionColor: Style.rose; selectedTextColor: Style.ink
        font.family: Style.sans; font.pixelSize: 24; font.weight: Font.Light
        Accessible.name: Lang.t("Search programs")
        onTextChanged: { p.d.appQuery = text; grid.currentIndex = 0 }
        Keys.onReturnPressed: p.start(grid.currentIndex)
        Keys.onEnterPressed: p.start(grid.currentIndex)
        Keys.onDownPressed: { const i = grid.currentIndex; grid.moveCurrentIndexDown(); if (grid.currentIndex === i) power.enter() }
        Keys.onUpPressed: grid.moveCurrentIndexUp()
        Keys.onTabPressed: grid.moveCurrentIndexRight()
        Keys.onRightPressed: e => { if (cursorPosition === text.length) grid.moveCurrentIndexRight(); else e.accepted = false }
        Keys.onLeftPressed: e => { if (!text) grid.moveCurrentIndexLeft(); else e.accepted = false }
        Keys.onEscapePressed: { if (text) text = ""; else p.dock.close() }
        Label { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !input.text; text: Lang.t("Search programs"); color: "#8f99ac"; font.pixelSize: 24; font.weight: Font.Light }
    }
    Label { anchors.right: parent.right; anchors.rightMargin: 28; y: 20; height: 44; verticalAlignment: Text.AlignVCenter; text: p.list.length ? (input.text ? Lang.n(p.list.length, "{n} result", "{n} results") : Lang.n(p.list.length, "{n} program", "{n} programs")) : ""; font.pixelSize: 14; color: Style.soft }
    Ui.SessionRow { id: power; look: p.look; session: p.d.session; x: 20; y: grid.y + grid.height + 8; width: p.width - 40; onChosen: p.dock.close(); onBack: input.forceActiveFocus() }
    GridView {
        id: grid
        x: 20; y: 100; width: p.cols * 108; height: p.shownRows * 112
        cellWidth: 108; cellHeight: 112; clip: true; boundsBehavior: Flickable.StopAtBounds
        model: p.list
        delegate: Item {
            id: app
            required property var modelData
            required property int index
            width: 108; height: 112
            Accessible.role: Accessible.Button; Accessible.name: modelData.name
            Accessible.onPressAction: p.start(index)
            Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 14
                visible: am.containsMouse || app.index === grid.currentIndex
                gradient: Gradient { GradientStop { position: 0; color: Qt.rgba(0.78, 0.86, 1, 0.06) } GradientStop { position: 1; color: app.index === grid.currentIndex ? Qt.rgba(0.90, 0.64, 0.56, 0.30) : Qt.rgba(0.78, 0.86, 1, 0.12) } } }
            AppIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 15; width: 48; height: 48; name: app.modelData.name; source: app.modelData.icon
                scale: am.pressed ? 0.94 : 1
                Behavior on scale { NumberAnimation { duration: Style.fast } } }
            Label { x: 7; y: 70; width: parent.width - 14; height: 34; horizontalAlignment: Text.AlignHCenter; text: app.modelData.name; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: 0.95 }
            MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.start(app.index) }
        }
    }
    Rectangle {   // place in a long list
        visible: grid.contentHeight > grid.height + 1
        x: p.width - 11; width: 3; radius: 1.5; color: Qt.rgba(0.78, 0.86, 1, 0.25)
        y: grid.y + grid.visibleArea.yPosition * grid.height; height: Math.max(28, grid.visibleArea.heightRatio * grid.height)
    }
    Label { visible: !p.list.length; anchors.centerIn: grid; text: input.text ? Lang.t("No matching programs") : Lang.t("Loading programs"); color: Style.soft }
}
