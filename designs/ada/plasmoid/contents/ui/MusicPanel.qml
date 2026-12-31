import QtQuick
import QtQuick.Layouts
import "core/shell" as Shell
import "core/i18n.js" as Lang
Body {
    id: b
    spacing: 18
    RowLayout {
        spacing: 18
        Cover { Layout.preferredWidth: 96; Layout.preferredHeight: 96; radius: 16; source: b.d.trackArt; Shell.PlayerButton { d: b.d } }
        ColumnLayout {
            spacing: 2
            Shell.FullText {
                Layout.fillWidth: true; spacing: 2; ink: Style.soft
                T { width: parent.width; text: b.d.trackTitle || Lang.t("Nothing is playing"); font.pixelSize: text.length > 140 ? 15 : text.length > 40 ? 18 : 21; font.weight: Font.DemiBold; wrapMode: Text.Wrap }
                T { width: parent.width; text: b.d.trackArtist; color: Style.soft; wrapMode: Text.Wrap }
            }
            Item { Layout.topMargin: 6; Layout.fillWidth: true; Layout.preferredHeight: 44
            RowLayout { id: keys; anchors.centerIn: parent; spacing: 3
                Round { glyph: "previous"; label: Lang.t("Previous track"); onClicked: b.d.previousTrack() }
                Round { glyph: b.d.playing ? "pause" : "play"; label: b.d.playing ? Lang.t("Pause") : Lang.t("Play"); strong: true; implicitWidth: 44; implicitHeight: 44; onClicked: b.d.playPause() }
                Round { glyph: "next"; label: Lang.t("Next track"); onClicked: b.d.nextTrack() }
            }
            Shell.ModeSign { kind: "shuffle"; mode: b.d.shuffle; color: Style.accent; quiet: Style.soft; hover: "#3a3b40"; anchors { right: keys.left; rightMargin: 1; verticalCenter: keys.verticalCenter } onClicked: b.d.toggleShuffle() }
            Shell.ModeSign { kind: "repeat"; mode: b.d.repeat; color: Style.accent; quiet: Style.soft; hover: "#3a3b40"; anchors { left: keys.right; leftMargin: 1; verticalCenter: keys.verticalCenter } onClicked: b.d.cycleRepeat() }
            }
        }
    }
    Shell.Seek {
        id: seek
        visible: b.d.trackTimed; d: b.d; Layout.fillWidth: true; Layout.preferredHeight: 24; Layout.topMargin: -6; ground: Style.accent; ink: Style.ink; radius: 11; font { family: Style.sans; pixelSize: 13; weight: Font.DemiBold }
        Bar { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: seek.lit ? 10 : 6; value: seek.at * 100; fill: Style.accent; Behavior on height { NumberAnimation { duration: Style.quick } } }
    }
    Shell.PlayerRow {
        d: b.d; ring: Style.accent; Layout.alignment: Qt.AlignHCenter; Layout.topMargin: -8
        back: Rectangle { radius: height / 2; color: parent.over ? "#3a3b40" : "transparent"; border.width: parent.shown ? 2 : 0; border.color: Style.accent }
    }
}
