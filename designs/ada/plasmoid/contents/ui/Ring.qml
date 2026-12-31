import QtQuick
import QtQuick.Shapes
// A gauge from 12 o'clock. Whole percents only, so a sample that changes nothing costs no frame.
Item {
    id: r
    property real value: NaN
    property real weight: 3.5
    property color color: value >= 90 ? Style.alarm : Style.accent
    readonly property int whole: Style.known(value) ? Math.max(0, Math.min(100, Math.round(value))) : 0
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { fillColor: "transparent"; strokeColor: Style.track; strokeWidth: r.weight
            PathAngleArc { centerX: r.width / 2; centerY: r.height / 2; radiusX: (r.width - r.weight) / 2; radiusY: radiusX; startAngle: 0; sweepAngle: 360 } }
        ShapePath { fillColor: "transparent"; strokeColor: r.whole > 0 ? r.color : "transparent"; strokeWidth: r.weight; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: r.width / 2; centerY: r.height / 2; radiusX: (r.width - r.weight) / 2; radiusY: radiusX; startAngle: -90; sweepAngle: 3.6 * r.whole } }
    }
}
