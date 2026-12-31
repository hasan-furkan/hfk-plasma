import QtQuick
// The one body every piece and panel is made of.
Rectangle {
    property bool lit: false
    radius: Style.unit / 2
    gradient: Gradient {
        GradientStop { position: 0; color: Style.top }
        GradientStop { position: 1; color: Style.base }
    }
    Rectangle { anchors.fill: parent; radius: parent.radius; color: "#ffffff"; opacity: parent.lit ? 0.045 : 0
        Behavior on opacity { NumberAnimation { duration: Style.quick } } }
    Rectangle { anchors.fill: parent; radius: parent.radius; color: "transparent"; border.width: 1; border.color: "#17ffffff" }
}
