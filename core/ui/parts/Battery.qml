import QtQuick
import QtQuick.Shapes
// The sign of a battery: filled as far as it is charged, a bolt while it is on the mains. The number stands beside it, drawn by the theme.
Item {
    id: b
    property real level: NaN            // 0..100
    property bool charging: false
    property color color: "white"
    property real weight: 1.6
    implicitWidth: 24; implicitHeight: 13
    Rectangle { id: box; width: parent.width - 3; height: parent.height; radius: height * 0.3; color: "transparent"; border { width: b.weight; color: b.color } antialiasing: true
        Rectangle { visible: !b.charging; x: b.weight + 1.5; y: x; height: parent.height - 2 * y; width: Math.max(2, (parent.width - 2 * x) * Math.max(0, Math.min(100, b.level || 0)) / 100); radius: 1; color: b.color } }
    Rectangle { x: parent.width - 2; width: 2; height: Math.round(parent.height * 0.4); anchors.verticalCenter: parent.verticalCenter; radius: 1; color: b.color }
    Shape { visible: b.charging; width: 10; height: 10; x: (box.width - width) / 2; y: (b.height - height) / 2; preferredRendererType: Shape.CurveRenderer
        ShapePath { fillColor: b.color; strokeWidth: -1; PathSvg { path: "M5.9 0.6 L2 5.6 H4.7 L4.1 9.4 L8 4.4 H5.3 Z" } } }
}
