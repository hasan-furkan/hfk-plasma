import QtQuick
import QtQuick.Shapes
Item {
    id: r
    property real value: 0           // 0..100, NaN = unknown
    property color color: Style.text
    property real thickness: 3
    property bool animated: false    // only in panels: in the dock a new value costs one frame, not a dozen
    readonly property real rad: (width - thickness) / 2
    property real shown: Style.known(value) ? Math.max(0, Math.min(100, Math.round(value))) : 0   // whole steps, so that noise does not redraw the dock
    Behavior on shown { enabled: r.animated; NumberAnimation { duration: Style.slow; easing.type: Easing.OutCubic } }
    Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.width: r.thickness; border.color: Qt.rgba(1, 1, 1, 0.13) }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: r.shown > 0.5 ? r.color : "transparent"; strokeWidth: r.thickness; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: r.width / 2; centerY: r.height / 2; radiusX: r.rad; radiusY: r.rad; startAngle: -90; sweepAngle: r.shown * 3.6 } }
    }
}
