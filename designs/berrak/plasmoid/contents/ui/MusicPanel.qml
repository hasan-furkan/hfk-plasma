import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
PanelBody {
    id: p
    property var d
    title: Lang.t("Music"); note: d.playing ? Lang.t("Playing") : Lang.t("Paused")
    spacing: 22
    Item {
        width: p.inner; height: Math.max(104, words.height)
        Cover { width: 104; height: 104; radius: 18; source: p.d.trackArt; Shell.PlayerButton { d: p.d } }
        Shell.FullText { id: words; x: 124; width: parent.width - 124; anchors.verticalCenter: parent.verticalCenter; spacing: 4; ink: Style.soft
            Label { width: parent.width; text: p.d.trackTitle || Lang.t("Unknown track"); font.pixelSize: text.length > 140 ? 16 : text.length > 40 ? 20 : 24; wrapMode: Text.Wrap; lineHeight: 0.95 }
            Label { width: parent.width; text: p.d.trackArtist; color: Style.soft; wrapMode: Text.Wrap } }
    }
    Item { visible: p.d.trackTimed; width: p.inner; height: 24
        Shell.Seek {
            id: seek
            d: p.d; width: parent.width - times.width - 16; ground: Style.text; ink: Style.ink; radius: 8; font { family: Style.sans; pixelSize: Style.note; weight: Font.Medium }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; radius: 2; color: Qt.rgba(1, 1, 1, 0.18) }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: seek.width * seek.at; height: 4; radius: 2; color: Style.text }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; x: Math.max(0, Math.min(seek.width - width, seek.at * seek.width - width / 2)); width: 14; height: 14; radius: 7; color: Style.text; opacity: seek.lit ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Style.fast } } }
        }
        Label { id: times; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: p.d.trackTimes; font.pixelSize: Style.note; color: Style.soft } }
    Item {
        width: p.inner; height: 56
        Row {
            id: keys
            anchors.centerIn: parent; spacing: 20
            IconButton { anchors.verticalCenter: parent.verticalCenter; width: 44; height: 44; symbol: "previous"; hint: Lang.t("Previous track"); onClicked: p.d.previousTrack() }
            IconButton { width: 56; height: 56; filled: true; glyph: 24; symbol: p.d.playing ? "pause" : "play"; hint: p.d.playing ? Lang.t("Pause") : Lang.t("Play"); onClicked: p.d.playPause() }
            IconButton { anchors.verticalCenter: parent.verticalCenter; width: 44; height: 44; symbol: "next"; hint: Lang.t("Next track"); onClicked: p.d.nextTrack() }
        }
        Shell.ModeSign { kind: "shuffle"; mode: p.d.shuffle; color: Style.text; quiet: Style.soft; hover: Qt.rgba(1, 1, 1, 0.14); anchors { right: keys.left; rightMargin: 18; verticalCenter: keys.verticalCenter } onClicked: p.d.toggleShuffle() }
        Shell.ModeSign { kind: "repeat"; mode: p.d.repeat; color: Style.text; quiet: Style.soft; hover: Qt.rgba(1, 1, 1, 0.14); anchors { left: keys.right; leftMargin: 18; verticalCenter: keys.verticalCenter } onClicked: p.d.cycleRepeat() }
    }
    Shell.PlayerRow {
        d: p.d; ring: Style.accent; anchors.horizontalCenter: parent.horizontalCenter
        back: Rectangle { radius: 12; color: Qt.rgba(1, 1, 1, parent.shown ? 0.12 : parent.over ? 0.08 : 0); border.width: parent.shown ? 1 : 0; border.color: Qt.rgba(1, 1, 1, 0.55) }
    }
}
