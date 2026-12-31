// The glass of Lens.qml, computed off the shell's own thread (WorkerScript): on that thread every opening of a panel stood still for up to 0.3 s.
// Messages in:  {rows, y, h, w, stamp}  rows of the wallpaper as the screen shows it, two characters a pixel (Wall.qml), or  {id, stamp, x, y, w, h, radius, bevel, depth, rimOnly}  a glass to make.
// Message out: {id, w, h, parts: [{x, y, w, h, url}]}. Only strings and numbers cross: Qt does not hand over an ArrayBuffer.
// A warning of the QML compiler about this file (a const used above its line is enough) ends plasmashell: it is printed from the wrong thread. Declare first, use later.
var paper = null            // {stamp, w, h, px}: three bytes a pixel

// the bitmaps go out as base64: two characters for every 12 bits
var pairs = []
for (let i = 0, a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"; i < 4096; i++) pairs.push(a[i >> 6] + a[i & 63])

function take(m) {
    if (!paper || paper.stamp !== m.stamp) paper = { stamp: m.stamp, w: m.w, h: m.h, px: new Uint8Array(m.w * m.h * 3) }
    const px = paper.px, s = m.rows
    for (let i = 0, o = m.y * m.w * 3; i < s.length; i += 2, o += 3) { const a = s.charCodeAt(i); px[o] = a >> 8; px[o + 1] = a & 255; px[o + 2] = s.charCodeAt(i + 1) }
}
// one row of the wallpaper into job.src
function readRow(job, y, from, to) {
    const src = job.src, p = paper, px = p.px, line = Math.max(0, Math.min(p.h - 1, Math.floor(y + 0.5 + job.oy))) * p.w
    let o = (y * job.w + from) * 3, sum = 0
    for (let x = from; x < to; x++) {
        const q = (line + Math.max(0, Math.min(p.w - 1, Math.floor(x + 0.5 + job.ox)))) * 3
        src[o] = px[q]; src[o + 1] = px[q + 1]; src[o + 2] = px[q + 2]
        sum += px[q + 1]; o += 3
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
function rows(job, near, act) {
    for (let y = 0; y < job.h; y++) {
        if (!job.rimOnly || y < near || y >= job.h - near || job.w <= 2 * near) act(job, y, 0, job.w)
        else { act(job, y, 0, near); act(job, y, job.w - near, job.w) }
    }
}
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
function make(m) {
    const w = m.w, h = m.h, bevel = m.bevel, rimOnly = m.rimOnly
    const job = { w: w, h: h, px: new Uint8Array(w * h * 4), src: new Uint8Array(w * h * 3), sum: 0, count: 0, veil: 0.3, ox: m.x, oy: m.y,
                  r: Math.min(m.radius, h / 2, w / 2), bevel: bevel, depth: m.depth, rimOnly: rimOnly }
    if (paper && paper.stamp === m.stamp) rows(job, Math.ceil(bevel) + 50, readRow)
    else job.src.fill(27)
    // the brighter the wallpaper, the darker the glass: white type stays readable on any picture
    if (!rimOnly) job.veil = Math.min(0.62, 0.20 + (job.count ? job.sum / job.count / 255 : 0) * 0.95)
    const near = Math.ceil(Math.max(bevel, m.radius)) + 1
    rows(job, near, drawRow)
    return rimOnly && w > 2 * near && h > 2 * near
        ? [bitmap(job, 0, 0, w, near), bitmap(job, 0, h - near, w, near), bitmap(job, 0, near, near, h - 2 * near), bitmap(job, w - near, near, near, h - 2 * near)]
        : [bitmap(job, 0, 0, w, h)]
}
WorkerScript.onMessage = m => { if (m.rows !== undefined) take(m); else WorkerScript.sendMessage({ id: m.id, w: m.w, h: m.h, parts: make(m) }) }
