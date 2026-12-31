import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
// The track in the dock, read like the instruments: what it is, and a level that runs under it.
Item {
    id: t
    property var d
    property real room: 112             // width of the text: from the room in the dock, never from the title
    Cover { x: 9; y: 9; width: 38; height: 38; radius: 12; source: t.d.trackArt; Shell.PlayerButton { d: t.d } }
    Item {
        x: 58; width: t.room; height: 56
        Label { id: title; y: t.d.trackTimed ? 8 : 16; width: parent.width; height: 24; verticalAlignment: Text.AlignVCenter; font.weight: Font.Medium }
        Shell.Fading { target: title; text: t.d.trackTitle || Lang.t("Music") }
        Rectangle {
            visible: t.d.trackTimed; y: 38; width: parent.width - time.width - 9; height: 2; radius: 1; color: Qt.rgba(1, 1, 1, 0.20); opacity: t.d.playing ? 1 : 0.5
            Rectangle { height: 2; radius: 1; color: Style.text; width: Math.round(parent.width * t.d.trackPosition) }
        }
        Label { id: time; visible: t.d.trackTimed; anchors.right: parent.right; y: 31; height: 16; verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignRight; elide: Text.ElideNone
            width: Math.ceil(widest.advanceWidth) + 1; text: t.d.trackTime; font.pixelSize: Style.small; color: Style.soft }
        TextMetrics { id: widest; font: time.font; text: t.d.trackTotal.replace(/\d/g, "0") }
    }
}
