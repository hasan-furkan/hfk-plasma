pragma Singleton
import QtQuick
import "core/i18n.js" as Lang
// Colours, type and formatting of the Berrak design. White on clear glass; the accent marks what is active and nothing else.
QtObject {
    readonly property string sans: "Space Grotesk"
    readonly property color text: "#f6f9fc"
    readonly property color soft: "#c9d2dc"      // secondary text
    readonly property color faint: "#b5c0cb"     // readable over the brightest part of the glass; units, inactive days
    readonly property color accent: "#86d0ff"
    readonly property color ink: "#07131d"       // on white and on the accent
    readonly property color alarm: "#ff9d8a"
    readonly property color line: Qt.rgba(1, 1, 1, 0.12)
    readonly property color well: Qt.rgba(1, 1, 1, 0.08)
    // type: five sizes
    readonly property var cut: ({ "ss03": 1, "ss04": 1 })     // plain y and B
    readonly property int small: 12
    readonly property int note: 13
    readonly property int body: 15
    readonly property int figure: 18
    readonly property int hero: 60
    readonly property int fast: 130
    readonly property int slow: 200
    function known(v) { return v !== undefined && v !== null && !isNaN(v) }
    function num(v) { return known(v) ? String(Math.round(v)) : "–" }
    function pct(v) { return Lang.percent(v) }
    function deg(v) { return known(v) ? Math.round(v) + " °C" : "" }
    function size(b) {      // ["813", "GB"]
        if (!known(b) || b < 0) return ["–", ""]
        if (b === 0) return ["0", "GB"]
        const g = b / 1073741824
        return g >= 1000 ? [Lang.number(g / 1024, 2), "TB"] : [Lang.number(g, g >= 100 ? 0 : 1), "GB"]
    }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
}
