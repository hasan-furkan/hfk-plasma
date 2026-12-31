import QtQuick
import org.kde.kitemmodels as Models
import org.kde.plasma.plasma5support as P5
import org.kde.taskmanager as TM
import "owner.js" as Owner
// What a program's menu needs to know and can do. Exists only while the menu is open.
Item {
    id: p
    required property var data_                 // the Data
    property var config: null                   // Plasmoid.configuration, for pinning
    required property var task                  // an entry of data.tasks
    readonly property bool demo: data_.demo
    readonly property string key: String(task?.id ?? "")            // as in data.tasks, with "#2" when two groups share a desktop file
    readonly property string app: key.replace(/#\d+$/, "")          // desktop file name
    property var windows: []                    // [{key, title, active, minimized}], the last used one first
    property bool several: false                // the program opens another window when it is started again
    property var actions: []                    // of its desktop file: [{title, icon, trigger()}]
    readonly property var tray: { data_.tray?.items; return data_.tray?.itemFor(app) ?? null }
    property var pids: []                       // runs without a window: its main processes, [{pid, start, group}] of owner.js; empty = none, or not proven
    property bool asked: false                  // pids are known

    function show(w) { if (at(w)) model.requestActivate(at(w)) }
    function close(w) { if (at(w)) model.requestClose(at(w)) }
    function closeAll() { for (const w of windows) close(w) }
    // SIGTERM, the normal request to end; nothing is ever forced. A number may belong to another process by now: only one that began at the same moment and stands in the same unit gets it.
    // `then` is called when it is done: the menu has to live until then
    property var after: null
    function quit(then) {
        after = then
        if (pids.length) shell.connectSource("end() { read -r s </proc/$1/stat && read -r g </proc/$1/cgroup || return; p=$1 t=$2 u=$3; s=${s##*) }; set -- $s; shift 19; [ \"$1\" = \"$t\" ] && [ \"${g#*::}\" = \"$u\" ] && kill -TERM $p; }; "
            + pids.map(p => "end " + p.pid + " " + p.start + " " + quote(p.group)).join("; ") + " # quit")
        else then()
    }

    // ---- pinning: the list `pinned` of the plasmoid's configuration; Tasks.qml says what an empty one means
    // the whole list, not only what is installed now: a program that is away for a while keeps its place
    readonly property var listed: data_.taskList.item?.listed ?? null
    readonly property var pins: (listed ?? []).filter(l => l !== "none")
    readonly property bool canPin: !demo && !!listed && !!config && "pinned" in config && /\.desktop$|:\/\//.test(app)
    readonly property bool isPinned: pins.includes(app) || pins.some(l => l.startsWith("preferred://")) && launcherUrl.startsWith("preferred://")
    property string launcherUrl: ""
    function setPinned(on) {
        const rest = pins.filter(l => l !== app && l !== launcherUrl)
        if (on) rest.push(app)
        config.pinned = rest.length ? rest : ["none"]       // an unknown name: an empty list would bring the defaults back
    }

    // ---- inside
    // Kicker's list of all programs, already loaded by Apps.qml, knows the actions of the desktop files
    function ownActions() {
        const root = Array.from(data_.programs.item?.resources ?? []).find(o => typeof o.modelForRow === "function"), list = root?.count > 0 ? root.modelForRow(0) : null
        if (!list) return []
        const role = r => list.Models.KRoleNames.role(r), id = role("favoriteId"), acts = role("actionList")
        for (let i = 0; i < list.count; ++i) {
            const m = list.index(i, 0)
            if (String(list.data(m, id) || "").replace(/^applications:/, "") !== app) continue
            return Array.from(list.data(m, acts) ?? []).filter(a => a.actionId === "_kicker_jumpListAction").map(a => ({ title: a.text, icon: a.icon ?? "", trigger: () => list.trigger(i, a.actionId, a.actionArgument) }))
        }
        return []
    }
    function at(w) { for (let i = 0; i < model.count; ++i) { const m = model.index(i, 0); if (idOf(m) === w.key) return m } return null }
    function idOf(m) { return String(model.data(m, TM.AbstractTasksModel.WinIdList)) }
    function read() {
        const R = TM.AbstractTasksModel, out = []
        for (let i = 0; i < model.count; ++i) {
            const m = model.index(i, 0), get = r => model.data(m, r)
            if (!get(R.IsWindow) || get(R.SkipTaskbar)) continue
            const url = String(get(R.LauncherUrlWithoutIcon) || "")
            if ((url.replace(/^applications:/, "").replace(/^file:.*\//, "") || String(get(R.AppId) || "")) !== app) continue
            launcherUrl = url; several = !!get(R.CanLaunchNewInstance)
            out.push({ key: idOf(m), title: String(get(Qt.DisplayRole) || ""), active: !!get(R.IsActive), minimized: !!get(R.IsMinimized), used: Number(get(R.LastActivated)) || 0 })
        }
        out.sort((a, b) => b.used - a.used)
        if (JSON.stringify(out) !== JSON.stringify(windows)) windows = out
        if (!out.length && !asked) look()
    }
    TM.TasksModel {
        id: model
        groupMode: TM.TasksModel.GroupDisabled; sortMode: TM.TasksModel.SortDisabled
        filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false; filterHidden: false
        onDataChanged: soon.start()
        onRowsInserted: soon.start()
        onRowsRemoved: soon.start()
        onModelReset: soon.start()
    }
    Timer { id: soon; interval: 30; onTriggered: if (!p.demo) p.read() }
    Component.onCompleted: { actions = demo ? [{ title: "New private window", icon: "", trigger: () => {} }] : ownActions(); begin() }
    function begin() { if (demo) { several = true; windows = task.running ? Array.from({ length: task.windows }, (_, i) => ({ key: String(i), title: ["Projects — " + task.name, "Notes — " + task.name, task.name][i % 3], active: task.active && !i, minimized: false })) : [] } else read() }

    // Facts for owner.js, which decides: the command of the desktop file, other desktop files that name it, and the processes that run it or stand in a unit with the name of the program.
    // Commands that run other programs prove nothing.
    readonly property string question: "app=" + quote(app.replace(/\.desktop$/, "")) + "\n" + [
        "runs() { case ${1##*/} in env|sh|bash|dash|python*|perl|flatpak|snap|gtk-launch|xdg-open|kioclient*|java|node|electron*|wine*|busybox) return 1;; esac; }",
        "f=; r=; l=; IFS=:; set -f; set -- ${XDG_DATA_HOME:-$HOME/.local/share} ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; unset IFS; set +f; for d; do [ -f \"$d/applications/$app.desktop\" ] && { f=$d/applications/$app.desktop; break; }; done",
        "[ -n \"$f\" ] && l=$(sed -n '/^\\[Desktop Entry\\]/,/^\\[Desktop Action/s/^Exec=//p' \"$f\" | head -1); c=$(printf %s \"$l\" | sed 's/^\"\\([^\"]*\\)\".*/\\1/; s/ .*//'); printf 'exec\\t%s\\n' \"$l\"",
        "[ -n \"$c\" ] && runs \"$c\" && r=$(readlink -f \"$(command -v -- \"$c\")\") && runs \"$r\" || r=",
        // every other command line, and which of the words in them lead to the same file: by a link, or by a script that names it
        "same() { case $1 in /*) w=$1;; */*|'') return 1;; *) w=; for q in \"${P[@]}\"; do [ -f \"$q/$1\" ] && [ -x \"$q/$1\" ] && { w=$q/$1; break; }; done;; esac; [ -f \"$w\" ] || return 1; [ \"$w\" -ef \"$r\" ] && return; t=; read -rN2 t <\"$w\"; [ \"$t\" = '#!' ] && grep -qwF -- \"${r##*/}\" \"$w\"; }",
        "[ -n \"$r\" ] && { IFS=: read -ra P <<<\"$PATH\"; x=$(for d; do grep -RsH --include='*.desktop' '^Exec=' \"$d/applications\"; done); printf '%s\\n' \"$x\" | sed 's/^/also\\t/'; x=$(printf '%s\\n' \"$x\" | sed 's/^.*\\.desktop:Exec=//')",
        "{ printf '%s\\n' \"$x\" | grep -o '\"[^\"]*\"' | tr -d '\"'; printf '%s\\n' \"$x\" | tr -s \" \\t=;\\\"'\" '\\n'; } | sort -u | while IFS= read -r n; do same \"$n\" && printf 'name\\t%s\\n' \"$n\"; done; } 2>/dev/null",
        "u=$(printf %s \"$app\" | sed 's/-/\\\\x2d/g'); us=",
        "for p in /proc/[0-9]*; do [ -O $p ] || continue; n=; read -r n <$p/comm || continue; g=; read -r g <$p/cgroup; g=${g#*::}; m=0; [ -n \"$r\" ] && [ $p/exe -ef \"$r\" ] && m=1",
        "case $g in *\"$app\"*|*\"$u\"*|*/snap.\"${app%%_*}\".*) ;; *) [ $m = 1 ] || continue;; esac",
        "h=0; case $n in bwrap|xdg-dbus-proxy|sh|bash|dash) h=1;; esac; a=; [ $m = 1 ] && a=$(tr '\\0\\n\\t' '\\37  ' <$p/cmdline); e=; case $g in */snap.*) e=$(readlink $p/exe);; esac",
        "read -r s <$p/stat || continue; s=${s##*) }; set -- $s; q=$2; shift 19; printf 'pid\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n' ${p#/proc/} $q $1 $h $m \"$g\" \"$e\" \"$a\"",
        "IFS=/; for w in $g; do case $w in app-*.service|dbus-*.service) case \" $us \" in *\" $w \"*) ;; *) us=\"$us $w\";; esac;; esac; done; unset IFS",
        "done 2>/dev/null; for w in $us; do printf 'main\\t%s\\t%s\\n' \"$w\" \"$(systemctl --user show -p MainPID --value -- \"$w\" 2>/dev/null)\"; done"].join("\n")
    function quote(s) { return "'" + s.replace(/'/g, "'\\''") + "'" }
    function look() { asked = true; if (/^[\w.+@-]+$/.test(app)) shell.connectSource("bash -c " + quote(question)) }
    P5.DataSource {
        id: shell; engine: "executable"
        onNewData: (source, d) => {
            disconnectSource(source)
            if (source.endsWith("# quit")) p.after()
            else p.pids = Owner.find(p.app.replace(/\.desktop$/, ""), d.stdout)
        }
    }
}
