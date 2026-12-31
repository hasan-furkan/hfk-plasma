import QtQuick
import org.kde.plasma.workspace.dbus as DBus
import org.kde.plasma.plasma5support as P5
// Programs that run in the background: an own StatusNotifierItem host, spoken over D-Bus.
// Not used: org.kde.plasma.private.systemtray. Its StatusNotifierModel needs the stock tray's containment; reading its role `effectiveStatus` without one ends plasmashell.
Item {
    id: t
    // [{id, title, note, icon (name, or "" when `picture` is set), picture (url), attention, passive, menuOnly, menu}] in the order the programs came
    // `menu` is a model of the program's own menu: call open() to fill it, close() when it is gone; {entries, busy, failed}, entries = [{title, icon, separator, enabled, kind ("", "checkmark", "radio"), checked, submenu (null or entries), trigger(), fill()}]
    property var items: []
    readonly property var shown: items.filter(i => !i.passive)      // passive = the program itself says it has nothing to show
    readonly property var hidden: items.filter(i => i.passive)
    readonly property bool attention: items.some(i => i.attention)

    // the item of a program in the dock, or null: "player", "player.desktop", "org.example.Player.desktop". Bindings follow when items come and go.
    function itemFor(desktopId) {
        const want = names(desktopId)
        if (!want.length) return null
        return items.find(i => all[i.id]?.apps.some(a => a === want[0])) ?? items.find(i => all[i.id]?.apps.some(a => want.includes(a))) ?? null
    }
    function activate(id, x, y) {       // left click; false = the program has only a menu: show it
        const e = all[id]
        if (!e || e.menuOnly) return false
        send(e, "Activate", [new DBus.int32(x ?? 0), new DBus.int32(y ?? 0)], "(ii)", () => raise(e), () => wantsMenu(id))
        return true
    }
    signal wantsMenu(string id)         // a left click the program could not take; show its menu instead
    function middle(id, x, y) { const e = all[id]; if (e) send(e, "SecondaryActivate", [new DBus.int32(x ?? 0), new DBus.int32(y ?? 0)], "(ii)") }
    function wheel(id, delta, sideways) { const e = all[id]; if (e && delta) send(e, "Scroll", [new DBus.int32(delta), sideways ? "horizontal" : "vertical"], "(is)") }

    // ---- inside
    readonly property string face: "org.kde.StatusNotifierItem"
    readonly property string menuFace: "com.canonical.dbusmenu"
    readonly property string watcher: "org.kde.StatusNotifierWatcher"
    property var all: ({})
    property var order: []
    function plain(v) { return v !== null && typeof v === "object" && !Array.isArray(v) && "value" in v ? v.value : v }
    function call(service, path, iface, member, args, sig, ok, bad) {
        DBus.SessionBus.asyncCall({ service: service, path: path, iface: iface, member: member, arguments: args, signature: sig }, r => { if (ok) ok(r.value, r.values) }, e => { if (bad) bad(e) })
    }
    function send(e, member, args, sig, ok, bad) { call(e.service, e.path, face, member, args, sig, ok, bad) }
    // Plasma adds a microphone of its own while anything records. A program that shows its recording itself does not need it, and its icon would move away under the hand.
    function publish() { const told = order.some(id => all[id].icon.startsWith("media-record")); items = order.map(id => all[id]).filter(e => e.ready && !(told && e.name === "plasmashell_microphone")).map(e => ({ id: e.id, title: e.title, note: e.note, icon: e.icon, picture: e.picture, attention: e.attention, passive: e.passive, menuOnly: e.menuOnly, menu: e.menu })) }

    // the host: programs look whether one is there before they show an icon
    DBus.DBusServiceWatcher { id: seen; watchedService: t.watcher; onRegisteredChanged: registered ? t.join() : t.clear() }
    Component.onCompleted: if (seen.registered) join()
    function join() {
        const name = "org.kde.StatusNotifierHost-hfk", bus = "org.freedesktop.DBus"
        call(bus, "/org/freedesktop/DBus", bus, "RequestName", [name, new DBus.uint32(4)], "(su)", () => call(watcher, "/StatusNotifierWatcher", watcher, "RegisterStatusNotifierHost", [name], "(s)"))
        call(watcher, "/StatusNotifierWatcher", bus + ".Properties", "Get", [watcher, "RegisteredStatusNotifierItems"], "(ss)", v => { for (const s of plain(v) ?? []) add(String(plain(s))) })
    }
    function clear() { for (const id of order) { all[id].ears.destroy(); all[id].menu.destroy() } all = {}; order = []; items = [] }
    DBus.SignalWatcher {
        service: t.watcher; path: "/StatusNotifierWatcher"; iface: t.watcher
        function dbusStatusNotifierItemRegistered(s) { t.add(String(s)) }
        function dbusStatusNotifierItemUnregistered(s) { t.remove(String(s)) }
        function dbusStatusNotifierHostRegistered() {}
        function dbusStatusNotifierHostUnregistered() {}
    }
    function add(id) {
        const cut = id.indexOf("/")
        if (cut < 1 || all[id]) return
        const e = { id: id, service: id.slice(0, cut), path: id.slice(cut), ready: false, name: "", title: "", note: "", icon: "", picture: "", attention: false, passive: false, menuOnly: false, menuPath: "", apps: [], menu: null }
        e.ears = ears.createObject(t, { item: id, service: e.service, path: e.path })
        e.menu = menus.createObject(t); e.menu.item = e
        all[id] = e; order.push(id)
        refresh(id); whose(e)
    }
    function remove(id) {
        if (!all[id]) return
        all[id].ears.destroy(); all[id].menu.destroy(100); delete all[id]; order = order.filter(i => i !== id); publish()
    }
    Component { id: ears
        Item {
            id: ear
            property string item
            property alias service: sw.service
            property alias path: sw.path
            function again() { if (!wait.running) wait.start() }
            Timer { id: wait; interval: 80; onTriggered: t.refresh(ear.item) }    // several changes in a row are read once
            DBus.SignalWatcher { id: sw; iface: t.face
                function dbusNewIcon() { ear.again() }
                function dbusNewAttentionIcon() { ear.again() }
                function dbusNewOverlayIcon() {}
                function dbusNewStatus(s) { ear.again() }
                function dbusNewTitle() { ear.again() }
                function dbusNewToolTip() { ear.again() }
                function dbusNewMenu() { ear.again() }
                function dbusNewIconThemePath(p) { ear.again() } }
        }
    }
    function refresh(id) {
        const e = all[id]
        if (!e) return
        call(e.service, e.path, "org.freedesktop.DBus.Properties", "GetAll", [face], "(s)", p => {
            if (!all[id]) return
            const text = k => String(plain(p[k]) ?? ""), tip = p.ToolTip ?? []
            e.attention = text("Status") === "NeedsAttention"; e.passive = text("Status") === "Passive"
            e.title = text("Title") || String(plain(tip[2]) ?? "") || text("Id")
            e.note = String(plain(tip[3]) ?? "").replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]*>/g, "")
            if (e.note === e.title) e.note = ""
            for (const n of names(text("Id"))) if (!e.apps.includes(n)) e.apps.push(n)
            e.name = text("Id"); e.menuOnly = plain(p.ItemIsMenu) === true; e.menuPath = text("Menu")
            const pre = e.attention && (text("AttentionIconName") || p.AttentionIconPixmap?.length) ? "AttentionIcon" : "Icon", name = text(pre + "Name")
            // a name can be a file, or a name inside the program's own folder; Kirigami.Icon knows only the installed themes
            e.picture = ""; e.icon = ""
            const own = text("IconThemePath")
            if (name.startsWith("/")) e.picture = "file://" + name
            else if (p[pre + "Pixmap"]?.length && (own || !name)) e.picture = pixmap(p[pre + "Pixmap"])
            else if (name && own) { e.icon = name; e.picture = "file://" + own + "/" + name + ".png" }   // the component falls back to the name when the file is missing
            else e.icon = name || "application-x-executable"
            e.ready = true; publish()
        }, () => { if (all[id] && !e.ready) remove(id) })
    }
    // the smallest picture that is still sharp at 48 px, ARGB in network order, as a 32-bit BMP with alpha
    function pixmap(list) {
        const px = list.map(p => ({ w: plain(p[0]), h: plain(p[1]), d: p[2] })).filter(p => p.w > 0 && p.h > 0 && p.d.length === p.w * p.h * 4).sort((a, b) => a.w - b.w)
        const p = px.find(p => p.w >= 48) ?? px[px.length - 1]
        if (!p) return ""
        const step = Math.max(1, Math.floor(p.w / 64)), w = Math.floor(p.w / step), h = Math.floor(p.h / step), head = 122, out = new Uint8Array(head + w * h * 4), v = new DataView(out.buffer)
        v.setUint16(0, 0x424d); v.setUint32(2, out.length, true); v.setUint32(10, head, true)
        v.setUint32(14, 108, true); v.setInt32(18, w, true); v.setInt32(22, -h, true); v.setUint16(26, 1, true); v.setUint16(28, 32, true); v.setUint32(30, 3, true); v.setUint32(34, w * h * 4, true)
        v.setUint32(54, 0xff0000, true); v.setUint32(58, 0xff00, true); v.setUint32(62, 0xff, true); v.setUint32(66, 0xff000000, true); v.setUint32(70, 0x73524742, true)
        let o = head
        for (let y = 0; y < h; ++y) for (let x = 0; x < w; ++x) { const i = (y * step * p.w + x * step) * 4; for (let c = 3; c >= 0; --c) out[o++] = plain(p.d[i + c]) }
        const A = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", s = []
        for (let i = 0; i < out.length; i += 3) { const a = out[i], b = out[i + 1] ?? 0, c = out[i + 2] ?? 0; s.push(A[a >> 2] + A[(a & 3) << 4 | b >> 4] + (i + 1 < out.length ? A[(b & 15) << 2 | c >> 6] : "=") + (i + 2 < out.length ? A[c & 63] : "=")) }
        return "data:image/bmp;base64," + s.join("")
    }

    // menus: com.canonical.dbusmenu
    Component { id: menus
        Item {
            id: m
            property var item
            property var entries: []
            property bool busy: false
            property bool failed: false     // no menu, or the program does not answer
            property bool shown: false
            property string path: "/"
            property int turn: 0
            function ask(member, args, sig, ok, bad) { t.call(item.service, item.menuPath, t.menuFace, member, args, sig, ok, bad) }
            function event(id, what) { ask("Event", [new DBus.int32(id), what, new DBus.variant(""), new DBus.uint32(0)], "(isvu)") }
            function about(id) { ask("AboutToShow", [new DBus.int32(id)], "(i)", read, read) }     // some programs fill a menu only now
            function open() {
                failed = false; shown = true; path = item.menuPath || "/"
                if (!item.menuPath || item.menuPath === "/NO_DBUSMENU") { failed = true; t.send(item, "ContextMenu", [new DBus.int32(0), new DBus.int32(0)], "(ii)"); return }   // the program draws its own
                busy = entries.length === 0; about(0)
            }
            function close() { if (shown && item.menuPath) event(0, "closed"); shown = false; busy = false }
            function read() {
                const my = ++turn
                ask("GetLayout", [new DBus.int32(0), new DBus.int32(-1), []], "(iias)", (v, all) => {
                    if (my !== turn) return
                    entries = list((all ?? [])[1]?.[2]); busy = false; failed = entries.length === 0
                }, () => { if (my === turn) { busy = false; failed = true } })
            }
            function list(nodes) {
                const out = []
                for (const n of nodes ?? []) {
                    const p = n[1] ?? {}, id = t.plain(n[0]), get = (k, d) => { const v = t.plain(p[k]); return v === undefined ? d : v }
                    if (get("visible", true) === false) continue
                    const line = get("type", "") === "separator"
                    if (line && (!out.length || out[out.length - 1].separator)) continue
                    out.push({ id: id, title: String(get("label", "")).replace(/_(.)/g, "$1"), icon: String(get("icon-name", "")), separator: line, enabled: get("enabled", true) !== false,
                               kind: String(get("toggle-type", "")), checked: get("toggle-state", 0) === 1, submenu: get("children-display", "") === "submenu" ? list(n[2]) : null,
                               trigger: () => { m.event(id, "clicked"); t.raise(m.item) }, fill: () => m.about(id) })
                }
                while (out.length && out[out.length - 1].separator) out.pop()
                return out
            }
            DBus.SignalWatcher {
                enabled: m.shown && m.path !== "/"; service: enabled ? m.item.service : ""; path: m.path; iface: t.menuFace
                function dbusLayoutUpdated(rev, parent) { m.read() }
                function dbusItemsPropertiesUpdated(a, b) { m.read() }
                function dbusItemActivationRequested(a, b) {}
            }
        }
    }

    // which program is it? Electron calls every icon "chrome_status_icon_1", so the process behind the bus name is asked too: its systemd unit carries the desktop id
    function names(s) {
        const n = String(s ?? "").replace(/^.*[\/:]/, "").replace(/\.desktop$/, "").toLowerCase(), out = [n]
        if (n.includes(".")) out.push(n.slice(n.lastIndexOf(".") + 1))
        if (n.includes("_")) out.push(n.slice(n.lastIndexOf("_") + 1))
        return out.filter(x => x.length > 1 && !/^(python[\d.]*|perl|bash|sh|dash|env|electron\d*|bwrap|node|java|desktop|client|app|daemon|\d+|.*status_icon.*)$/.test(x))
    }
    function whose(e) {
        call("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "GetConnectionUnixProcessID", [e.service], "(s)", v => {
            e.pid = Number(plain(v))
            if (e.pid > 1) shell.connectSource("p=/proc/" + e.pid + "; sed -n 's/.*\\/app-\\([^/]*\\)\\.\\(scope\\|service\\)$/\\1/p' $p/cgroup; readlink $p/exe; tr '\\0' '\\n' <$p/cmdline | head -2 # " + e.id)
        })
    }
    P5.DataSource { id: shell; engine: "executable"; onNewData: (source, d) => {
        disconnectSource(source)
        const e = t.all[source.slice(source.indexOf(" # ") + 3)]
        if (!e) return
        for (const line of String(d.stdout).split("\n")) {
            if (!line || line.startsWith("-")) continue
            // app-player@1234.service, app-org.kde.kate-1234.scope, app-flatpak-org.example.Player-1234, app-gnome-…; \x2d is a dash
            const unit = line.replace(/\\x2d/g, "-").replace(/@.*$/, "").replace(/-\d+$/, "").replace(/^(flatpak|gnome|kde)-/, "")
            for (const n of t.names(unit)) if (!e.apps.includes(n)) e.apps.push(n)
        }
        t.publish()
    } }

    // after a click: the program may not raise its window by itself, so the shell does
    function raise(e) { if (e.pid > 1) { front.active = false; front.pid = e.pid; front.active = true } }
    Loader { id: front; property int pid: 0; active: false; source: "Windows.qml"; onLoaded: item.pid = pid
        Connections { target: front.item; function onDone() { Qt.callLater(() => front.active = false) } } }
}
