import QtQuick
import "core" as Core
// Berrak's look for the components of core/ui and core/shell: white on dark glass, the cool accent only for what is on or in use.
Core.Look {
    font: Style.sans; titleFont: Style.sans; features: ({ "ss03": 1, "ss04": 1 })
    text: Style.text; soft: Style.soft; faint: Style.faint; accent: Style.accent; ink: Style.ink; alarm: Style.alarm
    well: Qt.rgba(1, 1, 1, 0.09); hover: Qt.rgba(1, 1, 1, 0.10); press: Qt.rgba(1, 1, 1, 0.17); chosen: Style.well; line: Style.line
    popup: "#161e27"; knob: Style.text; groove: Qt.rgba(1, 1, 1, 0.15)
    radius: 14; controlRadius: 13; popupRadius: 24; row: 42; control: 34; pad: 16
    titleSize: 18; textSize: Style.body; smallSize: Style.note; iconSize: 22
    fast: Style.fast; slow: Style.slow
    toastWidth: 380; toastMargin: 16; toastGap: 8; menuWidth: 264; menuRow: 36
}
