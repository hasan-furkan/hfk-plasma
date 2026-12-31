import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
Item {
    id: p
    property var d
    implicitWidth: 420; implicitHeight: seek.y + 42 + (others.visible ? (p.d.trackTimed ? 40 : 10) : 0)
    Hero { anchors.fill: parent; alone: true; reach: 0.40; value: Style.known(p.d.trackPosition) ? p.d.trackPosition * 100 : NaN }
    Cover { x: 24; y: 24; width: 132; height: 132; radius: 14; source: p.d.trackArt; Shell.PlayerButton { d: p.d } }
    Shell.FullText {
        id: words
        x: 180; y: 27; width: parent.width - 204; ink: Style.soft
        Label { width: parent.width; text: p.d.trackTitle || Lang.t("Unknown track"); font.pixelSize: text.length > 140 ? 17 : text.length > 40 ? 20 : 24; font.weight: Font.Light; wrapMode: Text.Wrap }
        Label { width: parent.width; text: p.d.trackArtist; color: Style.soft; wrapMode: Text.Wrap }
    }
    Label { visible: p.d.trackTimed; id: times; anchors.right: parent.right; anchors.rightMargin: 24; y: seek.y + 3; text: p.d.trackTimes; font.pixelSize: 14; font.features: ({ "tnum": 1 }); color: "#e6e1e2" }
    Shell.Seek {      // the horizon of the dock, longer
        id: seek
        visible: p.d.trackTimed; d: p.d; x: 24; y: keys.y + 62; width: parent.width - 48 - times.width - 16
        ground: "#ffe0c6"; ink: Style.ink; radius: 8; font { family: Style.sans; pixelSize: 13; weight: Font.Medium }
        Rectangle { y: 11; width: parent.width; height: 2; radius: 1; color: Qt.rgba(0.78, 0.86, 1, 0.24) }
        Item { y: 11; width: Math.round(seek.at * seek.width); height: 2; clip: true
            Rectangle { width: seek.width; height: 2; radius: 1
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Style.dawn(0.22) } GradientStop { position: 0.5; color: Style.dawn(0.62) } GradientStop { position: 1; color: Style.dawn(1) } } } }
        Rectangle { readonly property real size: seek.lit ? 14 : 10; x: Math.max(0, Math.min(seek.width - size, seek.at * seek.width - size / 2)); y: 12 - size / 2; width: size; height: size; radius: size / 2; color: Style.dawn(Math.max(0.7, seek.at)) }
    }
    Row {
        id: keys
        x: 288 - width / 2; y: Math.max(108, words.y + words.height + 12); spacing: 6
        IconButton { y: 4; name: "previous"; label: Lang.t("Previous track"); onClicked: p.d.previousTrack() }
        IconButton { width: 48; height: 48; glyph: 24; strong: true; name: p.d.playing ? "pause" : "play"; label: p.d.playing ? Lang.t("Pause") : Lang.t("Play"); onClicked: p.d.playPause() }
        IconButton { y: 4; name: "next"; label: Lang.t("Next track"); onClicked: p.d.nextTrack() }
    }
    Shell.ModeSign { kind: "shuffle"; mode: p.d.shuffle; color: Style.peach; quiet: "#b9c0cf"; hover: Qt.rgba(0.78, 0.86, 1, 0.13); anchors { right: keys.left; rightMargin: 2; verticalCenter: keys.verticalCenter } onClicked: p.d.toggleShuffle() }
    Shell.ModeSign { kind: "repeat"; mode: p.d.repeat; color: Style.peach; quiet: "#b9c0cf"; hover: Qt.rgba(0.78, 0.86, 1, 0.13); anchors { left: keys.right; leftMargin: 2; verticalCenter: keys.verticalCenter } onClicked: p.d.cycleRepeat() }
    Shell.PlayerRow {      // light below the one that is shown
        id: others
        d: p.d; ring: Style.peach; x: 288 - width / 2; y: seek.y + (p.d.trackTimed ? 34 : 0)
        back: Item {
            Rectangle { visible: parent.parent.over && !parent.parent.shown; anchors.fill: parent; radius: 9; color: Qt.rgba(0.78, 0.86, 1, 0.10) }
            Rectangle { visible: parent.parent.shown; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 18; radius: 9
                gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: Qt.alpha(Style.peach, 0.42) } } }
        }
    }
}
