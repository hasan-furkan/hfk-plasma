import QtQuick
import org.kde.kitemmodels as Models
import org.kde.plasma.private.volume as Pulse
import "names.js" as Names
import "../i18n.js" as Lang
// Sound through KDE's volume module. The default output and microphone are always known; the lists are filled only while `wanted`.
Item {
    id: s
    property bool wanted: false          // a panel that shows the lists is open
    readonly property var sink: Pulse.PreferredDevice.sink
    readonly property var source: Pulse.PreferredDevice.source
    readonly property bool working: !!sink && sink.name !== "auto_null"    // false: no output at all
    readonly property real full: Pulse.PulseAudio.NormalVolume || 65536
    readonly property real volume: percent(sink)
    readonly property bool muted: sink ? sink.muted : false
    readonly property bool hasMic: !!source
    readonly property real micVolume: percent(source)
    readonly property bool micMuted: source ? source.muted : false
    property var outputs: []             // {id, title, note, icon, current, ports: [{index, label, active}], profiles: [{index, label, active}]}
    property var inputs: []              // the same
    property var programs: []            // {id, title, note, icon, volume, muted, adjustable, recording}
    function setVolume(v) { set(sink, v) }
    function toggleMute() { if (sink) sink.muted = !sink.muted }
    function setMicVolume(v) { set(source, v) }
    function toggleMicMute() { if (source) source.muted = !source.muted }
    // Makes a device the default and brings every program there that is still somewhere else.
    function choose(id) {
        const o = objects[id]
        if (!o) return
        o.default = true
        moves = Object.assign({}, moves, { [id.startsWith("in:") ? "input" : "output"]: o.index })
        mover.restart()
    }
    function setPort(id, index) { if (objects[id]) objects[id].activePortIndex = index }
    function setProfile(id, index) { const c = objects[id] && cardOf(objects[id].cardIndex); if (c) c.activeProfileIndex = index }
    function setProgramVolume(id, v) { set(objects[id], v) }
    function toggleProgramMute(id) { if (objects[id]) objects[id].muted = !objects[id].muted }

    property var objects: ({})
    property var moves: ({})             // {output, input}: devices the programs still have to be brought to; the lists stay until it is done
    function percent(o) { return o ? Math.min(100, Math.round(o.volume / full * 100)) : 0 }
    function set(o, v) {
        if (!o) return
        o.volume = Math.round(Math.max(0, Math.min(100, v)) / 100 * full)
        if (v > 0 && o.muted) o.muted = false
    }
    onWantedChanged: if (!wanted) { outputs = []; inputs = []; programs = []; objects = ({}) } else if (lists.item) later.start()
    // the new default first has to arrive at the server; a program moved to the default follows it from then on
    Timer {
        id: mover
        interval: 250
        onTriggered: {
            for (const way in s.moves) for (const o of s.all(way === "input" ? lists.item?.recorders : lists.item?.players)) if (!o.virtualStream && o.deviceIndex !== s.moves[way]) o.deviceIndex = s.moves[way]
            s.moves = ({})
        }
    }
    function all(model) {
        const out = []
        if (!model) return out
        const role = model.Models.KRoleNames.role("PulseObject")
        for (let i = 0; i < model.rowCount(); ++i) { const o = model.data(model.index(i, 0), role); if (o) out.push(o) }
        return out
    }
    function cardOf(index) { return all(lists.item?.cards).find(c => c.index === index) ?? null }
    function read() {
        if (!lists.item || !wanted) return
        const map = {}
        const device = (o, input) => {
            const id = (input ? "in:" : "out:") + o.index, ports = Array.from(o.ports || []), usable = (p, i) => p.availability !== Pulse.Port.Unavailable || i === o.activePortIndex
            map[id] = o
            const about = Names.device(o.name, o.description, o.properties || {}, ports[o.activePortIndex], input), card = input ? null : cardOf(o.cardIndex)
            const profiles = card ? Names.profiles(Array.from(card.profiles).map((p, i) => ({ index: i, name: p.name, description: p.description, priority: p.priority, available: p.availability !== Pulse.Profile.Unavailable })), card.activeProfileIndex) : []
            return Object.assign(about, { id: id, current: !!o.default, ports: ports.map((p, i) => ({ index: i, label: Names.port(p.name, p.description), active: i === o.activePortIndex, usable: usable(p, i) })).filter(p => p.usable), profiles: profiles.length > 1 ? profiles : [],
                gone: ports.length > 0 && ports.every(p => p.availability === Pulse.Port.Unavailable) })
        }
        const real = o => o.name !== "auto_null" && !o.virtualDevice
        const distinct = list => { for (const d of list) if (list.some(e => e !== d && e.title === d.title && e.note === d.note)) d.note = [d.note, map[d.id].description].filter(Boolean).join(" · "); return list }
        const out = distinct(all(lists.item.sinks).filter(real).map(o => device(o, false)).filter(d => !d.gone || d.current)), inp = distinct(all(lists.item.sources).filter(real).map(o => device(o, true)).filter(d => !d.gone || d.current))
        const program = (o, recording) => {
            const id = (recording ? "rec:" : "play:") + o.index, p = o.properties || {}, media = String(p["media.name"] || ""), name = p["application.name"] || o.client?.name || o.name
            map[id] = o
            return { id: id, title: name || Lang.t("Unnamed program"), note: recording ? Lang.t("Using the microphone") : o.corked ? Lang.t("Paused") : /playback|audio|stream|alsa|pulse|pipewire/i.test(media) || media === name ? "" : media, icon: o.iconName || p["application.icon_name"] || (recording ? "audio-input-microphone" : "audio-volume-high"),
                volume: percent(o), muted: o.muted, adjustable: o.hasVolume !== false && o.volumeWritable !== false, recording: recording }
        }
        const heard = o => !o.virtualStream && o.client?.name !== "libcanberra"
        const prog = all(lists.item.players).filter(heard).map(o => program(o, false)).concat(all(lists.item.recorders).filter(heard).map(o => program(o, true)))
        objects = map
        if (JSON.stringify(outputs) !== JSON.stringify(out)) outputs = out
        if (JSON.stringify(inputs) !== JSON.stringify(inp)) inputs = inp
        if (JSON.stringify(programs) !== JSON.stringify(prog)) programs = prog
    }
    Timer { id: later; interval: 30; onTriggered: s.read() }
    Connections { target: Pulse.PreferredDevice; function onSinkChanged() { later.start() } function onSourceChanged() { later.start() } }
    component Watch: Connections {
        function onDataChanged() { later.start() }
        function onRowsInserted() { later.start() }
        function onRowsRemoved() { later.start() }
        function onModelReset() { later.start() }
    }
    Loader {
        id: lists
        active: s.wanted || Object.keys(s.moves).length > 0
        onLoaded: later.start()
        sourceComponent: Item {
            readonly property alias sinks: sinkModel
            readonly property alias sources: sourceModel
            readonly property alias players: playerModel
            readonly property alias recorders: recorderModel
            readonly property alias cards: cardModel
            Pulse.SinkModel { id: sinkModel }
            Pulse.SourceModel { id: sourceModel }
            Pulse.SinkInputModel { id: playerModel }
            Pulse.SourceOutputModel { id: recorderModel }
            Pulse.CardModel { id: cardModel }
            Watch { target: sinkModel }
            Watch { target: sourceModel }
            Watch { target: playerModel }
            Watch { target: recorderModel }
            Watch { target: cardModel }
        }
    }
}
