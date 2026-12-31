import QtQuick
import QtQuick.Effects
// A piece at its place in the dock. The dock computes "x" and "goal"; both move with the same curve, so neighbours keep their distance on the way.
Item {
    id: i
    property string module
    property var dock
    property real goal: Style.unit
    property bool action: module !== ""
    property bool gone: false          // the open panel has taken over
    default property alias content: inner.data
    readonly property alias hovered: hover.hovered
    signal wheel(int steps)
    width: goal; height: Style.unit; y: dock.lead
    visible: !gone
    Behavior on x { enabled: i.dock.ready && i.visible; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
    Behavior on width { enabled: i.dock.ready; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
    Accessible.role: action ? Accessible.Button : Accessible.StaticText
    RectangularShadow { anchors.fill: parent; radius: Style.unit / 2; offset.y: 3; blur: 14; color: "#70000000" }
    Surface { anchors.fill: parent; lit: hover.hovered && i.action }
    HoverHandler { id: hover; cursorShape: i.action ? Qt.PointingHandCursor : Qt.ArrowCursor }
    MouseArea {
        id: press
        anchors.fill: parent
        property int acc: 0
        onClicked: i.action ? i.dock.toggle(i.module) : i.dock.close()
        onWheel: w => { acc += w.angleDelta.y; const n = Math.trunc(acc / 120); if (n) { acc -= n * 120; i.wheel(n) } }
    }
    Item { id: inner; anchors.fill: parent; clip: i.width < i.goal || i.width > i.goal + 0.5 
        opacity: press.pressed ? 0.7 : 1
        Behavior on opacity { NumberAnimation { duration: Style.quick } } }
}
