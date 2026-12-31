import QtQuick
// For a component of core/ui that brings its own title: only the margins of Berrak's panels.
FocusScope {
    id: p; focus: true
    property Component control
    property real contentWidth: 356
    property int side: 12
    property int above: 16
    property int below: 18
    implicitWidth: contentWidth + 2 * side; implicitHeight: loader.height + above + below
    Loader { id: loader; focus: true; x: p.side; y: p.above; width: p.contentWidth; sourceComponent: p.control }
}
