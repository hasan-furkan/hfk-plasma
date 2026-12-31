import QtQuick
import "core" as Core
// Ada's look for the components of core/ui and core/shell: graphite, one amber, everything round.
Core.Look {
    font: Style.sans; titleFont: Style.sans; weight: Font.Medium
    text: Style.text; soft: Style.soft; faint: Style.faint; accent: Style.accent; ink: Style.ink; alarm: Style.alarm
    well: "#2f3034"; hover: "#313236"; press: "#3d3e43"; chosen: "#2b2c30"; line: "#303135"
    popup: "#202124"; knob: Style.text; groove: Style.track
    radius: 20; controlRadius: 17; popupRadius: 24; row: 40; control: 34; pad: 12
    grooveSize: 8; knobSize: 20
    titleSize: 21; textSize: 15; smallSize: 13; iconSize: 22
    fast: Style.quick; slow: Style.move
    toastWidth: 360; toastMargin: 20; toastGap: Style.gap; menuWidth: 256; menuRow: 36
}
