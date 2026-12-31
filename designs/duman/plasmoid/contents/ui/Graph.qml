import QtQuick
import QtQuick.Shapes
// Smooth area graph of a history list; the newest value sits at the right edge.
Item {
    id: g
    property var values: []
    property color color: Style.text
    property real ceiling: 100
    property real stroke: 1.6
    property bool dot: false
    readonly property var points: {
        const v = [], a = values || []
        for (let i = 0; i < a.length; i++) if (Style.known(a[i])) v.push(Math.round(a[i]))
        const pad = stroke + (dot ? 3 : 0), w = width - pad, h = height - stroke * 2
        if (v.length < 2 || width <= 0) return []
        return v.map((y, i) => Qt.point(i / (v.length - 1) * w, stroke + h * (1 - Math.max(0, Math.min(1, y / ceiling)))))
    }
    readonly property string curve: {
        const p = points
        if (p.length < 2) return ""
        let s = "M" + p[0].x.toFixed(2) + " " + p[0].y.toFixed(2)
        for (let i = 1; i < p.length; i++) {
            const m = (p[i - 1].x + p[i].x) / 2
            s += "C" + m.toFixed(2) + " " + p[i - 1].y.toFixed(2) + " " + m.toFixed(2) + " " + p[i].y.toFixed(2) + " " + p[i].x.toFixed(2) + " " + p[i].y.toFixed(2)
        }
        return s
    }
    readonly property point last: points.length ? points[points.length - 1] : Qt.point(0, 0)
    Shape {
        anchors.fill: parent
        visible: g.points.length > 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "transparent"; strokeWidth: -1
            fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: g.height
                GradientStop { position: 0; color: Style.alpha(g.color, 0.34) }
                GradientStop { position: 1; color: Style.alpha(g.color, 0.02) } }
            PathSvg { path: g.curve ? g.curve + "L" + g.last.x + " " + g.height + "L0 " + g.height + "Z" : "" } }
        ShapePath { strokeColor: g.color; strokeWidth: g.stroke; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: g.curve } }
    }
    Rectangle { visible: g.points.length < 2; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1.5; radius: 1; color: Style.alpha(g.color, 0.4) }
    Rectangle { visible: g.dot && g.points.length > 1; width: 7; height: 7; radius: 3.5; color: g.color; x: g.last.x - 3.5; y: g.last.y - 3.5 }
}
