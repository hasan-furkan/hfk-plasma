import QtQuick
import "core/ui" as Ui
import "core/i18n.js" as Lang
// The volume as a block of light; below it the shared control: microphone, devices, programs.
PanelBody {
    id: p
    property var d
    property var look
    title: Lang.t("Sound"); note: (d.sound?.outputs ?? []).find(o => o.current)?.title ?? ""
    spacing: 14; tail: 16
    VolumeBlock { width: p.inner; d: p.d; focus: true }
    Item {
        width: p.inner; height: more.height
        Ui.SoundControl { id: more; x: -p.look.pad; width: parent.width + 2 * p.look.pad; look: p.look; data: p.d; volumeRow: false; maxHeight: 480 }
    }
}
