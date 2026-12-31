.pragma library
// From the two lowest rows of a window to the few colours a dock can continue. data = RGBA, two rows of w pixels.
// No function is made inside a loop here, and colours are plain numbers: Qt 6.10 crashes now and then (QV4 CloneBlockContext during garbage collection) when a busy loop owns variables that an inner function uses.
var CELL = 8, SHORT = 48, MOST = 5       // pixels in a cell; a shorter part is a scroll bar, a line, a letter; more parts than this are a picture

function far(a, b) { return Math.max(Math.abs((a >> 16) - (b >> 16)), Math.abs((a >> 8 & 255) - (b >> 8 & 255)), Math.abs((a & 255) - (b & 255))) }
function pixel(data, i) { return data[4 * i] << 16 | data[4 * i + 1] << 8 | data[4 * i + 2] }
function colour(c) { return Qt.rgba((c >> 16) / 255, (c >> 8 & 255) / 255, (c & 255) / 255, 1) }

// the most frequent colour of each cell, -1 where there is none
function cellsOf(data, w) {
    var cells = [], had = [0, 0, 0, 0, 0, 0, 0, 0], x, k, m, i, n, best, most
    for (x = 0; x + CELL <= w; x += CELL) {
        for (k = 0; k < 8; ++k) { i = 4 * ((k & 1) * w + x + (k & 6)); had[k] = data[i + 3] > 0 ? data[i] << 16 | data[i + 1] << 8 | data[i + 2] : -1 }
        best = -1; most = 0
        for (k = 0; k < 8; ++k) { n = 0; for (m = 0; m < 8; ++m) if (had[m] === had[k]) ++n; if (n > most) { most = n; best = had[k] } }
        cells.push(most >= 4 ? best : -1)
    }
    return cells
}
// colours that belong together, the largest group first: lists of colour and size; the first colour of a group stands for it
function groupsOf(cells) {
    var colours = [], sizes = [], i, g, m, t
    for (i = 0; i < cells.length; ++i) {
        if (cells[i] < 0) continue
        for (g = 0; g < colours.length && far(colours[g], cells[i]) > 6; ++g);
        if (g === colours.length) { colours.push(cells[i]); sizes.push(1) } else ++sizes[g]
    }
    for (i = 0; i < sizes.length; ++i) {
        m = i
        for (g = i + 1; g < sizes.length; ++g) if (sizes[g] > sizes[m]) m = g
        t = sizes[i]; sizes[i] = sizes[m]; sizes[m] = t; t = colours[i]; colours[i] = colours[m]; colours[m] = t
    }
    return { colours: colours, sizes: sizes }
}
// a narrow strip of icons at the very side of the window (WhatsApp: 64 px) is a part of its own, though the same width further in would not be. Its cells
function barOf(cells, c) {
    var n = cells.length, left = 0, right = 0
    while (left < n && cells[left] >= 0 && far(cells[left], c) <= 6) ++left
    while (right < n && cells[n - 1 - right] >= 0 && far(cells[n - 1 - right], c) <= 6) ++right
    return Math.max(left, right)
}
// a page with pictures along the edge: its own colour shows at both ends and between them. -1 = none, the edge is all picture
function pageOf(cells, all) {
    var n = cells.length, end = Math.ceil(n * 0.04), g, i, left, right
    for (g = 0; g < all.sizes.length && all.sizes[g] >= n * 0.08; ++g) {
        left = right = false
        for (i = 0; i < end; ++i) { if (cells[i] >= 0 && far(all.colours[g], cells[i]) <= 6) left = true; if (cells[n - 1 - i] >= 0 && far(all.colours[g], cells[n - 1 - i]) <= 6) right = true }
        if (left && right) return all.colours[g]
    }
    return -1
}
// [{ from, to, colour }] with places from 0 to 1, or [] when the edge is all picture or empty
function parts(data, w) {
    var cells = cellsOf(data, w), all = groupsOf(cells), real = [], sum = 0, i, g, k, x, s, n = cells.length
    for (i = 0; i < all.sizes.length; ++i) if (all.sizes[i] * CELL >= Math.max(SHORT, w * 0.04) || barOf(cells, all.colours[i]) * CELL >= SHORT) { real.push(all.colours[i]); sum += all.sizes[i] }
    if (!real.length || all.sizes[0] < n * 0.3 || sum < n * 0.6) { x = pageOf(cells, all); return x < 0 ? [] : [{ from: 0, to: 1, colour: colour(x) }] }
    // runs of cells: colour of the run and its first cell
    var hue = [], start = []
    for (i = 0; i < n; ++i) {
        if (cells[i] < 0) continue
        for (g = 0; g < real.length && far(real[g], cells[i]) > 6; ++g);
        if (g < real.length && hue[hue.length - 1] !== real[g]) { start.push(hue.length ? i : 0); hue.push(real[g]) }
    }
    while (hue.length > 1) {      // the shortest one goes into its longer neighbour until all are long enough
        start.push(n); s = 0
        for (i = 1; i < hue.length; ++i) if (start[i + 1] - start[i] < start[s + 1] - start[s]) s = i
        if ((start[s + 1] - start[s]) * CELL >= SHORT) { start.pop(); break }
        g = s > 0 ? start[s] - start[s - 1] : -1; k = s < hue.length - 1 ? start[s + 2] - start[s + 1] : -1
        hue[s] = g >= k ? hue[s - 1] : hue[s + 1]
        start.pop()
        for (i = hue.length - 1; i > 0; --i) if (hue[i] === hue[i - 1]) { hue.splice(i, 1); start.splice(i, 1) }
    }
    if (hue.length > MOST) return [{ from: 0, to: 1, colour: colour(real[0]) }]
    // the exact pixel between two parts
    var found = [], left = 0, right
    for (i = 0; i < hue.length; ++i) {
        right = w
        if (i + 1 < hue.length) {
            x = start[i + 1] * CELL
            for (k = 0; k < CELL && x > 0 && far(pixel(data, w + x - 1), hue[i + 1]) <= 6; ++k) --x
            if (k === 0) {           // the most frequent colour of the cell may begin inside it
                for (; k < CELL && x + k < w && far(pixel(data, w + x + k), hue[i + 1]) > 6; ++k);
                if (k < CELL && x + k < w) x += k
            }
            right = x
        }
        found.push({ from: left / w, to: right / w, colour: colour(hue[i]) }); left = right
    }
    return found
}
function longest(p) {        // one colour may stand in several parts
    var best = 0, most = 0, i, k, sum
    for (i = 0; i < p.length; ++i) { sum = 0; for (k = 0; k < p.length; ++k) if (Qt.colorEqual(p[k].colour, p[i].colour)) sum += p[k].to - p[k].from; if (sum > most) { most = sum; best = i } }
    return p[best].colour
}
function same(a, b) {
    if (a.length !== b.length) return false
    for (var i = 0; i < a.length; ++i) {
        var p = a[i].colour, q = b[i].colour
        if (Math.abs(a[i].from - b[i].from) > 0.004 || Math.max(Math.abs(p.r - q.r), Math.abs(p.g - q.g), Math.abs(p.b - q.b)) > 0.012) return false
    }
    return true
}
