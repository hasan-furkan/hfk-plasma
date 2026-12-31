import QtQuick
// A component of core/ui under a low strip of sky, like the launcher's. It brings its own title, which stands in the strip; without one, `title` is written here.
FocusScope {
    focus: true
    id: p
    property string title
    property Component control
    property real contentWidth: 376
    property bool plain: false          // a menu: no sky, narrow margins
    property int side: plain ? 6 : 12
    implicitWidth: contentWidth + 2 * side; implicitHeight: loader.y + loader.height + (plain ? 6 : 14)
    Sky { visible: !p.plain; width: parent.width; height: 45; radius: 24; footRadius: 0; rim: false; high: "#192338"; low: "#101827"; value: 100; strength: 0.5; reach: 0.8 }
    Label { visible: p.title; x: 24; y: 6; height: 34; verticalAlignment: Text.AlignVCenter; text: p.title; font.pixelSize: 16 }
    Loader { id: loader; focus: true; x: p.side; y: p.plain ? 6 : p.title ? 54 : 6; width: p.contentWidth; sourceComponent: p.control }
}
