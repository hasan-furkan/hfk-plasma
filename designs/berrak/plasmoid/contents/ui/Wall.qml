import QtQuick
import QtQuick.Window
import QtQml.WorkerScript
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5
// Which picture lies behind the glass: the setting "wallpaper" of this widget, otherwise the desktop's own setting (read only).
// Read at start and whenever a panel opens; empty = plain dark glass.
Item {
    id: w
    property string source: ""
    property int tries: 0
    readonly property real screenW: Screen.width
    readonly property real screenH: Screen.height
    readonly property string fixed: Plasmoid.configuration.wallpaper || ""
    readonly property string command: "f=$(sed -n 's/^Image=//p' \"${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc\" 2>/dev/null | head -n 1); f=$(printf %s \"${f#file://}\" | sed 's/%23/#/g; s/%3F/?/g; s/%25/%/g'); "
        + "[ -d \"$f\" ] && { d=$f/contents/images_dark; [ -d \"$d\" ] || d=$f/contents/images; f=$d/$(ls -S \"$d\" | head -n 1); }; [ -f \"$f\" ] && printf %s \"$f\""
    P5.DataSource {
        id: run
        engine: "executable"
        onNewData: (name, data) => {
            disconnectSource(name)
            const path = String(data["stdout"] || "").trim()
            w.source = path ? encodeURI("file://" + path).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""       // none: the picture is gone, or the desktop has a plain colour
        }
    }
    function look() { if (fixed) source = fixed.startsWith("/") ? "file://" + fixed : fixed; else run.connectSource(command) }
    onFixedChanged: look()
    Component.onCompleted: look()
    Timer { interval: 700; repeat: true; running: w.source === "" && w.tries < 8; onTriggered: { w.tries++; w.look() } }

    // ---- the glass of the dock and the panels (Lens.qml), made by glass.js on a thread of its own
    property string paper: ""                   // the picture the worker has, whole; empty = none
    readonly property bool settled: source === "" ? tries > 1 : paper !== "" || reader.failed    // no plain glass first when the picture is on its way
    onSourceChanged: { reader.failed = false; reader.load() }
    onScreenWChanged: reader.load()
    onScreenHChanged: reader.load()
    property var kept: []                       // answers of glass.js, the last used in front
    property var asked: ({})
    function glass(m, lens) {
        const n = kept.findIndex(k => k.id === m.id)
        if (n >= 0) { const k = kept.splice(n, 1)[0]; kept.unshift(k); lens.got(k); return }
        if (asked[m.id]) { asked[m.id].push(lens); return }
        asked[m.id] = [lens]; worker.sendMessage(m)
    }
    function forget(lens) { for (const id in asked) asked[id] = asked[id].filter(l => l !== lens) }     // it is going away
    WorkerScript {
        id: worker
        source: "glass.js"
        onMessage: m => {
            w.kept.unshift(m); if (w.kept.length > 24) w.kept.pop()
            const who = w.asked[m.id] ?? []; delete w.asked[m.id]
            for (const lens of who) lens.got(m)
        }
    }
    // Only a canvas can read the pixels of a picture. A few rows at a time: all of them at once would hold up the shell.
    // Never write into ImageData.data: in Qt 6.10 that took seconds or never ended.
    Canvas {
        id: reader
        width: 1; height: 1; canvasSize: Qt.size(1, 1)
        property bool failed: false
        property var im: null; property var raw: null; property int row: 0; property string stamp: ""; property string has: ""
        function load() {
            step.stop(); raw = im = null; w.paper = ""
            if (has && has !== w.source) unloadImage(has)
            has = w.source
            if (!has || w.screenW < 1 || w.screenH < 1) return
            if (isImageLoaded(has)) requestPaint(); else loadImage(has)
        }
        onImageLoaded: if (isImageError(w.source)) failed = true; else requestPaint()
        onPaint: {
            if (!w.source || !isImageLoaded(w.source) || raw) return
            im = getContext("2d").createImageData(w.source); raw = im.data; row = 0
            stamp = w.source + "?" + w.screenW + "x" + w.screenH; step.start()
        }
    }
    Timer {
        id: step
        interval: 8; repeat: true
        onTriggered: {
            // the picture's own pixels, filled and cut as the desktop shows them
            const im = reader.im, raw = reader.raw, sw = Math.round(w.screenW), sh = Math.round(w.screenH), iw = im.width, ih = im.height
            const k = Math.max(sw / iw, sh / ih), ox = (sw - iw * k) / 2, oy = (sh - ih * k) / 2, end = Date.now() + 5, first = reader.row, out = []
            while (reader.row < sh && Date.now() < end) {
                const line = Math.max(0, Math.min(ih - 1, Math.floor((reader.row + 0.5 - oy) / k))) * iw, codes = new Array(sw * 2)
                for (let x = 0, o = 0; x < sw; x++) {
                    const q = (line + Math.max(0, Math.min(iw - 1, Math.floor((x + 0.5 - ox) / k)))) * 4
                    codes[o++] = raw[q] << 8 | raw[q + 1]; codes[o++] = raw[q + 2]
                }
                out.push(String.fromCharCode.apply(null, codes)); reader.row++
            }
            worker.sendMessage({ rows: out.join(""), y: first, w: sw, h: sh, stamp: reader.stamp })
            if (reader.row >= sh) { stop(); w.paper = reader.stamp; const has = reader.has; reader.raw = reader.im = null; reader.unloadImage(has) }
        }
    }
}
