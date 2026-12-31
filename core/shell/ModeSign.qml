import QtQuick
import QtQuick.Shapes
import "../i18n.js" as Lang
// Shuffle ("shuffle") or repeat ("repeat") beside the play keys. The state can be read without colour: off is thin and pale, on has a dot below, one track has a 1 inside.
// state "" = the player does not have it: then the sign is gone and takes no room.
Item {
    id: s
    property string kind: "shuffle"
    property string mode: ""                    // "", "off", "on" | "off", "all", "one"
    property color color: "#ffffff"             // on
    property color quiet: "#a0a0a0"             // off
    property color hover: "#22ffffff"
    property color ring: color
    property bool round: true                   // ends of the lines
    property real weight: 1.9
    readonly property bool on: mode !== "" && mode !== "off"
    readonly property color tint: on ? color : quiet
    signal clicked()
    visible: mode !== ""
    width: 32; height: 40
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: kind === "shuffle" ? (on ? Lang.t("Shuffle is on") : Lang.t("Shuffle is off")) : mode === "one" ? Lang.t("Repeating this track") : on ? Lang.t("Repeating all") : Lang.t("Repeat is off")
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    Rectangle { anchors.centerIn: parent; width: 32; height: 32; radius: s.round ? 16 : 9; color: m.containsMouse ? s.hover : "transparent"; border.width: s.activeFocus ? 2 : 0; border.color: s.ring }
    Shape {
        width: 24; height: 24; anchors.centerIn: parent; scale: (m.pressed ? 0.94 : 1) * 19 / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: s.tint; strokeWidth: s.on ? s.weight * 1.25 : s.weight; fillColor: "transparent"
            capStyle: s.round ? ShapePath.RoundCap : ShapePath.FlatCap; joinStyle: s.round ? ShapePath.RoundJoin : ShapePath.MiterJoin
            PathSvg { path: s.kind === "shuffle" ? "M2.500 7H6c2.200 0 3.400 1.100 4.400 2.800l2.700 4.400C14.100 15.900 15.300 17 17.500 17H21M2.500 17H6c2.200 0 3.400-1.100 4.400-2.800M13.100 9.800C14.100 8.100 15.300 7 17.500 7H21M18.300 4 21.300 7 18.300 10M18.300 14 21.300 17 18.300 20"
                : "M3.500 11.500V10A3.500 3.500 0 0 1 7 6.500H20M17.200 3.500 20.200 6.500 17.200 9.500M20.500 12.500V14A3.500 3.500 0 0 1 17 17.500H4M6.800 14.500 3.800 17.500 6.800 20.500" + (s.mode === "one" ? "M10.800 10.700 12.400 9.700V14.600" : "") }
        }
    }
    Rectangle { visible: s.on; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 5; width: 4; height: 4; radius: s.round ? 2 : 1; color: s.tint }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.clicked() }
}
