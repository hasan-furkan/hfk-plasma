import QtQuick
// The last minute(s) as a mountain line: the higher a peak, the more dawn it catches.
Canvas {
    id: r
    property var values: []
    readonly property real peak: Math.max(0, ...(values || []).filter(x => Style.known(x)))
    readonly property real ceiling: Math.max(12, Math.min(100, peak * 1.12))   // the form fills the frame, the colour tells the true height
    property real footRadius: 0
    onValuesChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const c = getContext("2d"), w = width, h = height, v = (values || []).map(x => Style.known(x) ? Math.max(0, Math.min(100, x)) : 0)
        c.reset()
        if (v.length < 2) return
        const n = Math.max(12, v.length), step = w / (n - 1), x0 = w - (v.length - 1) * step
        const X = i => x0 + i * step, Y = i => h - 6 - (h - 12) * v[i] / ceiling
        const line = () => {
            c.moveTo(X(0), Y(0))
            for (let i = 1; i < v.length; ++i) c.bezierCurveTo(X(i) - step / 2, Y(i - 1), X(i) - step / 2, Y(i), X(i), Y(i))
        }
        const ramp = (a, b) => { const g = c.createLinearGradient(0, 0, 0, h); for (let i = 0; i <= 6; ++i) { const t = (1 - i / 6) * Math.max(0.42, ceiling / 100); g.addColorStop(i / 6, Style.dawn(t + 0.12, a + (b - a) * i / 6)) } return g }
        c.beginPath(); line(); c.lineTo(w, h); c.lineTo(x0, h); c.closePath()
        c.fillStyle = ramp(0.80, 0.16); c.fill()
        c.beginPath(); line(); c.lineWidth = 2; c.lineJoin = "round"; c.strokeStyle = ramp(1, 0.9); c.stroke()
        if (footRadius > 0) {   // follow the round lower corners of the panel
            const q = footRadius
            c.globalCompositeOperation = "destination-out"; c.fillStyle = "black"
            c.beginPath(); c.moveTo(0, h - q); c.arc(q, h - q, q, Math.PI, Math.PI / 2, true); c.lineTo(0, h); c.closePath(); c.fill()
            c.beginPath(); c.moveTo(w, h - q); c.arc(w - q, h - q, q, 0, Math.PI / 2); c.lineTo(w, h); c.closePath(); c.fill()
        }
    }
}
