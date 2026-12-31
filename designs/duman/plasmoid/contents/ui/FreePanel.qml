import QtQuick
// For a component of core/ui that brings its own title: only the margins of Duman's panels.
FocusScope {
    id: p
    property Component control
    property real contentWidth: 360
    property int side: 12
    property int above: 14
    property int below: 14
    implicitWidth: contentWidth + 2 * side; implicitHeight: loader.height + above + below
    Loader { id: loader; focus: true; x: p.side; y: p.above; width: p.contentWidth; sourceComponent: p.control }
}
