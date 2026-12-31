import QtQuick
import "core" as Core
// Duman's look for the components of core/ui and core/shell.
Core.Look {
    font: Style.sans; titleFont: Style.serif
    text: Style.text; soft: Style.soft; faint: Style.faint; accent: Style.accent; ink: Style.ink; alarm: Style.alarm
    well: Style.well; hover: Style.hover; line: Style.line; chosen: Style.well
    knob: "#f3efe6"
    radius: 14; controlRadius: 17; row: 42; pad: 12; titleSize: 20; popupRadius: 22
    fast: Style.fast; slow: Style.slow
}
