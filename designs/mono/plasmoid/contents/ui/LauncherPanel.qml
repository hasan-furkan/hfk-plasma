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
    readonly property int cell: 108
    readonly property var list: d.apps || []
    property int rows: 2
    property real tallest: 10000         // room above the dock
    readonly property int shownRows: Math.max(1, Math.min(rows, Math.floor((tallest - 116 - power.height) / cell)))
    function fit() { if (!d.appQuery) rows = Math.max(2, Math.min(4, Math.ceil(list.length / cols))) }
    onListChanged: fit()
    implicitWidth: cols * cell + 40
    implicitHeight: 96 + shownRows * cell + 20 + power.height
    Component.onCompleted: { d.appQuery = ""; fit(); input.forceActiveFocus() }
    Component.onDestruction: d.appQuery = ""
    function start(i) { if (i >= 0 && i < list.length) { d.launchApp(list[i].id); dock.close() } }
    TextInput {   // the search is simply large type
        id: input
        x: 32; y: 30; width: parent.width - 64 - count.width - 16; height: 40
        focus: true; clip: true; verticalAlignment: TextInput.AlignVCenter
        color: Style.text; selectionColor: Style.accent; selectedTextColor: Style.ink
        font.family: Style.face; font.pixelSize: 32; font.weight: Font.Medium; font.letterSpacing: -0.8
        Accessible.name: Lang.t("Search programs")
        cursorDelegate: Rectangle { width: 3; radius: 1.5; color: Style.accent; visible: input.activeFocus }
        onTextChanged: { p.d.appQuery = text; grid.currentIndex = 0 }
        Keys.onReturnPressed: p.start(grid.currentIndex)
        Keys.onEnterPressed: p.start(grid.currentIndex)
        Keys.onDownPressed: { const i = grid.currentIndex; grid.moveCurrentIndexDown(); if (grid.currentIndex === i) power.enter() }
        Keys.onUpPressed: grid.moveCurrentIndexUp()
        Keys.onTabPressed: grid.moveCurrentIndexRight()
        Keys.onRightPressed: e => { if (cursorPosition === text.length) grid.moveCurrentIndexRight(); else e.accepted = false }
        Keys.onLeftPressed: e => { if (text === "") grid.moveCurrentIndexLeft(); else e.accepted = false }
        Keys.onEscapePressed: { if (text) text = ""; else p.dock.close() }
        Txt { x: 8; anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: Lang.t("Search programs"); color: Style.faint; font.pixelSize: 32; font.letterSpacing: -0.8 }
    }
    Txt { id: count; anchors.right: parent.right; anchors.rightMargin: 32; y: 61 - baselineOffset; text: input.text ? Lang.n(p.list.length, "{n} result", "{n} results") : Lang.n(p.list.length, "{n} program", "{n} programs"); color: Style.soft; font.weight: Font.Normal }
    Ui.SessionRow { id: power; look: p.look; session: p.d.session; x: 20; y: grid.y + grid.height + 8; width: p.width - 40; onChosen: p.dock.close(); onBack: input.forceActiveFocus() }
    GridView {
        id: grid
        x: 20; y: 96; width: p.cols * p.cell; height: p.shownRows * p.cell
        cellWidth: p.cell; cellHeight: p.cell; clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Style.fast
        model: p.list
        delegate: Item {
            id: app
            required property var modelData
            required property int index
            width: p.cell; height: p.cell
            Accessible.role: Accessible.Button; Accessible.name: modelData.name
            Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 16
                color: m.pressed ? Style.lifted : m.containsMouse || app.index === grid.currentIndex ? Style.raised : "transparent"
                Behavior on color { ColorAnimation { duration: Style.fast } } }
            AppIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: 48; height: 48; name: app.modelData.name; source: app.modelData.icon }
            Txt { x: 8; width: parent.width - 16; y: 68; wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: 0.92; horizontalAlignment: Text.AlignHCenter; text: app.modelData.name; font.pixelSize: 13; font.weight: Font.Normal }
            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.start(app.index) }
        }
    }
    Rectangle {   // where we are in a long list
        visible: grid.contentHeight > grid.height + 1
        x: p.width - 13; width: 4; radius: 2; color: Style.empty
        y: grid.y + grid.visibleArea.yPosition * grid.height; height: Math.max(28, grid.visibleArea.heightRatio * grid.height)
    }
    Txt { visible: !p.list.length; anchors.centerIn: grid; text: input.text ? Lang.t("No matching programs") : Lang.t("Loading programs"); color: Style.soft; font.pixelSize: 16; font.weight: Font.Normal }
}
