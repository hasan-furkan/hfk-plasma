import QtCore
import QtQuick
import org.kde.plasma.plasma5support as P5
import org.kde.taskmanager as TM
// Windows grouped per program, pinned programs first.
Item {
    id: t
    property var appsById: ({})
    property bool appsReady: false
    property var pinned: []             // the widget's own setting: desktop file names, as the menu of a program writes them. Empty in a new widget
    property var tasks: []
    property string seen: ""
    // The list belongs to the person, not to one theme: every theme is a widget of its own with empty settings. Whatever a widget has is therefore also kept here,
    // and a widget without a list takes it from here. Only when both are empty: the person's own browser, file manager and terminal, as far as they are installed.
    readonly property Settings kept: Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/hfk-plasma/pinned.conf"
        property string programs: ""     // desktop file names with | between them
    }
    readonly property var chosen: pinned?.length ? Array.from(pinned) : kept.programs.split("|").filter(p => p)
    onPinnedChanged: if (pinned?.length) kept.programs = Array.from(pinned).join("|")
    property var usual: null            // question -> answer: the answers of the system, asked once and only when needed
    P5.DataSource {
        engine: "executable"
        connectedSources: t.appsReady && !t.chosen.length && !t.usual ? ["for k in x-scheme-handler/https text/html inode/directory; do echo \"$k $(xdg-mime query default $k)\"; done 2>/dev/null; IFS=:; for d in ${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do sed -n 's,^x-scheme-handler/https=,browsers ,p' $d/applications/mimeinfo.cache; done 2>/dev/null; unset IFS; for k in TerminalService TerminalApplication; do echo \"$k $(kreadconfig6 --file kdeglobals --group General --key $k)\"; done 2>/dev/null"] : []
        onNewData: (source, data) => {
            const u = {}
            for (const line of String(data["stdout"] || "").split("\n")) { const w = line.trim().split(/\s+/); if (w[0]) u[w[0]] = (u[w[0]] ?? "") + (w[1] ?? "").replace(/^.*\//, "") }
            t.usual = u
        }
    }
    function neutral() {
        const has = id => id && appsById[id] ? id : "", u = usual
        const named = n => n ? has(n) || has(n + ".desktop") || Object.keys(appsById).find(id => id.endsWith("." + n + ".desktop")) || "" : ""
        return [has(u["x-scheme-handler/https"]) || has(u["text/html"]) || (u.browsers ?? "").split(";").find(has) || "",      // the default may name a program that is not installed
             has(u["inode/directory"]) || has("org.kde.dolphin.desktop"),
            named(u.TerminalService) || named(u.TerminalApplication) || has("org.kde.konsole.desktop")].filter((id, i, all) => id && all.indexOf(id) === i)
    }
    // the whole list, also what is not installed now; null = not known yet
    readonly property var listed: chosen.length ? chosen.map(p => String(p).replace(/^applications:/, "")) : appsReady && usual ? neutral() : null
    readonly property var launchers: {
        if (!appsReady) return []
        return (listed ?? []).filter(n => n.includes("://") || appsById[n]).map(n => n.includes("://") ? n : "applications:" + n)
    }
    onLaunchersChanged: model.launcherList = launchers
    onAppsByIdChanged: later.restart()

    TM.TasksModel {
        id: model
        groupMode: TM.TasksModel.GroupApplications
        groupInline: false
        sortMode: TM.TasksModel.SortManual
        separateLaunchers: false
        launchInPlace: true
        hideActivatedLaunchers: true
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: false
        onDataChanged: later.start()
        onRowsInserted: later.start()
        onRowsRemoved: later.start()
        onRowsMoved: later.start()
        onLayoutChanged: later.start()
        onModelReset: later.start()
    }
    Timer { id: later; interval: 40; running: true; onTriggered: t.read() }

    function get(at, role) { return model.data(at, role) }
    function desktopId(at) {
        const url = String(get(at, TM.AbstractTasksModel.LauncherUrlWithoutIcon) || "")
        const id = url.replace(/^applications:/, "").replace(/^file:.*\//, "")
        return id || String(get(at, TM.AbstractTasksModel.AppId) || "")
    }
    function read() {
        const R = TM.AbstractTasksModel, out = [], used = {}
        for (let i = 0; i < model.count; ++i) {
            const at = model.makeModelIndex(i)
            if (get(at, R.SkipTaskbar)) continue
            let id = desktopId(at)
            const app = appsById[id]
            if (used[id]) id += "#" + (++used[id]); else used[id] = 1
            const launcher = !!get(at, R.IsLauncher), starting = !!get(at, R.IsStartup)
            out.push({ id: id, name: app ? app.name : String(get(at, R.AppName) || get(at, Qt.DisplayRole) || ""),
                       icon: app ? app.icon : get(at, Qt.DecorationRole),
                       running: !launcher && !starting, active: !!get(at, R.IsActive),
                       windows: launcher || starting ? 0 : get(at, R.IsGroupParent) ? get(at, R.ChildCount) : 1 })
        }
        // window titles change all the time; a new list only when something a dock shows has changed
        const key = JSON.stringify(out.map(e => [e.id, e.name, typeof e.icon === "string" ? e.icon : "", e.running, e.active, e.windows]))
        if (key !== seen) { seen = key; tasks = out }
    }
    function find(id) {
        const used = {}
        for (let i = 0; i < model.count; ++i) {
            const at = model.makeModelIndex(i)
            if (get(at, TM.AbstractTasksModel.SkipTaskbar)) continue
            let key = desktopId(at)
            if (used[key]) key += "#" + (++used[key]); else used[key] = 1
            if (key === id) return i
        }
        return -1
    }
    function activate(id) {
        const row = find(id), R = TM.AbstractTasksModel
        if (row < 0) return
        const at = model.makeModelIndex(row)
        if (get(at, R.IsLauncher) || !get(at, R.IsGroupParent)) {
            if (get(at, R.IsActive) && !get(at, R.IsLauncher)) model.requestToggleMinimized(at)
            else model.requestActivate(at)
            return
        }
        if (get(at, R.IsActive)) { model.requestToggleMinimized(at); return }   // all windows of the program
        let last = null, time = -1
        for (let c = 0; c < get(at, R.ChildCount); ++c) {
            const child = model.makeModelIndex(row, c), when = Number(get(child, R.LastActivated)) || 0
            if (when > time) { time = when; last = child }
        }
        if (get(at, R.IsMinimized)) model.requestToggleMinimized(at)
        if (last) model.requestActivate(last)
    }
    function close(id) { const row = find(id); if (row >= 0 && !get(model.makeModelIndex(row), TM.AbstractTasksModel.IsLauncher)) model.requestClose(model.makeModelIndex(row)) }
    function newWindow(id) { const row = find(id); if (row >= 0) model.requestNewInstance(model.makeModelIndex(row)) }
}
