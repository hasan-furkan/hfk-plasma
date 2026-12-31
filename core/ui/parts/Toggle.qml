import QtQuick
// On/off switch. It never changes itself: on `toggled(wanted)` whoever uses it sets the real thing and `checked` follows.
Rectangle {
    id: t
    required property var look
    property bool checked: false
    property string label: ""           // for screen readers
    signal toggled(bool wanted)
    implicitWidth: Math.round(implicitHeight * 1.8); implicitHeight: look.iconSize
    radius: height / 2
    color: checked ? look.accent : look.groove
    opacity: enabled ? 1 : look.dim
    Behavior on color { ColorAnimation { duration: t.look.fast } }
    activeFocusOnTab: true
    Keys.onReturnPressed: toggled(!checked)
    Keys.onEnterPressed: toggled(!checked)
    Keys.onSpacePressed: toggled(!checked)
    Accessible.role: Accessible.CheckBox; Accessible.name: label; Accessible.checked: checked
    Accessible.onPressAction: toggled(!checked)
    Rectangle { visible: t.activeFocus; anchors { fill: parent; margins: -3 } radius: height / 2; color: "transparent"; border { width: 1; color: t.look.focus } }
    Rectangle {
        width: t.height - 6; height: width; radius: width / 2; y: 3; x: t.checked ? t.width - width - 3 : 3
        color: t.checked ? t.look.ink : t.look.knob
        scale: area.pressed ? 0.86 : 1
        Behavior on x { NumberAnimation { duration: t.look.fast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: t.look.fast } }
    }
    MouseArea { id: area; anchors { fill: parent; margins: -6 } cursorShape: Qt.PointingHandCursor; onClicked: t.toggled(!t.checked) }
}
