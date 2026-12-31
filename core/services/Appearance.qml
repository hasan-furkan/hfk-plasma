import QtQuick
import org.kde.plasma.plasma5support as P5
// The installed themes and the change from one to another. All of it is done by the command `hfk-plasma`, outside Plasma: the change goes on when Plasma restarts and takes this file with it.
Item {
    id: a
    property bool wanted: false         // true while the picker is shown; only then anything runs
    property bool window: false         // the picker stands in a window of its own and will still be there when the change is over
    property var themes: []             // [{id, name, picture}]
    property string current: ""         // "" = the user's own desktop
    property bool canReturn: false      // there is an old desktop to go back to
    property bool known: false          // the first answer is there
    property bool broken: false         // the command is missing or fails
    property string target: ""          // of the last change: a theme's id or "restore"
    property string state: ""           // "", "running", "done", "partly", "failed", or "unread": a change was running and the command does not answer any more
    property string step: ""            // code of the step that is running
    property var failed: []             // codes of the steps that did not work
    property bool starting: false
    property int misses: 0              // answers in a row that could not be read
    readonly property bool busy: starting || state === "running"
    function put(id) {                  // a theme's id, or "restore" for the old desktop
        if (busy || !id) return
        starting = true; target = id; step = ""; failed = []
        shell.run("--start " + (window ? "" : "--notify ") + "'" + String(id).replace(/[^\w-]/g, "") + "'")
    }
    function forget() { state = ""; failed = []; misses = 0; shell.run("--seen") }      // the failure has been read
    function refresh() { shell.run("--json") }
    onWantedChanged: if (wanted) refresh()
    Timer { interval: 500; repeat: true; running: a.wanted && a.busy; onTriggered: a.refresh() }
    P5.DataSource {
        id: shell
        engine: "executable"
        function run(what) { const c = "\"$HOME/.local/bin/hfk-plasma\" " + what; if (!connectedSources.includes(c)) connectSource(c) }
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source.includes("--start")) { a.starting = false; a.refresh(); return }
            if (!source.endsWith("--json")) return
            let r = null
            try { r = JSON.parse(data.stdout) } catch (e) { }
            a.broken = !r; a.known = true
            if (a.starting) return
            a.misses = r ? 0 : a.misses + 1
            if (!r) { if (a.state === "running" && a.misses >= 3) a.state = "unread"; return }
            if (JSON.stringify(a.themes) !== JSON.stringify(r.themes)) a.themes = r.themes
            a.current = r.current; a.canReturn = r.canReturn
            a.target = r.run.target ?? ""; a.step = r.run.step ?? ""; a.failed = r.run.failed ?? []; a.state = r.run.state ?? ""
        }
    }
}
