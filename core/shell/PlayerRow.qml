import QtQuick
import org.kde.kirigami as Kirigami
// The signs of the players in the music panel, to choose which one is shown. Only with more than one player: else it is gone and takes no room.
// A theme gives the look of one place: `back` lies behind the sign and reads parent.shown and parent.over.
//   Shell.PlayerRow { d: p.d; back: Rectangle { radius: 9; color: parent.shown ? "#333" : "transparent" } }
Row {
    id: r
    property var d
    property Component back
    property color ring: "#ffffff"              // of the keyboard
    property int size: 20
    visible: d.players.length > 1
    spacing: 4
    Repeater {
        model: r.visible ? r.d.players.length : 0         // by number, so that the signs are not made anew with every title
        Item {
            id: s
            required property int index
            readonly property var player: r.d.players[index] ?? null
            readonly property bool shown: player?.shown ?? false
            readonly property alias over: m.containsMouse
            width: r.size + 16; height: r.size + 12
            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton; Accessible.checked: shown
            Accessible.name: (player?.name ?? "") + (player?.title ? ": " + player.title : "")
            Accessible.onPressAction: pick()
            Keys.onReturnPressed: pick()
            Keys.onSpacePressed: pick()
            function pick() { if (player) r.d.pickPlayer(player.id) }
            Loader { id: under; anchors.fill: parent; readonly property bool shown: s.shown; readonly property bool over: s.over; sourceComponent: r.back }
            Rectangle { visible: s.activeFocus; anchors.fill: parent; radius: 9; color: "transparent"; border.width: 2; border.color: r.ring }
            Kirigami.Icon { anchors.centerIn: parent; width: r.size; height: r.size; source: s.player?.icon || "audio-x-generic"; fallback: "audio-x-generic"; opacity: s.shown ? 1 : s.over ? 0.85 : 0.5 }
            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.pick() }
        }
    }
}
