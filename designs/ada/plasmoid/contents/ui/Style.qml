pragma Singleton
import QtQuick
import "core/i18n.js" as Lang
// Colours, type, sizes and shared formatting of the design.
QtObject {
    readonly property color accent: "#ffa733"
    readonly property color alarm: "#ff5a4d"
    readonly property color ink: "#1d1509"            // on the accent
    readonly property color text: "#f2f1ef"
    readonly property color soft: "#a9a9ac"
    readonly property color faint: "#818186"
    readonly property color top: "#27282b"            // surface, from its upper edge down
    readonly property color base: "#1c1d1f"
    readonly property color track: "#3a3b3f"          // the empty part of a gauge
    readonly property color hair: "#303135"
    readonly property color hover: "#14ffffff"
    readonly property string sans: "Ubuntu Sans"
    readonly property string figure: "Ubuntu Sans"
    readonly property int unit: 48                    // height of the dock pieces; its half is every outer radius
    readonly property int gap: 8
    readonly property int pad: 24
    readonly property int move: 200                   // pieces changing shape
    readonly property int quick: 130                  // colours, presses
    function known(v) { return typeof v === "number" && isFinite(v) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function pct(v) { return Lang.percent(v) }
    function deg(v) { return known(v) ? Math.round(v) + " °C" : "" }
    function gb(v) { return known(v) ? v / 1073741824 : NaN }
    function num(v, digits) { return Lang.number(v, digits) }
    function big(bytes) { const g = gb(bytes); return !known(g) || g < 0 ? ["–", ""] : g >= 1000 ? [num(g / 1024, 1), "TB"] : [num(g, 0), "GB"] }
    function speed(b) { return Lang.speed(b) }
}
