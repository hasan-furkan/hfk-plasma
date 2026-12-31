import QtQuick
import QtQuick.Shapes
// The last minutes as one line over a fading area, from edge to edge of the panel.
Item {
    id: g
    property var values: []
    readonly property var clean: (values || []).filter(v => Style.known(v))
    readonly property real peak: clean.length ? Math.max(...clean) : NaN
    readonly property real roof: Math.max(20, peak || 0)
    readonly property var line: clean.map((v, i) => Qt.point(width * i / Math.max(1, clean.length - 1), 2 + (height - 4) * (1 - v / roof)))
    clip: true
    Shape {
        anchors.fill: parent; visible: g.clean.length > 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: -1
            fillGradient: LinearGradient { y1: 0; y2: g.height; GradientStop { position: 0; color: Style.alpha(Style.accent, 0.34) } GradientStop { position: 1; color: Style.alpha(Style.accent, 0.02) } }
            PathPolyline { path: g.line.length > 1 ? [Qt.point(0, g.height), ...g.line, Qt.point(g.width, g.height), Qt.point(0, g.height)] : [] } }
        ShapePath { strokeWidth: 2; strokeColor: Style.accent; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathPolyline { path: g.line } }
    }
}
