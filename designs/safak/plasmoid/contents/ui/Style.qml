pragma Singleton
import QtQuick
import "core/i18n.js" as Lang
// Colours, type and formatting of the Safak design.
QtObject {
    readonly property string sans: "Ubuntu Sans"
    readonly property color text: "#f1eeee"
    readonly property color soft: "#a9b1c1"
    readonly property color faint: "#7d8799"
    readonly property color night: "#0b101a"
    readonly property color ink: "#24161a"       // on full light
    readonly property color peach: "#f4c19c"
    readonly property color rose: "#cf9290"
    readonly property color alarm: "#ec8274"
    readonly property color line: Qt.rgba(0.80, 0.87, 1, 0.09)
    readonly property color hover: Qt.rgba(0.80, 0.87, 1, 0.07)
    readonly property int fast: 130
    readonly property int slow: 200
    // the dawn: 0 = night blue, 1 = full peach. The same place always has the same colour, so a warm piece is a full piece.
    readonly property var stops: [[0, 50, 80, 124], [0.20, 78, 100, 138], [0.40, 146, 116, 130], [0.58, 204, 140, 134], [0.78, 238, 174, 142], [1, 249, 200, 164]]
    function dawn(t, a) {
        t = Math.max(0, Math.min(1, t))
        let i = 1
        while (i < stops.length - 1 && t > stops[i][0]) ++i
        const p = stops[i - 1], q = stops[i], k = (t - p[0]) / (q[0] - p[0]), m = n => (p[n] + (q[n] - p[n]) * k) / 255
        return Qt.rgba(m(1), m(2), m(3), a === undefined ? 1 : a)
    }
    function known(v) { return v !== undefined && v !== null && !isNaN(v) }
    function pct(v) { return Lang.percent(v) }
    function deg(v) { return known(v) ? Math.round(v) + "°" : "–" }
    function amount(b) {   // [number, unit]
        if (!known(b)) return ["–", ""]
        const g = b / 1073741824
        return g >= 1000 ? [Lang.number(g / 1024, 2), "TB"] : [Lang.number(g, g >= 100 ? 0 : 1), "GB"]
    }
    function size(b) { return amount(b).join(" ").trim() }
    function speed(b) { return Lang.speed(b) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    // raw process names of the graphics card's list as programs, with their icons; helpers of one program are added together
    function gpuList(programs, apps) {
        const own = { kwin_wayland: [Lang.t("Window manager"), "kwin"], plasmashell: [Lang.t("Desktop"), "plasma"], Xwayland: [Lang.t("X11 programs"), "xorg"], steamwebhelper: ["Steam", "steam"] }, sum = {}
        for (const p of programs || []) {
            const word = p.name.replace(/[-_ ]?(worker|webhelper|helper|renderer|wrapped|bin|gpu|app)$/i, "") || p.name, w = word.toLowerCase()
            const app = own[p.name] ? null : (apps || []).find(a => String(a.name).toLowerCase() === w) ?? (apps || []).find(a => String(a.id).toLowerCase().replace(/\.desktop$/, "").split(/[.\-_]/).includes(w))
            const name = own[p.name]?.[0] ?? app?.name ?? word.charAt(0).toUpperCase() + word.slice(1)
            if (sum[name]) sum[name].bytes += p.bytes; else sum[name] = { name: name, icon: own[p.name]?.[1] ?? app?.icon ?? "", bytes: p.bytes }
        }
        return Object.values(sum).sort((a, b) => b.bytes - a.bytes).slice(0, 5).map(e => ({ name: e.name, icon: e.icon, value: Lang.size(e.bytes), amount: e.bytes }))
    }
}
