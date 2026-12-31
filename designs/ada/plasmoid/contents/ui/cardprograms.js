.pragma library
.import "core/i18n.js" as Lang
// Process names on the graphics card -> programs a person knows: [{name, bytes}] with "playerwebhelper", "Editor-worker" becomes [{name, icon, bytes}] with "Player", "Editor"; processes of one program are added up.
const own = { kwin_wayland: Lang.t("Window manager"), plasmashell: Lang.t("Desktop"), Xwayland: Lang.t("X11 programs"), Xorg: Lang.t("Display server"), krunner: Lang.c("program", "Search"), ksplashqml: Lang.t("Splash screen") }
function readable(list, apps) {
    const plain = s => String(s).toLowerCase().replace(/[^a-z0-9]/g, "")
    const sum = {}
    for (const p of list || []) {
        const raw = String(p.name).replace(/^\.|[-_.](wrapped|bin|real)$/i, ""), base = raw.replace(/[-_ ]?(web|gpu|crashpad)?[-_ ]?(worker|helper|renderer|process|handler|server)$/i, "") || raw, key = plain(base)
        let app = null
        if (!own[raw]) app = (apps || []).find(a => { const id = String(a.id).replace(/\.desktop$/, ""); return plain(id) === key || plain(a.name) === key || plain(id.split(".").pop()) === key })
            || (key.length > 3 ? (apps || []).find(a => String(a.name).split(/\s+/).concat(String(a.id).replace(/\.desktop$/, "").split(/[-_.]/)).some(w => plain(w) === key)) : null)
        const name = own[raw] || (app ? (key === "steam" ? "Steam" : String(app.name)) : base.charAt(0).toUpperCase() + base.slice(1))
        if (sum[name]) sum[name].bytes += p.bytes
        else sum[name] = { name: name, icon: own[raw] ? "preferences-desktop-display" : app ? app.icon : base.toLowerCase(), bytes: p.bytes }
    }
    return Object.values(sum).sort((a, b) => b.bytes - a.bytes)
}
