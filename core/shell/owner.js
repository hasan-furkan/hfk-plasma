.pragma library
// Which running processes are a program of the dock. Only what is proven counts, because the answer gets SIGTERM: in doubt there is none. Tests: tools/docks-test.py
// Proof is the systemd unit the desktop started the program in, and in that unit its first process or one that runs the command of the desktop file.
// Outside every such unit (started by a script, a session without systemd): the command of the desktop file, with its arguments, and no other desktop file that starts the same file, under whatever name.

// [{pid, start, group}] from the answer to Programs.qml's question. app = name of the desktop file without its ending; start = when the process began, so that a number used again is noticed
function find(app, text) {
    const all = [], mains = {}, others = [], names = []
    let line = ""
    for (const l of String(text).split("\n")) {
        const w = l.split("\t")
        if (w[0] === "exec") line = w.slice(1).join("\t")
        else if (w[0] === "also") others.push(w.slice(1).join("\t"))
        else if (w[0] === "name") names.push(w.slice(1).join("\t"))
        else if (w[0] === "main") mains[w[1]] = Number(w[2])
        else if (w[0] === "pid" && w.length > 8) all.push({ pid: Number(w[1]), parent: Number(w[2]), start: w[3], helper: w[4] === "1", runs: w[5] === "1", group: w[6], file: w[7], args: w[8].split("\x1f") })
    }
    const byPid = {}, command = words(line), alone = !others.some(o => rival(app, o, names.concat(base(command[0]))))
    for (const p of all) { p.unit = unitOf(p.group); byPid[p.pid] = p }
    const own = all.filter(p => {
        if (p.helper) return false
        if (!p.unit) return p.runs && alone && command.slice(1).filter(a => !/%[a-zA-Z]/.test(a)).every(a => p.args.includes(a))
        if (p.unit.app !== app) return false
        if (p.unit.snap) return p.file.startsWith("/snap/" + p.unit.snap + "/")
        // the first process of the unit; a shell or a sandbox that only holds the program gives way to it
        let first = p
        while (byPid[first.parent]?.helper && byPid[first.parent].group === p.group) first = byPid[first.parent]
        return p.runs || first.pid === (p.unit.first || mains[p.unit.name])
    })
    // the uppermost ends the others itself
    return own.filter(p => !own.some(o => o.pid === p.parent)).sort((a, b) => a.pid - b.pid).map(p => ({ pid: p.pid, start: p.start, group: p.group }))
}
// The innermost unit in a cgroup path that names a program: {name, app, first (0 = systemd knows it), snap}, null = there is none
function unitOf(group) {
    const plain = s => s.replace(/\\x([0-9a-f]{2})/g, (all, h) => String.fromCharCode(parseInt(h, 16)))
    for (const name of group.split("/").reverse()) {
        let m
        if ((m = name.match(/^snap\.([^.]+)\.(.+?)[-.][0-9a-f-]{36}\.scope$/))) return { name: name, app: m[1] + "_" + m[2], first: 0, snap: m[1] }
        if ((m = name.match(/^app-(?:flatpak-(?=.*\.))?(.+)-(\d+)\.scope$/))) return { name: name, app: plain(m[1]), first: Number(m[2]), snap: "" }
        if ((m = name.match(/^app-(.+?)(?:@.*)?\.(?:service|scope)$/)) || (m = name.match(/^dbus-:[\d.]+-(.+)@\d+\.service$/))) return { name: name, app: plain(m[1]), first: 0, snap: "" }
    }
    return null
}
// the words of an Exec line
function words(line) { return (line.match(/"(?:\\.|[^"\\])*"|\S+/g) ?? []).map(w => w[0] === '"' ? w.slice(1, -1).replace(/\\(.)/g, "$1") : w) }
function base(file) { return String(file ?? "").replace(/^.*\//, "") }
// "<file>:Exec=<line>" of another desktop file that names the program anywhere. names = what leads to its file: the command itself, links to it, scripts that name it
function rival(app, found, names) {
    const at = found.indexOf(":Exec="), id = found.slice(0, at).replace(/^.*?\/applications\//, "").replace(/\//g, "-")
    return at > 0 && id !== app + ".desktop" && words(found.slice(at + 6)).some(w => [w, ...w.split(/[\s="';]+/)].some(x => x && (names.includes(x) || names.includes(base(x)))))
}
