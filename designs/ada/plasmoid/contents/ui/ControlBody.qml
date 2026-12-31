import QtQuick
// A component of core/ui above the strip. Its rows bring their own padding, so that icons and texts stand on the margin of the other panels.
FocusScope {
    id: b; focus: true
    property Component control
    property int above: 14
    property int foot: 8
    implicitHeight: loader.height + above + foot
    Loader { id: loader; focus: true; x: Style.pad - 12; y: b.above; width: b.width - 2 * x; sourceComponent: b.control }
}
