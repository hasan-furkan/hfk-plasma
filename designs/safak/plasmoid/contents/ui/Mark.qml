import QtQuick
import QtQuick.Shapes
// The launcher mark: half a disc of light above two shortening lines.
Shape {
    id: m
    width: 28; height: 28
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: "transparent"; strokeWidth: -1
        fillGradient: LinearGradient { x1: 14; y1: 4; x2: 14; y2: 16
            GradientStop { position: 0; color: "#fbd9b8" } GradientStop { position: 1; color: "#e39d8b" } }
        PathSvg { path: "M4 15.500a10 10 0 0 1 20 0z" }
    }
    ShapePath { strokeColor: "transparent"; strokeWidth: -1; fillColor: "#b98389"; PathSvg { path: "M6.500 18h15a1 1 0 0 1 0 2h-15a1 1 0 0 1 0-2z" } }
    ShapePath { strokeColor: "transparent"; strokeWidth: -1; fillColor: "#6f7f9f"; PathSvg { path: "M10 22.500h8a1 1 0 0 1 0 2h-8a1 1 0 0 1 0-2z" } }
}
