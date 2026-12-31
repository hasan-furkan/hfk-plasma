import QtQuick
import QtQuick.Window
// Opening and closing of a dock's panels, the same for every theme: click, outside click, Escape, switching, hover and keyboard focus. Draws nothing.
//   Item { id: bar                                                     the whole dock
//       Shell { id: panels; hoverOpen: Plasmoid.configuration.hoverOpen ?? true }
//       … a piece: Component.onCompleted: panels.register("cpu", piece)   MouseArea { onClicked: panels.toggle("cpu") }
//       … anything else with a panel, such as a program's menu: panels.toggle("program", button, {id: …})
//       Instantiator { model: panels.current ? [panels.current] : []; delegate: Popup { shell: panels; … } }
//   }
// Hover opens only registered pieces, and never those in `clickOnly`. A panel opened by hover has no keyboard; a click on the piece or into the panel pins it and brings the keyboard.
Item {
    id: s
    property bool hoverOpen: true
    property var clickOnly: ["launcher"]        // modules that need the keyboard at once
    property int openDelay: 250                 // ms at rest on a piece
    property int closeDelay: 300                // ms away from piece and panel
    readonly property string module: current?.module ?? ""
    property var subject: null                  // third argument of toggle(); stays after closing, for the content that is just going
    property var current: null                  // {module, piece, subject, turn} of the open panel; a new object for every opening
    property bool pinned: false                 // opened or confirmed by a click
    property bool overPanel: false              // the Popup writes it

    property var after: null                    // {module, piece}: opens as soon as the panel that is open now has closed, for a menu entry that leads to a panel
    readonly property real above: Screen.height - height - 24       // the height a panel can have on this screen
    signal leavingPanel()                       // the open panel is about to go: its window hides first, while its content is still whole
    function register(module, piece) { pieces[module] = piece }
    function toggle(module, piece, subject) {   // a click
        const p = piece ?? pieces[module]
        dwell.stop()
        if (!p) return
        if (current && current.module === module && current.piece === p) { if (pinned) close(); else pin(); return }
        // the same click may just have closed this panel by taking its focus away
        if (last.module === module && last.piece === p && Date.now() - last.at < 250) return
        show(module, p, subject, true)
    }
    function pin() { if (current) { leaving.stop(); pinned = true } }
    function close() {
        dwell.stop(); leaving.stop()
        if (!current) return
        last = { module: current.module, piece: current.piece, at: Date.now() }
        hushed = over                           // the hand is still there: do not open again until it has been elsewhere
        leavingPanel()
        current = null; pinned = false; overPanel = false
        if (after) { const a = after; after = null; Qt.callLater(() => { if (!current) show(a.module, a.piece, null, true) }) }
    }

    // ---- inside
    anchors.fill: parent; z: 1000               // above the pieces: it sees a press first and lets everything through
    property var pieces: ({})
    property int turns: 0
    property var last: ({})
    property string over: ""                    // registered piece under the pointer
    property string hushed: ""
    property point rest: Qt.point(-99, -99)
    function show(module, piece, subject, byClick) {
        dwell.stop(); leaving.stop()
        if (current) leavingPanel()
        pinned = byClick; overPanel = false
        s.subject = subject ?? null
        current = { module: module, piece: piece, subject: subject ?? null, turn: ++turns }
    }
    // A piece that goes away (the last player, the last drive) takes its panel along. `known` says it where a piece hides for another reason: in Ada it stands behind its own panel.
    // Only registered pieces: the button of a program or a tray sign is built anew whenever its list changes, and its menu stays
    function there(piece) { return !!piece && (piece.known ?? piece.visible) }
    readonly property int standing: current && (pieces[current.module] !== current.piece || there(current.piece)) ? current.turn : 0
    property int stood: 0
    onStandingChanged: { if (!standing && current?.turn === stood) Qt.callLater(gone); stood = standing }
    function gone() { if (current && !standing) close() }
    function inside(item, p) { return !!item && item.visible && item.contains(s.mapToItem(item, p.x, p.y)) }
    function at(p) { for (const m in pieces) if (inside(pieces[m], p)) return m; return "" }
    function opens(m) { return hoverOpen && m !== "" && m !== hushed && !clickOnly.includes(m) }
    function track(p) {
        const m = at(p)
        if (m !== over) { over = m; if (m !== hushed) hushed = ""; rest = Qt.point(-99, -99); dwell.stop() }
        if (pinned || hand.active) return
        if (!current) {
            if (opens(m) && Math.hypot(p.x - rest.x, p.y - rest.y) > 4) { rest = p; dwell.restart() }
        } else if (m === module) leaving.stop()
        else if (opens(m)) show(m, pieces[m], null, false)
        else if (!leaving.running) leaving.start()
    }
    onOverPanelChanged: if (overPanel) leaving.stop(); else if (current && !pinned && over !== module) leaving.restart()
    Timer { id: dwell; interval: s.openDelay; onTriggered: if (!s.current && s.opens(s.over) && s.there(s.pieces[s.over])) s.show(s.over, s.pieces[s.over], null, false) }
    Timer { id: leaving; interval: s.closeDelay; onTriggered: if (!s.pinned && !s.overPanel && s.over !== s.module) s.close() }
    HoverHandler {                              // on the dock, not on this item: above the pieces it would take their own hover away
        parent: s.parent
        onPointChanged: if (hovered) s.track(point.position)
        onHoveredChanged: if (!hovered) { s.over = ""; s.hushed = ""; s.rest = Qt.point(-99, -99); dwell.stop(); if (s.current && !s.pinned && !s.overPanel) leaving.restart() }
    }
    // a press on the dock itself: next to the pieces, or on something that has no panel, counts as outside. The dock never takes the keyboard, so the panel would not notice
    PointHandler {
        id: hand
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onActiveChanged: if (active) { dwell.stop(); const p = point.position; if (s.current && !s.inside(s.current.piece, p) && s.at(p) === "") s.close() }
    }
}
