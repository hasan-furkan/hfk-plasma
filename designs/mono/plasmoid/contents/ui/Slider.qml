import QtQuick
import "core/i18n.js" as Lang
// Volume as one thick bar: the whole surface can be dragged.
Rectangle {
    id: s
    property var d
    readonly property real v: Style.known(d.volume) ? Math.max(0, Math.min(100, d.volume)) : 0
    height: 56; radius: 16; color: Style.raised
    activeFocusOnTab: true
    border.width: activeFocus ? 2 : 0; border.color: Style.soft
    Accessible.role: Accessible.Slider; Accessible.name: Lang.t("Volume")
    Keys.onLeftPressed: d.setVolume(v - 5)
    Keys.onRightPressed: d.setVolume(v + 5)
    Rectangle {
        x: 4; y: 4; height: parent.height - 8; radius: 12
        width: 24 + (parent.width - 8 - 24) * s.v / 100
        color: s.d.muted ? "#4a4e51" : m.containsMouse ? "#ffffff" : Style.text
        Rectangle { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; width: 4; height: m.pressed ? 28 : 20; radius: 2; color: s.d.muted ? Style.soft : Style.accent
            Behavior on height { NumberAnimation { duration: Style.fast } } }
    }
    MouseArea {
        id: m
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        function go(x) { s.d.setVolume((x - 16) / (width - 32) * 100) }
        onPressed: e => go(e.x)
        onPositionChanged: e => { if (pressed) go(e.x) }
        onWheel: w => s.d.setVolume(s.v + (w.angleDelta.y > 0 ? 5 : -5))
    }
}
