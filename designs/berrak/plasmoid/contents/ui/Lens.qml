import QtQuick
// Thick clear glass, computed once per size and place: every pixel looks through a rounded edge at the wallpaper behind it
// (Snell, index 1.5, a little dispersion), then the lit edge is added. The result is a still picture and costs nothing afterwards.
// Never write into ImageData.data here: in Qt 6.10 that took seconds or never ended and froze the shell. The canvas is only used to read
// the wallpaper; the result is computed in plain byte arrays and shown as an in-memory bitmap.
Item {
    id: c
    property var wall                 // Wall.qml
    property real originX: 0          // place on the screen
    property real originY: 0
    property real radius: 20
    property real bevel: 13           // width of the curved edge
    property real depth: 20           // thickness under it
    property bool rimOnly: false      // panels frost their middle themselves
    readonly property string source: wall ? wall.source : ""
    onSourceChanged: { fetch(); again.restart() }
    onWidthChanged: again.restart()
    onHeightChanged: again.restart()
    onOriginXChanged: again.restart()
    onOriginYChanged: again.restart()
    Component.onCompleted: { fetch(); again.restart() }
    function fetch() { if (source && !reader.isImageLoaded(source)) reader.loadImage(source) }
    readonly property Timer again: Timer { interval: 30; onTriggered: if (c.width >= 4 && c.height >= 4) reader.requestPaint() }
    property var parts: []            // {x, y, w, h, url}
    Repeater { model: c.parts; Image { required property var modelData; x: modelData.x; y: modelData.y; width: modelData.w; height: modelData.h; source: modelData.url; cache: false; smooth: false } }

    // one row of the wallpaper into job.src
    function readRow(job, y, from, to) {
        const src = job.src, raw = job.raw, w = job.w, iw = job.iw, k = job.k, ox = job.ox
        const line = Math.max(0, Math.min(job.ih - 1, Math.floor((y + 0.5 - job.oy) / k))) * iw
        let o = (y * w + from) * 3, sum = 0
        for (let x = from; x < to; x++) {
            const q = (line + Math.max(0, Math.min(iw - 1, Math.floor((x + 0.5 - ox) / k)))) * 4
            src[o] = raw[q]; src[o + 1] = raw[q + 1]; src[o + 2] = raw[q + 2]
            sum += raw[q + 1]; o += 3
        }
        job.sum += sum; job.count += to - from
    }
    function calm(v) { return v / (1 + v / 170) }     // highlights are held back where type stands
    function look(job, x, y, ch) {                    // the wallpaper between pixels
        const w = job.w, src = job.src
        const px = Math.max(0, Math.min(w - 1.001, x)), py = Math.max(0, Math.min(job.h - 1.001, y))
        const x0 = Math.floor(px), y0 = Math.floor(py), a = px - x0, b = py - y0, o = (y0 * w + x0) * 3 + ch, n = w * 3
        return (src[o] * (1 - a) + src[o + 3] * a) * (1 - b) + (src[o + n] * (1 - a) + src[o + n + 3] * a) * b
    }
    function flat(job, x, y) {
        const o = (y * job.w + x) * 3, i = (y * job.w + x) * 4, add = 13 + 5 * (1 - y / job.h), open = 1 - job.veil, px = job.px
        px[i] = Math.min(255, calm(job.src[o]) * open + add)
        px[i + 1] = Math.min(255, calm(job.src[o + 1]) * open + add + 1.5)
        px[i + 2] = Math.min(255, calm(job.src[o + 2]) * open + add + 3)
        px[i + 3] = 255
    }
    function edge(job, x, y, d, nx, ny) {
        const px = job.px, i = (y * job.w + x) * 4, B = job.bevel
        const u = Math.max(0, Math.min(1, 1 - Math.max(0, d) / B))                      // sine of the surface tilt
        const bend = Math.tan(Math.asin(u) - Math.asin(u / 1.5)) * (job.depth + B * Math.sqrt(1 - u * u))
        const face = nx * -0.42 + ny * -0.91, lit = Math.max(0, face), back = Math.max(0, -face)
        const line = Math.max(0, 1 - Math.abs(d - 0.8) / 1.1)                           // the edge itself
        const inner = Math.exp(-Math.pow((d - B * 0.62) / 2.2, 2))                      // light caught inside, on the far side
        const glow = 13 + 5 * (1 - y / job.h) + 26 * u * u * u * (0.25 + lit) + 20 * u * u * back + 9 * inner * back * u
                   + line * (34 + (job.rimOnly ? 120 : 160) * Math.pow(lit, 1.4) + 74 * back * back)
        const keep = (1 - job.veil * (1 - 0.55 * u)) * (1 + 0.5 * u)
        const r = look(job, x - nx * bend * 0.93, y - ny * bend * 0.93, 0), g = look(job, x - nx * bend, y - ny * bend, 1), b = look(job, x - nx * bend * 1.07, y - ny * bend * 1.07, 2)
        px[i] = Math.min(255, (r * u + calm(r) * (1 - u)) * keep + glow * 0.90)
        px[i + 1] = Math.min(255, (g * u + calm(g) * (1 - u)) * keep + glow * 0.95 + 1.5)
        px[i + 2] = Math.min(255, (b * u + calm(b) * (1 - u)) * keep + glow + 3)
        const melt = job.rimOnly ? Math.min(1, u * 1.7) : 1                             // over frosted glass the clear edge fades inwards
        px[i + 3] = Math.round(255 * melt * melt * (3 - 2 * melt) * Math.max(0, Math.min(1, d + 0.5)))
    }
    function pixel(job, x, y) {
        const dx = x + 0.5 - job.w / 2, dy = y + 0.5 - job.h / 2, r = job.r
        const qx = Math.abs(dx) - (job.w / 2 - r), qy = Math.abs(dy) - (job.h / 2 - r), sx = dx < 0 ? -1 : 1, sy = dy < 0 ? -1 : 1
        if (qx > 0 && qy > 0) {
            const l = Math.sqrt(qx * qx + qy * qy), d = r - l
            if (d < job.bevel) edge(job, x, y, d, qx / l * sx, qy / l * sy)
            else if (!job.rimOnly) flat(job, x, y)
        } else if (qx > qy) {
            if (r - qx < job.bevel) edge(job, x, y, r - qx, sx, 0)
            else if (!job.rimOnly) flat(job, x, y)
        } else {
            if (r - qy < job.bevel) edge(job, x, y, r - qy, 0, sy)
            else if (!job.rimOnly) flat(job, x, y)
        }
    }
    function drawRow(job, y, from, to) { for (let x = from; x < to; x++) pixel(job, x, y) }
    // a panel only needs its edge; "near" is how far in from the sides a row has work
    function rows(job, near, act) {
        for (let y = 0; y < job.h; y++) {
            if (!job.rimOnly || y < near || y >= job.h - near || job.w <= 2 * near) act(job, y, 0, job.w)
            else { act(job, y, 0, near); act(job, y, job.w - near, job.w) }
        }
    }
    // a 32-bit bitmap with alpha, top row first, as a data address
    readonly property var pairs: { const a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", t = []; for (let i = 0; i < 4096; i++) t.push(a[i >> 6] + a[i & 63]); return t }
    function line64(bytes, from, to) {
        const t = pairs; let s = ""
        for (let i = from; i < to; i += 3) { const v = bytes[i] << 16 | bytes[i + 1] << 8 | bytes[i + 2]; s += t[v >> 12] + t[v & 4095] }
        return s
    }
    function bitmap(job, x, y, w, h) {
        const head = 123, size = head + w * h * 4, all = new Uint8Array(Math.ceil(size / 3) * 3)      // 14 + 108 bytes of header, one spare
        const u32 = (at, v) => { all[at] = v & 255; all[at + 1] = v >> 8 & 255; all[at + 2] = v >> 16 & 255; all[at + 3] = v >> 24 & 255 }
        all[0] = 66; all[1] = 77; u32(2, size); u32(10, head)
        u32(14, 108); u32(18, w); u32(22, -h); all[26] = 1; all[28] = 32; u32(30, 3); u32(34, w * h * 4)
        u32(54, 0xff0000); u32(58, 0xff00); u32(62, 0xff); u32(66, 0xff000000)
        for (let row = 0; row < h; row++) fill(all, head + row * w * 4, job.px, ((y + row) * job.w + x) * 4, w)
        const out = []
        for (let i = 0; i < all.length; i += 3072) out.push(line64(all, i, Math.min(all.length, i + 3072)))
        return { x: x, y: y, w: w, h: h, url: "data:image/bmp;base64," + out.join("") }
    }
    function fill(to, o, from, i, n) { for (let x = 0; x < n; x++, o += 4, i += 4) { to[o] = from[i + 2]; to[o + 1] = from[i + 1]; to[o + 2] = from[i]; to[o + 3] = from[i + 3] } }
    Canvas {
        id: reader
        width: 1; height: 1; canvasSize: Qt.size(1, 1)
        onImageLoaded: c.again.restart()
        onPaint: c.make(getContext("2d"))
    }
    function make(g) {
        const w = Math.round(width), h = Math.round(height)
        if (w < 4 || h < 4) return
        const job = { w: w, h: h, px: new Uint8Array(w * h * 4), src: new Uint8Array(w * h * 3), raw: null, sum: 0, count: 0, veil: 0.3,
                      r: Math.min(radius, h / 2, w / 2), bevel: bevel, depth: depth, rimOnly: rimOnly }
        if (source !== "" && reader.isImageLoaded(source)) {
            // the picture's own pixels, filled and cut as the desktop shows them
            const im = g.createImageData(source), k = Math.max(wall.screenW / im.width, wall.screenH / im.height)
            job.raw = im.data; job.iw = im.width; job.ih = im.height; job.k = k
            job.ox = (wall.screenW - im.width * k) / 2 - originX; job.oy = (wall.screenH - im.height * k) / 2 - originY
            rows(job, Math.ceil(bevel) + 50, readRow)
        } else job.src.fill(27)
        // the brighter the wallpaper, the darker the glass: white type stays readable on any picture
        if (!rimOnly) job.veil = Math.min(0.62, 0.20 + (job.count ? job.sum / job.count / 255 : 0) * 0.95)
        const near = Math.ceil(Math.max(bevel, radius)) + 1
        rows(job, near, drawRow)
        parts = rimOnly && w > 2 * near && h > 2 * near
            ? [bitmap(job, 0, 0, w, near), bitmap(job, 0, h - near, w, near), bitmap(job, 0, near, near, h - 2 * near), bitmap(job, w - near, near, near, h - 2 * near)]
            : [bitmap(job, 0, 0, w, h)]
        made()
    }
    signal made()
    opacity: parts.length ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 130 } }
}
