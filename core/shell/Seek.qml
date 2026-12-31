import QtQuick
import "../i18n.js" as Lang
// The progress of the track as something to take hold of: click or drag, the jump happens on release. The line itself is drawn by the theme inside, from `at`.
//   Shell.Seek { d: p.d; width: …; Bar { anchors.verticalCenter: parent.verticalCenter; width: parent.width; level: parent.parent.at * 100 } }
Item {
    id: s
    property var d
    property color ground: "#f2f2f2"            // of the small sign with the time under the pointer
    property color ink: "#161616"
    property font font
    property real radius: 6
    readonly property bool usable: d.canSeek
    readonly property bool dragging: area.pressed && area.valid
    readonly property real under: Math.max(0, Math.min(1, area.mouseX / Math.max(1, width)))
    readonly property real at: dragging ? under : goal >= 0 ? goal : d.trackPosition
    readonly property bool lit: usable && (area.containsMouse || dragging || activeFocus)
    property real goal: -1                      // jumped, and the player has not told its new place yet
    height: 24                                  // much taller than any line in it
    activeFocusOnTab: usable
    function jump(to) { goal = Math.max(0, Math.min(1, to)); d.seekTo(goal * d.trackLength); settle.restart() }
    Timer { id: settle; interval: 900; onTriggered: s.goal = -1 }
    Keys.onPressed: e => { const by = { [Qt.Key_Right]: 5, [Qt.Key_Left]: -5 }[e.key]; if (by && usable) { jump((at * d.trackLength + by) / d.trackLength); e.accepted = true } }
    Accessible.role: Accessible.Slider; Accessible.name: Lang.t("Position in the track {time}", { time: d.trackTimes })
    MouseArea {
        id: area
        property bool valid: false              // Escape and a new track let go without a jump
        anchors.fill: parent; enabled: s.usable; hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor
        onPressed: valid = true
        onCanceled: valid = false
        onReleased: { if (valid) s.jump(s.under); valid = false }
    }
    Connections { target: s.d; function onTrackIdChanged() { area.valid = false; s.goal = -1 } }
    Rectangle {
        z: 5; visible: s.dragging; x: Math.max(0, Math.min(s.width - width, s.at * s.width - width / 2)); y: 1 - height
        width: Math.ceil(time.implicitWidth) + 14; height: Math.ceil(time.implicitHeight) + 6; radius: s.radius; color: s.ground
        Text { id: time; anchors.centerIn: parent; text: s.d.minutes(s.at * s.d.trackLength); font: s.font; color: s.ink; textFormat: Text.PlainText }
    }
}
