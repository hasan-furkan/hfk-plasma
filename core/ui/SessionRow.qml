import QtQuick
import "parts" as Parts
// The row under the launcher: lock, sleep and log out at the left, restart and shut down at the right. Without the service, or when nothing is allowed, it has no height.
//   SessionRow { look: …; session: data.session; width: …; onChosen: dock.close(); onBack: input.forceActiveFocus() }
Item {
    id: r
    required property var look
    required property var session               // data.session, or null
    signal chosen()                             // comes before the action: the panel closes first
    signal back()                               // the keyboard goes back up
    readonly property var actions: session?.actions ?? []
    readonly property var ends: ["restart", "off"]
    readonly property bool shown: actions.length > 0
    // a language with long words: the left ones keep only their icons
    readonly property bool tight: full.implicitWidth > width
    implicitHeight: shown ? look.control + 18 : 0; height: implicitHeight; visible: shown
    function enter() { if (shown) step(0, 1) }
    function all() { const out = []; for (const g of [first, last]) for (let i = 0; i < g.count; ++i) out.push(g.itemAt(i)); return out }
    function step(from, by) { const l = all(), at = l.findIndex(b => b.activeFocus); l[at < 0 ? from : Math.max(0, Math.min(l.length - 1, at + by))]?.forceActiveFocus(Qt.TabFocusReason) }
    Keys.onRightPressed: step(0, 1)
    Keys.onLeftPressed: step(0, -1)
    Keys.onUpPressed: back()
    Keys.onEscapePressed: back()
    component One: Parts.Button {
        required property var modelData
        look: r.look; quiet: true; icon: modelData.icon; label: modelData.title
        onClicked: { const s = r.session, id = modelData.id; r.chosen(); s.run(id) }
    }
    Rectangle { width: parent.width; height: 1; color: r.look.line }
    Row { id: full; visible: false; spacing: 2; Repeater { model: r.actions; delegate: One { text: modelData.title } } }     // only measured
    Row { anchors.left: parent.left; y: 10; spacing: 2; Repeater { id: first; model: r.actions.filter(a => !r.ends.includes(a.id)); delegate: One { text: r.tight ? "" : modelData.title } } }
    Row { anchors.right: parent.right; y: 10; spacing: 2; Repeater { id: last; model: r.actions.filter(a => r.ends.includes(a.id)); delegate: One { text: modelData.title } } }
}
