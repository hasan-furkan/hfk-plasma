import QtQuick
// The one surface of this design: a dark piece of sky; light stands on its lower edge and reaches as far as the level.
// Painted once per visible change, never on a timer.
Canvas {
    id: s
    property real value: NaN              // 0..100; NaN = no light
    property real radius: 17
    property real footRadius: radius
    property var corners: [radius, radius, footRadius, footRadius]     // top left, top right, bottom right, bottom left
    property color high: "#1a2436"
    property color low: "#0d131f"
    property real strength: 1
    property real reach: 0.86             // how far up the light climbs, as a share of the height
    property bool rim: true
    readonly property int edge: Style.known(value) ? Math.round(Math.max(0, Math.min(100, value)) / 100 * width) : -1
    onEdgeChanged: requestPaint()
    onHighChanged: requestPaint()
    onStrengthChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onImageLoaded: requestPaint()
    Component.onCompleted: loadImage(Qt.resolvedUrl("grain.png"))
    function shape(c, i) {
        const w = width - i, h = height - i, [a, b, e, f] = corners.map(r => Math.max(0, r - i))
        c.beginPath()
        c.moveTo(i + a, i); c.lineTo(w - b, i); if (b) c.arc(w - b, i + b, b, -Math.PI / 2, 0)
        c.lineTo(w, h - e); if (e) c.arc(w - e, h - e, e, 0, Math.PI / 2)
        c.lineTo(i + f, h); if (f) c.arc(i + f, h - f, f, Math.PI / 2, Math.PI)
        c.lineTo(i, i + a); if (a) c.arc(i + a, i + a, a, Math.PI, Math.PI * 1.5)
        c.closePath()
    }
    onPaint: {
        const c = getContext("2d"), w = width, h = height
        c.reset()
        if (w < 4 || h < 4) return
        let g = c.createLinearGradient(0, 0, 0, h)
        g.addColorStop(0, high); g.addColorStop(1, low)
        shape(c, 0); c.fillStyle = g; c.fill()
        c.globalCompositeOperation = "source-atop"
        // the sun stands under the lower edge, exactly at the level: light rises over it as a dome and lies low behind it
        const dome = h * 0.62
        if (edge >= 0 && value > 0) for (let x = 0; x < w && x < edge + dome * 2; x += 2) {   // strips of 2 px: half the work, no visible step
            const back = Math.max(0, edge - x) / (dome * 1.7), ahead = Math.max(0, x - edge) / dome
            const sun = x <= edge ? Math.exp(-back * back) : Math.exp(-ahead * ahead * 1.25)
            const a = strength * (x <= edge ? 0.62 + 0.38 * sun : sun), tall = h * reach * (0.58 + 0.42 * sun)
            if (a < 0.01) continue
            const t = Math.min(x, edge) / w + 0.05 + 0.13 * sun
            g = c.createLinearGradient(0, h - tall, 0, h)
            g.addColorStop(0, Style.dawn(t - 0.40, 0)); g.addColorStop(0.3, Style.dawn(t - 0.32, a * 0.10)); g.addColorStop(0.62, Style.dawn(t - 0.17, a * 0.38)); g.addColorStop(1, Style.dawn(t, a * 0.90))
            c.fillStyle = g; c.fillRect(x, h - tall, 2, tall)
        }
        if (edge > 1) for (let x = 0; x < edge; x += 2) {   // the exact level: a fine lit line on the edge
            c.fillStyle = Style.dawn(x / w + 0.24, strength * 0.9); c.fillRect(x, h - 2, Math.min(2, edge - x), 2)
        }
        if (isImageLoaded(Qt.resolvedUrl("grain.png")))
            for (let y = 0; y < h; y += 128) for (let x = 0; x < w; x += 128) c.drawImage(Qt.resolvedUrl("grain.png"), x, y)
        if (rim) {
            g = c.createLinearGradient(0, 0, 0, h)
            g.addColorStop(0, Qt.rgba(0.78, 0.86, 1, 0.20)); g.addColorStop(0.5, Qt.rgba(0.78, 0.86, 1, 0.08)); g.addColorStop(1, Qt.rgba(0.78, 0.86, 1, 0.07))
            shape(c, 0.5); c.strokeStyle = g; c.lineWidth = 1; c.stroke()
        }
    }
}
