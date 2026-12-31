import QtQuick
import QtQuick.Shapes
// History as one white line with light falling from it.
Item {
    id: g
    property var values: []
    property real ceiling: 100
    property real floor: 0            // room under the zero line
    readonly property var points: {
        const v = (values || []).filter(x => Style.known(x))
        if (v.length < 2 || width <= 0) return []
        const h = height - 4 - floor
        return v.map((y, i) => Qt.point(i / (v.length - 1) * width, 2 + h * (1 - Math.max(0, Math.min(1, y / ceiling)))))
    }
    readonly property string curve: {
        const p = points
        if (!p.length) return ""
        let s = "M" + p[0].x.toFixed(1) + " " + p[0].y.toFixed(1)
        for (let i = 1; i < p.length; i++) {
            const m = ((p[i - 1].x + p[i].x) / 2).toFixed(1)
            s += "C" + m + " " + p[i - 1].y.toFixed(1) + " " + m + " " + p[i].y.toFixed(1) + " " + p[i].x.toFixed(1) + " " + p[i].y.toFixed(1)
        }
        return s
    }
    Shape {
        anchors.fill: parent; visible: g.curve !== ""
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "transparent"; strokeWidth: -1
            fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: g.height
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.26) }
                GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.0) } }
            PathSvg { path: g.curve ? g.curve + "L" + g.width + " " + g.height + "L0 " + g.height + "Z" : "" } }
        ShapePath { strokeColor: Style.text; strokeWidth: 2; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin
            PathSvg { path: g.curve } }
    }
}
