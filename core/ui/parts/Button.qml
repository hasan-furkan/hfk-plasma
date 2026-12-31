import QtQuick
import QtQuick as QQ
import org.kde.kirigami as Kirigami
// Button with a text, an icon or both. primary = the main action, danger = deletes something, quiet = no ground until hovered (icon buttons).
Rectangle {
    id: b
    required property var look
    property string text: ""
    property string icon: ""
    property string label: text         // for screen readers; give one to a button that has only an icon
    property string hint: ""           // said under the button while the pointer rests on it, for an icon that needs a word
    property bool primary: false
    property bool danger: false
    property bool quiet: false
    property bool checked: false        // icon in the accent colour
    readonly property color ink: primary ? look.ink : danger ? look.alarm : checked ? look.accent : look.text
    signal clicked()
    implicitHeight: look.control
    implicitWidth: text ? content.implicitWidth + look.pad * 2 : implicitHeight
    radius: look.controlRadius
    color: primary ? Qt.darker(look.accent, area.pressed ? 1.18 : area.containsMouse ? 1.08 : 1) : area.pressed ? look.press : area.containsMouse ? look.hover : quiet ? "transparent" : look.well
    border.width: activeFocus ? 1 : 0; border.color: primary ? look.knob : look.focus
    opacity: enabled ? 1 : look.dim
    Behavior on color { ColorAnimation { duration: b.look.fast } }
    activeFocusOnTab: true
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()
    Accessible.role: Accessible.Button; Accessible.name: label
    Accessible.onPressAction: clicked()
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
    Loader {
        active: b.hint !== "" && area.containsMouse; z: 10; anchors { top: parent.bottom; topMargin: 4; right: parent.right }
        sourceComponent: Rectangle {
            width: Math.ceil(says.implicitWidth) + 20; height: Math.ceil(says.implicitHeight) + 10; radius: Math.min(b.look.controlRadius, height / 2); color: b.look.popup; border { width: 1; color: b.look.line }
            opacity: 0; SequentialAnimation on opacity { PauseAnimation { duration: 400 } NumberAnimation { to: 1; duration: b.look.fast } }
            Txt { id: says; look: b.look; small: true; anchors.centerIn: parent; text: b.hint; color: b.look.text }
        }
    }
    QQ.Row {
        id: content
        anchors.centerIn: parent; spacing: b.look.gap
        Kirigami.Icon { visible: b.icon; source: b.icon; width: Math.round(b.look.iconSize * 0.82); height: width; anchors.verticalCenter: parent.verticalCenter; color: b.ink; isMask: b.icon.endsWith("-symbolic") }
        Txt { look: b.look; visible: b.text; text: b.text; color: b.ink; anchors.verticalCenter: parent.verticalCenter }
    }
}
