.pragma library
.import "core/i18n.js" as Lang
// Names people know for the process names of the graphics card's list. The kernel cuts them at 15 letters.
const known = {
    "chrome": ["Google Chrome", "google-chrome"], "chromium": ["Chromium", "chromium"], "firefox": ["Firefox", "firefox"], "code": ["VS Code", "vscode"], "obs": ["OBS", "com.obsproject.Studio"],
    "plasmashell": [Lang.t("Desktop"), "plasma"], "kwin_wayland": [Lang.t("Window manager"), "kwin"], "Xwayland": [Lang.t("X11 programs"), "xorg"],
    "steamwebhelper": ["Steam", "steam"], "UnrealEditor": ["Unreal Editor", "unreal-engine"], "python3": ["Python", "python"]
}
// the lists of core use the names of desktop files: "Editor-app", and Steam's says "Install Steam"
function tidy(list) { return (list || []).map(e => Object.assign({}, e, { name: e.icon === "steam" ? "Steam" : e.name.replace(/-app$/, "") })) }
// list of {name, bytes} -> what ProcessList shows; processes of one program are added up
function readable(list, tasks) {
    const sum = {}
    for (const e of list || []) {
        const k = known[e.name]
        const plain = e.name.replace(/\.(exe|bin)$/i, "").replace(/([-_ ](worker|helper|app|bin|gpu|renderer))+$/i, "")
        const name = k ? k[0] : plain.charAt(0).toUpperCase() + plain.slice(1)
        const t = (tasks || []).find(t => String(t.name).toLowerCase() === name.toLowerCase())
        const s = sum[name] || (sum[name] = { name: name, icon: t && t.icon || (k ? k[1] : plain.toLowerCase()), bytes: 0 })
        s.bytes += e.bytes
    }
    return Object.values(sum).sort((a, b) => b.bytes - a.bytes).map(e => ({ name: e.name, icon: e.icon, value: Lang.size(e.bytes) }))
}
