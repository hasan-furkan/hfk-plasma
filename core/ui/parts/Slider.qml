import QtQuick
// Horizontal slider, 0..to. It never changes `value` itself: on `moved(v)` whoever uses it sets the real thing. While dragged it shows the hand's position.
Item {
    id: s
    required property var look
    property real value: 0
    property real to: 100
    property real step: 5               // wheel and arrow keys
    property bool muted: false          // grey instead of the accent
    property string label: ""           // for screen readers
    property real drag: -1
    readonly property real shown: Math.max(0, Math.min(to, drag >= 0 ? drag : value))
    readonly property real reach: width - look.knobSize
    signal moved(real v)
    implicitWidth: 200; implicitHeight: look.iconSize
    opacity: enabled ? 1 : look.dim
    activeFocusOnTab: true
    function nudge(by) { moved(Math.max(0, Math.min(to, Math.round(value + by)))) }
    Keys.onLeftPressed: nudge(-step)
    Keys.onDownPressed: nudge(-step)
    Keys.onRightPressed: nudge(step)
    Keys.onUpPressed: nudge(step)
    Accessible.role: Accessible.Slider; Accessible.name: label
    Accessible.onIncreaseAction: nudge(step)
    Accessible.onDecreaseAction: nudge(-step)
    Rectangle { id: groove; width: parent.width; height: s.look.grooveSize; radius: height / 2; anchors.verticalCenter: parent.verticalCenter; color: s.look.groove }
    Rectangle { height: groove.height; radius: height / 2; anchors.verticalCenter: parent.verticalCenter; width: knob.x + knob.width / 2; color: s.muted ? s.look.faint : s.look.accent }
    Rectangle {
        id: knob
        width: s.look.knobSize; height: width; radius: width / 2; anchors.verticalCenter: parent.verticalCenter
        x: s.to > 0 ? s.shown / s.to * s.reach : 0
        color: s.look.knob; scale: area.pressed ? 1.12 : 1
        Behavior on scale { NumberAnimation { duration: s.look.fast } }
        Rectangle { visible: s.activeFocus; anchors { fill: parent; margins: -3 } radius: height / 2; color: "transparent"; border { width: 1; color: s.look.focus } }
    }
    MouseArea {
        id: area
        anchors { fill: parent; topMargin: -4; bottomMargin: -4 } cursorShape: Qt.PointingHandCursor; preventStealing: true
        property real wheelRest: 0
        function at(x) { s.drag = Math.round(Math.max(0, Math.min(1, (x - s.look.knobSize / 2) / s.reach)) * s.to); s.moved(s.drag) }
        onPressed: e => at(e.x)
        onPositionChanged: e => { if (pressed) at(e.x) }
        onReleased: s.drag = -1
        onCanceled: s.drag = -1
        onWheel: w => { wheelRest += w.angleDelta.y; const n = Math.trunc(wheelRest / 120); if (n) { wheelRest -= n * 120; s.nudge(n * s.step) } }
    }
}
