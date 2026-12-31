import QtQuick
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TM
import "edge.js" as Edge
// The colours a window shows along its lowest edge, for a dock that continues it. Draws nothing.
//   Joined { id: edge } EdgeColour { window: edge.window; secret: edge.secret; span: bar.width } … parts: [{ from, to, colour }], places from 0 to 1; empty = not known, take a colour of your own
// One look: a stream of the window as Plasma's own previews use it, one frame of it, of that the two lowest rows, then the stream is closed. Nothing but the colours is kept.
// It looks when another window comes, several times in the two seconds after its title or the width has changed (a page is drawn some time after its title), and otherwise every `pause` ms, because no event tells that a program has changed its colour.
Item {
    id: e
    property string window: ""              // empty: do not look; the last colours stay
    property bool secret: false             // excluded from capture: no colours
    property real span: 1920                // width of the window
    property int pause: 2000
    property var parts: []                  // one entry, or a few if the edge has several colours
    property color main: "transparent"      // the colour of the longest part
    property string of: ""                  // the window the colours belong to
    readonly property bool settled: secret || window === "" || of === window

    // a colour that differs from the shown one has to be seen again before it is taken, more often the more restless the window is: a film or a page that scrolls does not move the ground
    property var waiting: null
    property int seen: 0
    property int unrest: 0
    property int blank: 0                   // looks in a row that found a picture and no colour, and when that began
    property real blankFrom: 0

    opacity: 0; width: span; height: 2
    onWindowChanged: { waiting = null; unrest = 0; seen = 0; blank = 0; cast.active = false; burst.stop(); if (window) { look(); early.count = 0; early.restart() } }
    onSecretChanged: if (secret) { parts = []; of = "" }
    onSpanChanged: soon()
    property int rounds: 3                  // a title that changes all the time (a clock, a spinner) uses these up and then gets one round in 8 s
    function soon() { if (window && rounds > 0) { --rounds; unrest = 0; again.stop(); burst.step = 0; burst.restart(); refill.start() } }
    function look() { if (window && !cast.active) { cast.active = true; late.restart() } }
    // found = parts; [] = a picture without a colour of its own; null = no picture came, that says nothing
    function done(found) {
        const w = cast.item?.uuid ?? ""
        cast.active = false; late.stop()
        if (!w || w !== window) { if (window) look(); return }
        if (of !== w) return take(found ?? [], w)
        if (!found) return
        // pictures that scroll past are gone after a look or two; if they stay, the last colour belongs to something that is no longer there
        if (found.length) blank = 0
        else if (parts.length) { if (!blank++) blankFrom = Date.now(); if (blank >= 5 && Date.now() - blankFrom >= 3.5 * pause) return take([], w) }
        if (Edge.same(found, parts) || !found.length) { if (waiting) unrest = Math.min(3, unrest + 1); waiting = null; return }
        if (waiting && Edge.same(found, waiting)) { if (++seen > unrest) take(found, w); else again.restart() }
        else { if (waiting) unrest = Math.min(3, unrest + 1); waiting = found; seen = 1; again.restart() }
    }
    function take(found, w) { waiting = null; blank = 0; if (of === w) unrest = Math.min(3, unrest + 1); parts = found; if (found.length) main = Edge.longest(found); of = w }

    Timer { id: burst; property int step: 0; interval: [150, 250, 400, 600, 900][step]; onTriggered: { e.look(); if (step < 4) { ++step; restart() } } }
    Timer { id: refill; interval: 8000; repeat: true; onTriggered: if (++e.rounds >= 3) stop() }
    Timer { id: early; property int count: 0; interval: count ? 900 : 350; onTriggered: { e.look(); if (!count++) restart() } }     // a new window may not have drawn everything yet
    Timer { id: again; interval: e.unrest > 1 ? 4000 : 120; onTriggered: e.look() }
    Timer { id: late; interval: 700; onTriggered: e.done(null) }        // no picture came
    Timer { interval: e.pause; repeat: true; running: e.window !== ""; onTriggered: e.look() }

    Loader {
        id: cast
        // Always ended by unloading: PipeWireSourceItem of Plasma 6.6 crashes the shell when its nodeId goes back to 0, as it would with a binding when the window closes
        active: false
        sourceComponent: Item {
            id: strip
            property string uuid
            property int tries: 0
            Component.onCompleted: uuid = e.window
            width: e.span; height: 2; clip: true
            function grab() { if (!grabToImage(r => { if (cast.item === strip) reader.read(r) }, Qt.size(e.span, 2))) e.done(null) }
            function gone() { if (cast.item === strip) { late.stop(); cast.active = false } }       // the window has closed
            TM.ScreencastingRequest { id: request; uuid: strip.uuid; onNodeIdChanged: if (request.nodeId) source.nodeId = request.nodeId; else Qt.callLater(strip.gone) }
            PipeWire.PipeWireSourceItem {
                id: source
                width: parent.width; height: streamSize.width > 0 ? width * streamSize.height / streamSize.width : 2; y: 2 - height
                onReadyChanged: if (ready) Qt.callLater(strip.grab)
            }
        }
    }
    Canvas {
        id: reader
        width: e.span; height: 2; renderTarget: Canvas.Image; renderStrategy: Canvas.Immediate
        property var held: null
        function read(result) { held = result; loadImage(result.url); if (held && isImageLoaded(result.url)) get() }     // ready at once, then without the signal
        onImageLoaded: if (held) get()
        function get() {
            const c = getContext("2d"), w = Math.floor(width), url = held.url
            c.clearRect(0, 0, w, 2); c.drawImage(url, 0, 0)
            const data = c.getImageData(0, 0, w, 2).data
            c.clearRect(0, 0, w, 2); unloadImage(url); held = null
            // the first frame may come before its content
            if (!data[3] && !data[4 * w - 1] && cast.item && cast.item.tries++ < 4) return Qt.callLater(cast.item.grab)
            const found = Edge.parts(data, w)
            Qt.callLater(e.done, found)
        }
    }
}
