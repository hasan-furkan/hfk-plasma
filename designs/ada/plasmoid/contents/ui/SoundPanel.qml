import QtQuick
import QtQuick.Layouts
import "core/ui" as Ui
import "core/i18n.js" as Lang
// The volume is a capsule as tall as the dock: drag anywhere on it. Its left end mutes. Below it the shared control: microphone, devices, programs.
Body {
    id: b
    spacing: 16; foot: 8
    property var look
    readonly property real v: Style.known(b.d?.volume) ? Math.max(0, Math.min(100, b.d.volume)) : 0
    Figure { value: b?.d?.muted ? Lang.c("volume", "Muted") : Style.pct(b?.d?.volume); side: ""; sideNote: (b?.d?.sound?.outputs ?? []).find(o => o.current)?.title ?? "" }
    Rectangle {
        id: track
        Layout.fillWidth: true; implicitHeight: Style.unit; radius: height / 2; color: Style.track
        activeFocusOnTab: true; focus: true
        Accessible.role: Accessible.Slider; Accessible.name: Lang.t("Volume")
        Keys.onLeftPressed: b.d.setVolume(b.v - 5)
        Keys.onRightPressed: b.d.setVolume(b.v + 5)
        Rectangle { height: parent.height; radius: height / 2; color: b.d.muted ? "#66676c" : Style.accent; width: Math.round(height + (track.width - height) * b.v / 100)
            Behavior on color { ColorAnimation { duration: Style.quick } }
            Rectangle { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; width: 4; height: 18; radius: 2; color: Style.ink; opacity: 0.55; visible: b.v > 8 } }
        Glyph { x: 14; anchors.verticalCenter: parent.verticalCenter; name: b.d.muted ? "mute" : "volume"; color: Style.ink }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor; preventStealing: true
            property bool dragging: false
            function go(x) { b.d.setVolume(Math.round((x - Style.unit / 2) / (width - Style.unit) * 100)) }
            onPressed: e => { dragging = e.x > 44; if (dragging) go(e.x) }
            onPositionChanged: e => { if (dragging) go(e.x) }
            onClicked: e => { if (!dragging) b.d.toggleMute() }
            onWheel: w => b.d.setVolume(b.v + (w.angleDelta.y > 0 ? 5 : -5))
        }
    }
    Item {
        Layout.fillWidth: true; implicitHeight: more.height
        Ui.SoundControl { id: more; x: -12; width: parent.width + 24; look: b.look; data: b.d; volumeRow: false; maxHeight: 480 }
    }
}
