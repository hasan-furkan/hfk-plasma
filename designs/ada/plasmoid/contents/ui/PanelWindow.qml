import QtQuick
import QtQuick.Effects
import org.kde.plasma.core as PlasmaCore
// An open panel: a clear window over the dock in which the piece's own surface grows up and sideways, and shrinks back.
// When it opens and closes is decided by core/shell/Shell; this is Ada's own window in place of core/shell/Popup, because it covers the piece.
PlasmaCore.Dialog {
    id: w
    required property string module
    property var dock
    property var shell
    property Component body
    readonly property bool open: dock.openModule === module
    readonly property int edge: 36               // room for the shadow
    readonly property real fullWidth: dock.panelWidth(module)
    readonly property real fullHeight: loader.implicitHeight + Style.unit
    property real grow: 0                        // 0 the piece, 1 the panel
    property real left: 0                        // of the panel, in the dock
    property real pieceX: 0                      // the piece it grows from or shrinks to, in the dock
    readonly property real fromX: pieceX - left  // and in the panel, whose place follows a moment after the start
    property real fromWidth: Style.unit
    signal finished()

    // opened by hover it is a Tooltip, which gets no keyboard; the same window takes it when it is pinned
    property bool keyboard: false
    readonly property bool held: open && shell.pinned
    onHeldChanged: if (held) { keyboard = true; if (visible) Qt.callLater(take) }
    type: keyboard ? PlasmaCore.Dialog.AppletPopup : PlasmaCore.Dialog.Tooltip
    backgroundHints: PlasmaCore.Dialog.NoBackground
    flags: Qt.WindowStaysOnTopHint
    location: PlasmaCore.Types.Floating
    hideOnWindowDeactivate: false
    x: dock.screenX + Math.round(left) - edge
    y: dock.screenY + dock.lead + Style.unit - fullHeight - edge
    visible: false

    function take() { if (held) { requestActivate(); loader.forceActiveFocus() } }
    property bool had: false                     // the keyboard was here; losing it is a click outside
    onActiveChanged: if (active) had = true; else if (had) lost.restart()
    readonly property Timer lost: Timer { interval: 80; onTriggered: if (!w.active && w.held && !w.dock.d.demo) w.dock.close() }

    readonly property NumberAnimation growing: NumberAnimation { target: w; property: "grow"; to: 1; duration: Style.move; easing.type: Easing.OutCubic }
    readonly property NumberAnimation shrinking: NumberAnimation { target: w; property: "grow"; to: 0; duration: Style.move; easing.type: Easing.OutCubic; onFinished: w.leave() }
    readonly property NumberAnimation fading: NumberAnimation { target: stage; property: "opacity"; to: 0; duration: 110; onFinished: w.leave() }
    readonly property Timer leaving: Timer { interval: 40; onTriggered: if (!w.open) w.finished() }
    // KWin fades a new window in; until it covers the piece, the piece stays
    readonly property Timer handover: Timer { interval: 180; onTriggered: w.dock.cover(w.module, true) }
    function leave() { handover.stop(); dock.cover(module, false); leaving.start() }
    // the piece stands in the dock with a new place and width as soon as a panel opens or closes; the surface travels between the two
    function from(x, width) {
        fromWidth = Math.min(width, fullWidth); pieceX = x
        return fromX > -edge && fromX + fromWidth < fullWidth + edge
    }
    function start() {
        const p = dock.pieces[module], x = p.x, width = p.width
        keyboard = shell.pinned; left = dock.places[module] ?? x; from(x, width)
        visible = true; growing.start(); handover.start()
        if (held) take()
    }
    function close() {
        if (open) return
        if (from(dock.places[module], dock.pieces[module].goal)) shrinking.start()
        else { handover.stop(); dock.cover(module, false); fading.start() }
    }
    onOpenChanged: {
        if (open) { leaving.stop(); shrinking.stop(); fading.stop(); stage.opacity = 1; had = false; keyboard = shell.pinned; left = dock.places[module]; if (!handover.running) dock.cover(module, true); growing.start(); Qt.callLater(take) }
        else { lost.stop(); growing.stop(); Qt.callLater(close) }
    }
    readonly property Connections moving: Connections { target: w.dock; function onPlacesChanged() { if (w.open && w.shell.module === w.module) w.left = w.dock.places[w.module] } }

    mainItem: Item {
        id: stage
        readonly property real wide: w.fullWidth + 2 * w.edge
        readonly property real high: w.fullHeight + w.edge + w.dock.below
        width: wide; height: high
        // an old size from KWin, see core/shell/Popup.qml
        readonly property bool off: width !== wide || height !== high
        property int tries: 0
        onOffChanged: if (off) refit.start(); else if (!refit.running) tries = 0
        Timer { id: refit; interval: 20; onTriggered: if (stage.off && stage.tries < 8) { stage.tries++; stage.width = Qt.binding(() => stage.wide); stage.height = Qt.binding(() => stage.high); restart() } else stage.tries = 0 }
        focus: true
        Keys.onEscapePressed: w.dock.close()
        // the clear border of the window lies over the neighbours: what happens there belongs to the dock
        function inDock(p) { return Qt.point(p.x - w.edge + w.left, p.y - (height - w.dock.height)) }
        function local(q) { return Qt.point(q.x + w.edge - w.left, q.y + height - w.dock.height) }
        // Where the hand is. When the window grows or moves under a resting hand Qt keeps the old place in the window, and a click would hit whatever slid there.
        // Until the hand really moves, its last place in the dock counts, and `still` keeps everything away from the content.
        property bool stale: true
        property var seen: null
        function trust() { stale = false }
        function doubt() { stale = true; seen = hand.hovered ? hand.point.position : null }
        onHeightChanged: doubt()
        Connections { target: w; function onLeftChanged() { stage.doubt() } function onOpenChanged() { stage.doubt() } }
        HoverHandler {
            id: hand
            function look() {
                if (!w.open) return
                const p = stage.stale ? stage.local(w.dock.hand) : point.position
                const on = hovered && shape.contains(stage.mapToItem(shape, p.x, p.y))
                w.shell.overPanel = on
                if (!on) w.shell.track(hovered ? stage.inDock(p) : Qt.point(-99, -99))
            }
            onPointChanged: {
                if (!hovered) return
                const p = point.position
                if (stage.stale) { if (!stage.seen) stage.seen = p; else if (p.x !== stage.seen.x || p.y !== stage.seen.y) { w.dock.hand = stage.inDock(p); Qt.callLater(stage.trust) } }
                if (!stage.stale) w.dock.hand = stage.inDock(p)
                look()
            }
            onHoveredChanged: look()
        }
        function clicked(p, button) { const m = button === Qt.LeftButton ? w.shell.at(inDock(p)) : ""; if (m && w.open) w.dock.toggle(m); else w.dock.close() }
        function onStrip(p) { const q = mapToItem(strip, p.x, p.y); return strip.contains(q) }
        property int turnedBy: 0
        function turned(e) { turnedBy += e.angleDelta.y; const n = Math.trunc(turnedBy / 120); if (n) { turnedBy -= n * 120; w.dock.pieces[w.module].wheel(n) } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; onClicked: e => stage.clicked(Qt.point(e.x, e.y), e.button) }
        MouseArea {
            id: still
            anchors.fill: parent; z: 2000; visible: stage.stale; hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            onClicked: e => { const p = stage.local(w.dock.hand); if (!stage.onStrip(p)) { if (!shape.contains(stage.mapToItem(shape, p.x, p.y))) stage.clicked(p, e.button) } else if (w.open && e.button === Qt.LeftButton) w.dock.toggle(w.module) }
            onWheel: e => { if (stage.onStrip(stage.local(w.dock.hand))) stage.turned(e) }
        }
        RectangularShadow { anchors.fill: shape; radius: Style.unit / 2; offset.y: 4 + 6 * w.grow; blur: 14 + 18 * w.grow; color: "#80000000" }
        Surface {
            id: shape
            width: w.fromWidth + (w.fullWidth - w.fromWidth) * w.grow
            height: Style.unit + (w.fullHeight - Style.unit) * w.grow
            x: w.edge + w.fromX * (1 - w.grow)
            y: w.edge + w.fullHeight - height
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; onWheel: {} }
            Item {
                anchors.fill: parent; clip: w.grow < 1
                Strip {
                    id: strip
                    width: parent.width; anchors.bottom: parent.bottom; height: Style.unit
                    module: w.module; d: w.dock.d; dock: w.dock; panel: true
                    reveal: w.open ? 1 : w.grow
                    // still the piece: a click pins the panel, the next one closes it
                    MouseArea { z: -1; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (w.open) w.dock.toggle(w.module); onWheel: e => stage.turned(e) }
                }
                Loader {
                    id: loader
                    focus: true
                    width: w.fullWidth
                    x: w.edge - shape.x
                    y: parent.height - Style.unit - height + 14 * (1 - w.grow)
                    opacity: Math.max(0, (w.grow - 0.35) / 0.65)
                    sourceComponent: w.body
                }
                // a press into the panel pins it
                Item { width: parent.width; height: parent.height - Style.unit; z: 1000; PointHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; onActiveChanged: if (active && w.open) w.shell.pin() } }
            }
        }
    }
}
