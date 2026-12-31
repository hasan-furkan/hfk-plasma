import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
Body {
    id: p
    property var d
    title: Lang.t("Music")
    note: d.playing ? Lang.t("Playing") : Lang.t("Paused")
    Row {
        width: parent.width; spacing: 20
        Cover { id: art; width: 128; height: 128; radius: 18; source: p.d.trackArt; title: p.d.trackTitle; Shell.PlayerButton { d: p.d } }
        Shell.FullText {
            width: parent.width - 148; anchors.verticalCenter: parent.verticalCenter; spacing: 6; ink: Style.soft
            Txt { width: parent.width; text: p.d.trackTitle || Lang.t("Unknown track"); font.pixelSize: text.length > 140 ? 17 : text.length > 40 ? 22 : 28; font.letterSpacing: -0.6; lineHeight: 0.95; wrapMode: Text.Wrap }
            Txt { width: parent.width; text: p.d.trackArtist; font.pixelSize: 15; font.weight: Font.Normal; color: Style.soft; wrapMode: Text.Wrap }
        }
    }
    Item {
        visible: p.d.trackTimed; width: parent.width; height: 24
        Shell.Seek {
            id: seek
            d: p.d; width: parent.width - times.width - 16; ground: Style.text; ink: Style.ink; radius: 6; font { family: Style.face; pixelSize: 14; weight: Font.Medium }
            Rectangle { y: 9; width: parent.width; height: 6; radius: 3; color: Style.raised }
            Rectangle { y: 9; width: Math.max(6, seek.width * seek.at); height: 6; radius: 3; color: Style.text }
            Rectangle { x: Math.max(0, Math.min(seek.width - width, seek.width * seek.at - width / 2)); y: seek.lit ? 1 : 4; width: seek.lit ? 6 : 4; height: 24 - 2 * y; radius: 2; color: Style.accent }
        }
        Txt { id: times; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: p.d.trackTimes; color: Style.soft }
    }
    Item {
        width: parent.width; height: 64
        Row {
            id: keys
            anchors.centerIn: parent; spacing: 16
            Push { anchors.verticalCenter: parent.verticalCenter; width: 48; glyph: "next"; mirrored: true; label: Lang.t("Previous track"); onClicked: p.d.previousTrack() }
            Push { width: 64; strong: true; glyph: p.d.playing ? "pause" : "play"; label: p.d.playing ? Lang.t("Pause") : Lang.t("Play"); onClicked: p.d.playPause() }
            Push { anchors.verticalCenter: parent.verticalCenter; width: 48; glyph: "next"; label: Lang.t("Next track"); onClicked: p.d.nextTrack() }
        }
        Shell.ModeSign { kind: "shuffle"; mode: p.d.shuffle; color: Style.text; quiet: Style.soft; hover: Style.raised; ring: Style.accent; round: false; weight: 2.1; anchors { right: keys.left; rightMargin: 18; verticalCenter: keys.verticalCenter } onClicked: p.d.toggleShuffle() }
        Shell.ModeSign { kind: "repeat"; mode: p.d.repeat; color: Style.text; quiet: Style.soft; hover: Style.raised; ring: Style.accent; round: false; weight: 2.1; anchors { left: keys.right; leftMargin: 18; verticalCenter: keys.verticalCenter } onClicked: p.d.cycleRepeat() }
    }
    Shell.PlayerRow {      // the accent marks the one of now
        d: p.d; ring: Style.accent; anchors.horizontalCenter: parent.horizontalCenter
        back: Rectangle { radius: 9; color: parent.shown || parent.over ? Style.raised : "transparent"
            Rectangle { visible: parent.parent.shown; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } width: 10; height: 3; radius: 1; color: Style.accent } }
    }
}
