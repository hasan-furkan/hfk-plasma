import QtQuick
import "../../i18n.js" as Lang
// Made-up values with the names of ../Sound.qml.
QtObject {
    property bool wanted: false
    property bool working: true
    property real volume: 65
    property bool muted: false
    property bool hasMic: true
    property real micVolume: 80
    property bool micMuted: false
    property var outputs: [{ id: "out:1", title: "Desk speakers", note: "USB · " + Lang.t("Speakers"), icon: "audio-speakers-symbolic", current: true, ports: [], profiles: [{ index: 1, label: Lang.t("Analog, {channels}", { channels: "Stereo" }), active: true }, { index: 3, label: Lang.t("Digital (S/PDIF)"), active: false }] },
        { id: "out:2", title: Lang.t("Screen (HDMI)"), note: "HDMI 1", icon: "video-display-symbolic", current: false, ports: [], profiles: [] }, { id: "out:3", title: Lang.t("Computer's audio output"), note: Lang.t("Line out"), icon: "audio-speakers-symbolic", current: false, ports: [], profiles: [] }]
    property var inputs: [{ id: "in:1", title: "Desk microphone", note: "USB · " + Lang.t("Microphone"), icon: "audio-input-microphone-symbolic", current: true, ports: [], profiles: [] }]
    property var programs: [{ id: "play:1", title: "Music", note: "Still Water", icon: "multimedia-volume-control", volume: 70, muted: false, adjustable: true, recording: false }, { id: "play:2", title: "Browser", note: "", icon: "internet-web-browser", volume: 100, muted: false, adjustable: true, recording: false }]
    function edit(list, id, f) { return list.map(e => e.id === id ? Object.assign({}, e, f(e)) : e) }
    function setVolume(v) { volume = Math.max(0, Math.min(100, v)); if (v > 0) muted = false }
    function toggleMute() { muted = !muted }
    function setMicVolume(v) { micVolume = Math.max(0, Math.min(100, v)); if (v > 0) micMuted = false }
    function toggleMicMute() { micMuted = !micMuted }
    function choose(id) { const pick = l => l.map(e => Object.assign({}, e, { current: e.id === id })); if (id.startsWith("in:")) inputs = pick(inputs); else outputs = pick(outputs) }
    function setPort(id, index) { outputs = edit(outputs, id, e => ({ ports: e.ports.map(p => Object.assign({}, p, { active: p.index === index })) })) }
    function setProfile(id, index) { outputs = edit(outputs, id, e => ({ profiles: e.profiles.map(p => Object.assign({}, p, { active: p.index === index })) })) }
    function setProgramVolume(id, v) { programs = edit(programs, id, e => ({ volume: v, muted: false })) }
    function toggleProgramMute(id) { programs = edit(programs, id, e => ({ muted: !e.muted })) }
}
