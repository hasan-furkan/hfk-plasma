import QtQuick
// Processor, graphics card, memory and disk as one piece with one panel, "system": which of the four is in front. The names of the four keep working as modules.
//   Shell.SystemGroup { id: group; shell: panelShell }      function toggle(m, item, subject) { group.toggle(m, item, subject) }
QtObject {
    id: g
    required property var shell
    readonly property var parts: ["cpu", "gpu", "memory", "disk"]
    property string part: "cpu"
    function toggle(m, item, subject) {
        if (parts.includes(m)) {
            const other = part !== m
            part = m; m = "system"
            if (other && shell.module === m && shell.pinned) return      // the panel stays, another part comes forward
        }
        shell.toggle(m, item, subject)
    }
    function rest(m) { if (!shell.pinned) part = m }         // the hand rests on a value
    function lit(m) { return shell.module === "system" && part === m }
}
