import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
// The track in the dock: a round cover, the title, and a capsule that fills up.
Item {
    id: t
    property var d
    property real room: 112             // width of the text: from the room in the dock, never from the title
    implicitWidth: 50 + room + 20; height: Style.unit
    Cover { x: 6; y: 6; width: 36; height: 36; radius: 18; source: t.d.trackArt; Shell.PlayerButton { d: t.d } }
    Item {
        x: 50; width: t.room; height: parent.height
        T { id: title; y: t.d.trackTimed ? 6 : 0; height: t.d.trackTimed ? 20 : parent.height; width: parent.width; verticalAlignment: Text.AlignVCenter; font.weight: Font.DemiBold }
        Shell.Fading { target: title; text: t.d.trackTitle || Lang.t("Music") }
        Rectangle {
            visible: t.d.trackTimed; y: 33; width: parent.width - time.width - 9; height: 4; radius: 2; color: Style.track; opacity: t.d.playing ? 1 : 0.5
            Rectangle { height: 4; radius: 2; color: Style.accent; width: Math.max(4, Math.round(parent.width * t.d.trackPosition)) }
        }
        T { id: time; visible: t.d.trackTimed; anchors.right: parent.right; y: 27; height: 16; verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignRight; elide: Text.ElideNone
            width: Math.ceil(widest.advanceWidth) + 1; text: t.d.trackTime; font.pixelSize: 12; color: Style.soft; font.features: { "tnum": 1 } }
        TextMetrics { id: widest; font: time.font; text: t.d.trackTotal }
    }
}
