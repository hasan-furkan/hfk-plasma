import QtQuick
// Hover, press and open state on top of a lens.
Rectangle {
    id: s
    property bool open: false
    property bool hover: false
    property bool down: false
    color: down ? Qt.rgba(0, 0, 0, 0.16) : Qt.rgba(1, 1, 1, open ? 0.10 : hover ? 0.075 : 0)
    border.width: 1.5; border.color: Style.alpha(Style.accent, open ? 0.85 : 0)
    Behavior on color { ColorAnimation { duration: Style.fast } }
    Behavior on border.color { ColorAnimation { duration: Style.fast } }
}
