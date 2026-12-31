import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
// The track in the dock: cover, title, and under it the track counted in cells. The accent is the cell of now.
Item {
    id: t
    property var d
    property var piece                  // for its colours: light while its panel is open
    property real room: 112             // width of the text: from the room in the dock, never from the title
    width: 36 + 11 + room; height: 52
    Cover { y: 8; width: 36; height: 36; radius: 9; source: t.d.trackArt; title: t.d.trackTitle; tile: t.piece.open ? "#d9d9d5" : Style.lifted; ink: t.piece.fg; Shell.PlayerButton { d: t.d } }
    Item {
        x: 47; width: t.room; height: parent.height
        Txt { id: title; y: t.d.trackTimed ? 8 : 16; width: parent.width; font.pixelSize: 15; color: t.piece.fg }
        Shell.Fading { target: title; text: t.d.trackTitle || Lang.t("Music") }
        Item {
            id: cells
            visible: t.d.trackTimed; opacity: t.d.playing ? 1 : 0.5
            readonly property int count: Math.floor((parent.width - time.width - 7) / 7)
            readonly property int now: Math.min(count - 1, Math.floor(t.d.trackPosition * count))
            y: 34; height: 4
            Repeater { model: cells.count
                Rectangle { required property int index; x: index * 7; width: 5; height: 4; radius: 1
                    color: index === cells.now ? Style.accent : index < cells.now ? t.piece.fg : t.piece.open ? "#c4c4c0" : Style.empty } }
        }
        Txt { id: time; visible: t.d.trackTimed; anchors.right: parent.right; y: 41 - baselineOffset; width: Math.ceil(widest.advanceWidth) + 1; horizontalAlignment: Text.AlignRight; elide: Text.ElideNone; text: t.d.trackTime; font.pixelSize: 13; color: t.piece.quiet }
        TextMetrics { id: widest; font: time.font; text: t.d.trackTotal.replace(/\d/g, "0") }
    }
}
