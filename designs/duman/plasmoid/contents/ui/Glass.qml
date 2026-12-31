import QtQuick
import QtQuick.Effects
// One floating piece of smoked glass: soft shadow, tinted body, rim that catches light from above.
Item {
    id: g
    property color tint: "white"
    property real strength: 0.10
    property real radius: height / 2
    property bool lit: false         // hovered
    property bool open: false        // its panel is open
    property bool pressed: false
    property real share: 0           // how much of it has gone into the common ground
    opacity: 1 - share; visible: opacity > 0
    RectangularShadow { anchors.fill: parent; offset.y: 3; radius: g.radius; blur: 14; color: Qt.rgba(0, 0, 0, 0.45) }
    Rectangle {   // rim
        anchors.fill: parent; radius: g.radius; antialiasing: true
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.tint("#62676d", Style.alpha(g.tint, g.open ? 0.55 : 0.22)) }
            GradientStop { position: 0.55; color: Qt.tint("#393d42", Style.alpha(g.tint, g.open ? 0.40 : 0.12)) }
            GradientStop { position: 1; color: Qt.tint("#2c3034", Style.alpha(g.tint, g.open ? 0.35 : 0.08)) }
        }
        opacity: 0.9 * (1 - g.share) * (1 - g.share)     // goes first: it would shine through the thinning body
    }
    Rectangle {   // body
        anchors.fill: parent; anchors.margins: 1; radius: g.radius - 1; antialiasing: true
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.tint("#2c3034", Style.alpha(g.tint, g.strength + (g.open ? 0.07 : 0))) }
            GradientStop { position: 1; color: Qt.tint("#1d2023", Style.alpha(g.tint, g.strength * 0.7 + (g.open ? 0.07 : 0))) }
        }
    }
    Rectangle {
        anchors.fill: parent; anchors.margins: 1; radius: g.radius - 1
        color: g.pressed ? "black" : "white"
        opacity: g.pressed ? 0.16 : g.lit ? 0.055 : 0
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
    }
}
