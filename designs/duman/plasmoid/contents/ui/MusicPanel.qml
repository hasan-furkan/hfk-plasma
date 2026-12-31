import QtQuick
import QtQuick.Layouts
import "core/shell" as Shell
import "core/i18n.js" as Lang
PanelBody {
    id: p
    property var d
    title: Lang.t("Music")
    note: d.playing ? Lang.t("Playing") : Lang.t("Paused")
    RowLayout {
        Layout.fillWidth: true; spacing: 18
        Cover { source: p.d.trackArt; Layout.preferredWidth: 104; Layout.preferredHeight: 104; radius: 14; Shell.PlayerButton { d: p.d } }
        Shell.FullText {
            Layout.fillWidth: true; ink: Style.faint
            Label { text: p.d.trackTitle || Lang.t("Unknown track"); font.family: Style.serif; font.pixelSize: text.length > 140 ? 16 : text.length > 40 ? 19 : 22; font.weight: Font.Medium; width: parent.width; wrapMode: Text.Wrap }
            Label { text: p.d.trackArtist; visible: text !== ""; font.pixelSize: 15; color: Style.soft; width: parent.width; wrapMode: Text.Wrap }
        }
    }
    RowLayout {
        visible: p.d.trackTimed; Layout.fillWidth: true; Layout.topMargin: 4; spacing: 14
        Shell.Seek {
            id: seek
            d: p.d; Layout.fillWidth: true; Layout.preferredHeight: 24; ground: "#f0c4b6"; ink: Style.ink; radius: 8; font { family: Style.sans; pixelSize: 13; weight: Font.DemiBold }
            Meter { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; value: seek.at * 100; tint: Style.music; held: seek.dragging || seek.goal >= 0 }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; x: Math.max(0, Math.min(seek.width - width, seek.at * seek.width - width / 2)); width: seek.lit ? 13 : 7; height: width; radius: width / 2; color: "#f0c4b6"; Behavior on width { NumberAnimation { duration: Style.fast } } }
        }
        Label { text: p.d.trackTimes; font.pixelSize: 13; color: Style.soft }
    }
    Item {
        Layout.fillWidth: true; Layout.preferredHeight: 52
        RowLayout {
            id: keys
            anchors.centerIn: parent; spacing: 20
            IconButton { size: 42; glyphSize: 24; glyph: "previous"; label: Lang.t("Previous track"); onClicked: p.d.previousTrack() }
            IconButton { size: 52; glyphSize: 26; glyph: p.d.playing ? "pause" : "play"; filled: true; tint: Style.music; label: p.d.playing ? Lang.t("Pause") : Lang.t("Play"); onClicked: p.d.playPause() }
            IconButton { size: 42; glyphSize: 24; glyph: "next"; label: Lang.t("Next track"); onClicked: p.d.nextTrack() }
        }
        Shell.ModeSign { kind: "shuffle"; mode: p.d.shuffle; color: Style.music; quiet: Style.soft; hover: Style.hover; anchors { right: keys.left; rightMargin: 18; verticalCenter: keys.verticalCenter } onClicked: p.d.toggleShuffle() }
        Shell.ModeSign { kind: "repeat"; mode: p.d.repeat; color: Style.music; quiet: Style.soft; hover: Style.hover; anchors { left: keys.right; leftMargin: 18; verticalCenter: keys.verticalCenter } onClicked: p.d.cycleRepeat() }
    }
    Shell.PlayerRow {
        d: p.d; ring: Style.music; Layout.alignment: Qt.AlignHCenter
        back: Rectangle { radius: height / 2; color: parent.shown ? Qt.alpha(Style.music, 0.22) : parent.over ? Style.hover : "transparent" }
    }
}
