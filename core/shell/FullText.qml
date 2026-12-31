import QtQuick
// Lines of text that are never cut off: as high as they need, and from `limit` on they scroll (wheel, drag, arrow keys). For the title and artist of the music panels.
//   Shell.FullText { width: …; ink: Style.soft; Label { width: parent.width; wrapMode: Text.Wrap; … } }
Item {
    id: f
    property int limit: 320
    property int spacing: 3
    property color ink: "#80ffffff"             // of the thin bar beside the text, which is there only when it scrolls
    readonly property bool more: column.implicitHeight > limit
    default property alias lines: column.data
    implicitHeight: Math.min(limit, column.implicitHeight); height: implicitHeight
    activeFocusOnTab: more
    Accessible.role: Accessible.StaticText; Accessible.ignored: !more
    function roll(by) { flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, flick.contentY + by)) }
    Keys.onPressed: e => { const by = { [Qt.Key_Down]: 40, [Qt.Key_Up]: -40, [Qt.Key_PageDown]: height - 40, [Qt.Key_PageUp]: 40 - height, [Qt.Key_Home]: -1e6, [Qt.Key_End]: 1e6 }[e.key]; if (by && more) { roll(by); e.accepted = true } }
    Flickable {
        id: flick
        anchors.fill: parent; contentWidth: width; contentHeight: column.implicitHeight; clip: f.more; interactive: f.more; boundsBehavior: Flickable.StopAtBounds
        onContentHeightChanged: contentY = 0        // another track
        Column { id: column; width: flick.width; spacing: f.spacing }
    }
    Rectangle { visible: f.more; x: f.width + 6; width: f.activeFocus ? 4 : 3; radius: width / 2; color: f.ink; height: Math.max(24, f.height * flick.visibleArea.heightRatio); y: flick.visibleArea.yPosition * f.height }
}
