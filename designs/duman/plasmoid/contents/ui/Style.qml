pragma Singleton
import QtQuick
import "core/i18n.js" as Lang
// Colours, type and formatting of the Duman design.
QtObject {
    readonly property string sans: "IBM Plex Sans"
    readonly property string serif: "IBM Plex Serif"
    readonly property color text: "#eeebe4"
    readonly property color soft: "#b4b5b4"      // secondary text
    readonly property color faint: "#8b8e91"     // units, captions
    readonly property color ink: "#1b1712"       // on the accent
    readonly property color accent: "#e2a45c"
    readonly property color cpu: "#e0a06a"
    readonly property color gpu: "#79b8ad"
    readonly property color memory: "#a3bd86"
    readonly property color disk: "#8fb0cc"
    readonly property color sound: "#cdbf9f"
    readonly property color music: "#d29389"
    readonly property color alarm: "#e07a62"
    readonly property color line: Qt.rgba(1, 1, 1, 0.09)
    readonly property color well: Qt.rgba(1, 1, 1, 0.055)
    readonly property color hover: Qt.rgba(1, 1, 1, 0.08)
    readonly property int fast: 130
    readonly property int slow: 200
    function known(v) { return v !== undefined && v !== null && !isNaN(v) }
    function pct(v) { return Lang.percent(v) }
    function deg(v) { return known(v) ? Math.round(v) + "°" : "–" }
    function size(b) {
        if (!known(b)) return "–"
        const g = b / 1073741824
        return g >= 1000 ? Lang.number(g / 1024, 2) + " TB" : Lang.number(g, g >= 100 ? 0 : 1) + " GB"
    }
    function speed(b) { return Lang.speed(b) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
}
