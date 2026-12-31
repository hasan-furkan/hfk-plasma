import QtQuick
import "core" as Core
// Safak's look for the components of core/ui and core/shell.
Core.Look {
    font: Style.sans
    text: Style.text; soft: Style.soft; faint: Style.faint; accent: Style.peach; ink: Style.ink; alarm: Style.alarm
    well: Qt.rgba(0.78, 0.86, 1, 0.07); hover: Qt.rgba(0.78, 0.86, 1, 0.08); press: Qt.rgba(0.78, 0.86, 1, 0.14); chosen: Qt.rgba(0.96, 0.70, 0.58, 0.10)
    line: Style.line; groove: Qt.rgba(0.78, 0.86, 1, 0.15); popup: "#111a29"; knob: "#fff0e2"; shadow: Qt.rgba(0.01, 0.015, 0.04, 0.5)
    radius: 12; controlRadius: 12; popupRadius: 20; titleSize: 16; gap: 11
    fast: Style.fast; slow: Style.slow
}
