import QtQuick
import "core/i18n.js" as Lang
Body {
    id: p
    property var d
    property alias control: list.control        // devices and programs, from core/ui
    title: Lang.t("Sound")
    note: (d.sound?.outputs ?? []).find(o => o.current)?.title ?? ""
    Item {
        width: parent.width; height: 90
        Fig { size: 128; value: Style.num(p.d.volume); color: p.d.muted ? Style.faint : Style.text }
        Push { anchors.right: parent.right; anchors.bottom: parent.bottom; glyph: p.d.muted ? "mute" : p.d.volume < 40 ? "speaker" : "loud"; strong: p.d.muted; label: p.d.muted ? Lang.t("Unmute") : Lang.t("Mute"); onClicked: p.d.toggleMute() }
    }
    Slider { width: parent.width; d: p.d; focus: true }
    Reach { id: list }
}
