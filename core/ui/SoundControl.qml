import QtQuick
import "parts" as Parts
import "../i18n.js" as Lang
// Sound panel: volume, microphone, choice of the device, volume of each program. Needs data.sound (core/services/Sound.qml).
Parts.Scroll {
    id: ui
    required property var data
    readonly property var s: data.sound
    readonly property bool shown: visible
    property bool volumeRow: true               // false: the theme draws the main volume itself
    // Some programs name no icon for their sound: take the one of the installed program with that name
    function pictureOf(p) {
        if (!p || !/^audio-/.test(p.icon)) return p?.icon ?? ""
        const name = p.title.toLowerCase(), app = (ui.data.programs?.item?.all ?? []).find(a => a.name.toLowerCase() === name || a.id.replace(/\.desktop$/, "").toLowerCase() === name)
        return app?.icon || p.icon
    }
    readonly property int iconRoom: look.pad * 2 + look.iconSize
    onShownChanged: if (s) s.wanted = shown
    Component.onCompleted: if (s) s.wanted = shown
    Component.onDestruction: if (s) s.wanted = false

    component Level: Item {              // mute button, slider, number
        id: l
        property real value: 0
        property bool muted: false
        property string icon: ""
        property string label: ""
        signal moved(real v)
        signal mute()
        width: ui.contentItem.width; implicitWidth: 320; implicitHeight: ui.look.row
        Parts.Button { id: button; look: ui.look; quiet: true; icon: l.icon; label: l.muted ? Lang.t("Unmute {name}", { name: l.label }) : Lang.t("Mute {name}", { name: l.label }); checked: false; x: ui.look.pad + (ui.look.iconSize - width) / 2; anchors.verticalCenter: parent.verticalCenter; onClicked: l.mute() }
        Parts.Slider { look: ui.look; label: l.label; value: l.value; muted: l.muted; anchors { left: parent.left; leftMargin: ui.iconRoom; right: number.left; rightMargin: ui.look.pad; verticalCenter: parent.verticalCenter } onMoved: v => l.moved(v) }
        Parts.Txt { id: number; look: ui.look; text: l.muted ? Lang.t("Muted") : Lang.percent(l.value); small: l.muted; horizontalAlignment: Text.AlignRight; width: ui.look.textSize * 3.2; anchors { right: parent.right; rightMargin: ui.look.pad; verticalCenter: parent.verticalCenter } }
    }
    component Choices: Flow {            // small buttons for one of several ports or profiles
        id: choices
        property bool offered: false
        property var items: []
        signal chosen(int index)
        visible: offered && items.length > 1
        x: ui.iconRoom; width: (parent?.width ?? 0) - x - ui.look.pad; spacing: ui.look.gap; topPadding: ui.look.gap; bottomPadding: ui.look.gap
        Repeater {
            model: choices.visible ? choices.items : []
            Parts.Button { required property var modelData; look: ui.look; text: modelData.label; checked: modelData.active; onClicked: if (!modelData.active) choices.chosen(modelData.index) }
        }
    }
    component Devices: Parts.Each {      // the ways to play sound; the chosen one offers its ports and profiles
        id: list
        delegate: Column {
            id: entry
            required property string key
            readonly property var it: list.of(key)
            width: parent?.width ?? 0
            Parts.Row { look: ui.look; width: parent.width; icon: entry.it?.icon ?? ""; title: entry.it?.title ?? ""; note: entry.it?.note ?? ""; selected: entry.it?.current ?? false; onClicked: ui.s.choose(entry.key)
                Rectangle { visible: entry.it?.current ?? false; width: ui.look.gap; height: width; radius: width / 2; color: ui.look.accent; anchors.verticalCenter: parent.verticalCenter }
            }
            Choices { offered: entry.it?.current ?? false; items: entry.it?.ports ?? []; onChosen: i => ui.s.setPort(entry.key, i) }
            Choices { offered: entry.it?.current ?? false; items: entry.it?.profiles ?? []; onChosen: i => ui.s.setProfile(entry.key, i) }
        }
    }
    component Empty: Parts.Txt { look: ui.look; small: true; x: ui.look.pad; width: parent.width - 2 * x; height: implicitHeight + ui.look.gap * 2; wrapMode: Text.WordWrap }

    Empty { visible: !ui.s?.working; text: ui.s ? Lang.t("No audio device found.") : Lang.t("Sound service not available.") }
    Level {
        visible: ui.volumeRow && (ui.s?.working ?? false); label: Lang.t("Sound"); value: ui.s?.volume ?? 0; muted: ui.s?.muted ?? false
        icon: muted || value === 0 ? "audio-volume-muted-symbolic" : value < 34 ? "audio-volume-low-symbolic" : value < 67 ? "audio-volume-medium-symbolic" : "audio-volume-high-symbolic"
        onMoved: v => ui.s.setVolume(v); onMute: ui.s.toggleMute()
    }
    Level {
        visible: ui.s?.hasMic ?? false; label: Lang.t("Microphone"); value: ui.s?.micVolume ?? 0; muted: ui.s?.micMuted ?? false
        icon: muted ? "microphone-sensitivity-muted-symbolic" : "audio-input-microphone-symbolic"
        onMoved: v => ui.s.setMicVolume(v); onMute: ui.s.toggleMicMute()
    }
    Parts.Section { look: ui.look; width: parent.width; title: Lang.t("Play sound through"); visible: outs.count > 0 }
    Devices { id: outs; items: ui.s?.outputs ?? [] }
    Parts.Section { look: ui.look; width: parent.width; title: Lang.t("Microphone"); visible: ins.count > 0 }
    Devices { id: ins; items: ui.s?.inputs ?? [] }
    Parts.Section { look: ui.look; width: parent.width; title: Lang.t("Programs"); visible: ui.s?.working ?? false }
    Empty { visible: (ui.s?.working ?? false) && programs.count === 0; text: Lang.t("No program is playing sound.") }
    Parts.Each {
        id: programs
        items: ui.s?.programs ?? []
        delegate: Column {
            id: program
            required property string key
            readonly property var it: programs.of(key)
            width: parent?.width ?? 0
            Parts.Row { look: ui.look; width: parent.width; flat: true; iconEnd: true; icon: ui.pictureOf(program.it); title: program.it?.title ?? ""; note: program.it?.note ?? ""
                Parts.Txt { look: ui.look; small: true; text: program.it?.muted ? Lang.t("Muted") : Lang.percent(program.it?.volume ?? 0); anchors.verticalCenter: parent.verticalCenter }
                Parts.Button { look: ui.look; quiet: true; icon: program.it?.muted ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"; label: program.it?.muted ? Lang.t("Unmute {name}", { name: program.it.title }) : Lang.t("Mute {name}", { name: program.it?.title }); onClicked: ui.s.toggleProgramMute(program.key); anchors.verticalCenter: parent.verticalCenter }
            }
            Parts.Slider { look: ui.look; visible: program.it?.adjustable ?? false; label: program.it?.title ?? ""; x: ui.iconRoom; width: parent.width - x - ui.look.pad; value: program.it?.volume ?? 0; muted: program.it?.muted ?? false; onMoved: v => ui.s.setProgramVolume(program.key, v) }
            Item { width: 1; height: ui.look.gap }
        }
    }
}
