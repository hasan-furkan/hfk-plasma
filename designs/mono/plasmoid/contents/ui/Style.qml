pragma Singleton
import QtQuick
import "core/i18n.js" as Lang
QtObject {
    readonly property string face: "Space Grotesk"
    readonly property color ground: "#0f1011"     // pieces and panels
    readonly property color raised: "#1d1f21"     // tiles, tracks, buttons
    readonly property color lifted: "#2a2d30"     // hover on a raised part
    readonly property color empty: "#33373a"      // unfilled cells and old bars
    readonly property color text: "#f3f3f0"
    readonly property color soft: "#a3a6a8"
    readonly property color faint: "#7b7f82"
    readonly property color ink: "#0f1011"        // text on light or accent
    readonly property color accent: "#ff4f30"     // only ever means "now": the active program, today, the latest value
    readonly property color accentOnLight: "#b3280e"      // the same on a light piece, dark enough to read
    readonly property color edge: "#212426"
    readonly property int fast: 120
    readonly property int slow: 200
    readonly property string before: Lang.percentFirst() ? "%" : ""      // where the percent sign stands
    readonly property string after: before ? "" : "%"
    function known(v) { return typeof v === "number" && isFinite(v) }
    function num(v) { return known(v) ? String(Math.round(v)) : "–" }
    function deg(v) { return known(v) ? Math.round(v) + " °C" : "" }
    function dec(v) { return Lang.number(v, v < 99.95 ? 1 : 0) }
    // bytes as [figure, unit]
    function gb(b) { if (!known(b)) return ["–", "GB"]; const g = b / 1073741824; return g >= 1000 ? [dec(g / 1024), "TB"] : [dec(g), "GB"] }
    function rate(b) { if (!known(b)) return ["–", Lang.t("KB/s")]; const k = b / 1024; return k >= 1000 ? [dec(k / 1024), Lang.t("MB/s")] : [String(Math.round(k)), Lang.t("KB/s")] }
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
