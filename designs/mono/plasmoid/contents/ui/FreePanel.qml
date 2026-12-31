import QtQuick
// A component of core/ui that brings its own title. A count, when there is one, stands above it as a figure.
FocusScope {
    focus: true
    id: p
    property int count: 0
    property bool counts: count > 0     // stays when a search finds nothing
    property string unit
    property Component control
    property real contentWidth: 372
    property int side: 14
    property bool plain: false          // a menu: narrow margins
    implicitWidth: contentWidth + 2 * (plain ? 8 : side); implicitHeight: loader.y + loader.height + (plain ? 8 : 16)
    Fig { visible: p.counts; x: 25; y: 28; size: 72; small: 20; value: String(p.count); post: p.unit }
    Loader { id: loader; focus: true; x: p.plain ? 8 : p.side; y: p.plain ? 8 : p.counts ? 92 : 14; width: p.contentWidth; sourceComponent: p.control }
}
