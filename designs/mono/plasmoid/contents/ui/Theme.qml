import QtQuick
import "core" as Core
// Mono's look for the components of core/ui and core/shell. White is what is on; the vermilion stays with "now", so only `hot` components get it: marks, popups, progress.
Core.Look {
    property bool hot: false
    font: Style.face
    text: Style.text; soft: Style.soft; faint: Style.faint; accent: hot ? Style.accent : Style.text; ink: Style.ink; alarm: "#ff6a4d"
    well: Style.raised; hover: Style.raised; press: Style.lifted; chosen: Style.raised; line: "#26292b"; groove: Style.empty; popup: Style.ground; knob: Style.text
    focus: Style.soft
    radius: 14; controlRadius: 17; popupRadius: 24; titleSize: 16; grooveSize: 14; knobSize: 14     // a thick bar, like the volume
    fast: Style.fast; slow: Style.slow
}
