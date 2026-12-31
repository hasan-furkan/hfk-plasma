.pragma library
.import "../i18n.js" as Lang
// Readable names for sound devices, ports and profiles, from what PipeWire says. Pure functions: designs/coretest2/names-check.js runs them on saved data.
function isHdmi(text) { return /hdmi|displayport|\bdp\b/i.test(text) }
function port(name, description) {
    const n = String(name || ""), hdmi = n.match(/^hdmi-output-(\d+)/)
    if (hdmi) return "HDMI " + (Number(hdmi[1]) + 1)
    for (const [key, text] of [["headphone", Lang.t("Headphones")], ["headset-mic", Lang.t("Headset microphone")], ["headset", Lang.t("Headphones")], ["handsfree", Lang.t("Headset (calls)")], ["speaker", Lang.t("Speakers")], ["lineout", Lang.t("Line out")], ["linein", Lang.t("Line in")], ["iec958", Lang.t("Digital output")],
        ["front-mic", Lang.t("Front microphone")], ["rear-mic", Lang.t("Rear microphone")], ["internal-mic", Lang.t("Built-in microphone")], ["dock-mic", Lang.t("Docking station microphone")], ["mic", Lang.t("Microphone")]])
        if (n.includes(key)) return text
    if (n === "analog-output") return Lang.t("Analog output")
    if (n === "analog-input") return Lang.t("Analog input")
    return String(description || n)
}
// {title, note, icon} of a sink or source; p = its properties
function device(name, description, p, activePort, input) {
    const all = [name, p["device.profile.name"], activePort && activePort.name].join(" "), bus = p["device.bus"] || "", blue = p["device.api"] === "bluez5" || bus === "bluetooth"
    const model = p["device.product.name"] || p["device.nick"] || p["node.nick"] || "", where = activePort ? port(activePort.name, activePort.description) : ""
    if (blue) return { title: p["device.description"] || description, note: "Bluetooth", icon: input ? "audio-input-microphone-symbolic" : "audio-headphones-symbolic" }
    if (!input && isHdmi(all)) return { title: Lang.t("Screen (HDMI)"), note: [where, shorten(p["device.description"] || description)].filter(Boolean).join(" · "), icon: "video-display-symbolic" }
    const icon = input ? "audio-input-microphone-symbolic" : /headphone|headset/i.test(all + model) ? "audio-headphones-symbolic" : "audio-speakers-symbolic"
    if (bus === "usb") return { title: model || p["device.description"] || description, note: ["USB", where].filter(Boolean).join(" · "), icon: icon }
    if (bus === "pci") return { title: input ? Lang.t("Computer's microphone input") : Lang.t("Computer's audio output"), note: [where, shorten(p["device.description"] || description)].filter(Boolean).join(" · "), icon: icon }
    return { title: description || name || Lang.t("Unnamed device"), note: "", icon: icon }
}
function shorten(s) { return String(s).replace(/\s*(High Definition|HD) Audio Controller.*/i, "").trim() }
function profileLabel(name) {
    const out = String(name).split("+").find(x => x.startsWith("output:")), n = (out || name).replace("output:", "")
    if (/^a2dp/.test(n)) { const codec = n.match(/^a2dp-sink-(.+)/); return codec ? Lang.t("Music (high quality, {codec})", { codec: codec[1].replace(/_/g, " ").toUpperCase() }) : Lang.t("Music (high quality)") }
    if (/^headset-head-unit/.test(n)) { const codec = n.match(/^headset-head-unit-(.+)/); return codec ? Lang.t("Calls (with microphone, {codec})", { codec: codec[1].toUpperCase() }) : Lang.t("Calls (with microphone)") }
    const which = n.match(/extra(\d+)/), shape = /surround71/.test(n) ? "7.1" : /surround5[01]|hdmi-surround/.test(n) ? "5.1" : /surround/.test(n) ? Lang.t("Multichannel") : /mono/.test(n) ? "Mono" : "Stereo"
    if (isHdmi(n)) return "HDMI " + (which ? Number(which[1]) + 1 : 1) + ", " + shape
    if (/iec958/.test(n)) return Lang.t("Digital (S/PDIF)")
    if (/analog|mono-fallback|stereo-fallback/.test(n)) return Lang.t("Analog, {channels}", { channels: shape })
    return ""
}
// The profiles worth offering: they play something, are plugged in, and each output kind once (the one with the highest priority, which is the one that keeps the microphone).
// profiles: [{index, name, description, priority, available}]
function profiles(list, active) {
    const best = {}
    for (const p of list) {
        if (p.name === "off" || p.name === "pro-audio" || (!p.available && p.index !== active) || (/^input:/.test(p.name) && !p.name.includes("+output:"))) continue
        const label = profileLabel(p.name) || p.description, old = best[label]
        if (!old || p.index === active || (old.index !== active && p.priority > old.priority)) best[label] = { index: p.index, label: label, active: p.index === active, priority: p.priority }
    }
    const all = Object.values(best).sort((a, b) => b.priority - a.priority)
    // "HDMI 1, Stereo", "HDMI 1, 5.1": what all share says nothing, the row above names it
    const shared = all.length > 1 ? all[0].label.split(", ")[0] + ", " : ""
    if (shared && all.every(p => p.label.startsWith(shared))) for (const p of all) p.label = p.label.slice(shared.length)
    return all
}
