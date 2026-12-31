import QtQuick
// What a dock shows when the screen is too narrow for everything: pieces go one after the other until the rest fits, then programs that are only pinned, then open ones.
// The launcher, network, sound, notifications and the clock always stay: the theme takes their width off `room` before.
//   Fit { id: fit; room: …; least: 30; tasks: d.tasks; widths: ({ music: tune.visible_ ? tune.implicitWidth + 8 : 0, … }) }      visible: fit.has("music")
// A width of 0 = the computer has no such piece. A piece must report the same width whether it is shown or not.
QtObject {
    id: f
    property real room: 0                       // for the pieces in `widths` and the programs together
    property real least: 30                     // the narrowest a program gets
    property var tasks: []
    property var widths: ({})                   // name -> width with its gap
    property var order: ["desktops", "disk", "tray", "gpu", "memory", "cpu", "music"]     // who goes first; "tray" = the icons of the background programs, their arrow stays
    readonly property string gone: {            // a string: whoever looks at it is only told when it really changes
        let sum = tasks.length * least, out = []
        for (const n of order) sum += widths[n] ?? 0
        for (const n of order) { if (sum <= room || room <= 0) break; if (widths[n] > 0) { sum -= widths[n]; out.push(n) } }
        return out.join()
    }
    function has(name) { return (widths[name] ?? 0) > 0 && !gone.split(",").includes(name) }
    // What is left when every program has `comfy` px, up to `most`: the music gives this to its title. widths.music is its width without it, so nothing runs in a circle
    function spare(comfy, most) {
        let left = room - programs.length * comfy
        for (const n of order) if (has(n)) left -= widths[n]
        return Math.max(0, Math.min(most, Math.floor(left)))
    }
    readonly property var programs: {
        let left = room
        for (const n of order) if (has(n)) left -= widths[n]
        const most = Math.max(1, Math.floor(left / least))
        if (room <= 0 || tasks.length <= most) return tasks
        let extra = tasks.length - most
        const drop = {}
        for (const idle of [true, false]) for (let i = tasks.length - 1; i >= 0 && extra > 0; --i) if (!drop[i] && !tasks[i].active && (idle ? !tasks[i].running : true)) { drop[i] = true; --extra }
        return tasks.filter((t, i) => !drop[i])
    }
}
