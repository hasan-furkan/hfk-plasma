import QtQuick
import QtQuick.Shapes
// Small turning ring: something is on its way. Turns only while visible.
Item {
    id: b
    required property var look
    implicitWidth: look.textSize + 1; implicitHeight: implicitWidth
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: b.look.accent; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: b.width / 2; centerY: b.height / 2; radiusX: b.width / 2 - 1; radiusY: radiusX; startAngle: 0; sweepAngle: 270 }
        }
        RotationAnimator on rotation { from: 0; to: 360; duration: 900; loops: Animation.Infinite; running: b.visible }
    }
}
