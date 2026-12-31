import QtQuick
import QtQuick as QQ
import org.kde.kirigami as Kirigami
// List row: icon, title, second line, anything at the right (default children). selected = the one in use.
Rectangle {
    id: r
    required property var look
    property var icon: ""               // icon name, or an icon object
    property string title: ""
    property string note: ""
    property string brief: ""           // the note when the whole one has no room, in place of cut words
    property bool whole: false          // a note that tells what to do: it takes more lines, never cut
    property color noteColor: look.soft
    property bool selected: false
    property bool busy: false           // a turning mark at the right
    property bool iconEnd: false        // the last thing at the right is a quiet icon button: its icon, not its edge, meets the margin
    property bool flat: false           // text only: no hover, no click, no keyboard stop
    default property alias trailing: right.data
    signal clicked()
    signal menu()                       // right click
    implicitWidth: 320; implicitHeight: note ? look.row + 8 + (second.lineCount > 1 ? second.implicitHeight - second.implicitHeight / second.lineCount : 0) : look.row
    radius: look.radius
    color: flat ? "transparent" : area.pressed ? look.press : area.containsMouse ? look.hover : selected ? look.chosen : "transparent"
    border.width: activeFocus && !flat ? 1 : 0; border.color: look.focus
    Behavior on color { ColorAnimation { duration: r.look.fast } }
    activeFocusOnTab: !flat
    Keys.onReturnPressed: if (!flat) clicked()
    Keys.onEnterPressed: if (!flat) clicked()
    Keys.onSpacePressed: if (!flat) clicked()
    Accessible.role: flat ? Accessible.StaticText : Accessible.Button; Accessible.name: title; Accessible.description: note
    Accessible.onPressAction: if (!flat) clicked()
    MouseArea {
        id: area
        anchors.fill: parent; enabled: !r.flat; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? r.menu() : r.clicked()
    }
    Kirigami.Icon { id: pic; visible: !!r.icon; source: r.icon; fallback: "application-x-executable"; width: r.look.iconSize; height: width; x: r.look.pad; anchors.verticalCenter: parent.verticalCenter; color: r.selected ? r.look.accent : r.look.text; isMask: String(r.icon).endsWith("-symbolic") }
    Column {
        anchors { left: parent.left; leftMargin: r.icon ? r.look.pad * 2 + r.look.iconSize : r.look.pad; right: right.left; rightMargin: r.look.gap; verticalCenter: parent.verticalCenter }
        Txt { look: r.look; width: parent.width; text: r.title; color: r.selected ? r.look.accent : r.look.text }
        Txt { id: second; look: r.look; width: parent.width; wrapMode: r.whole && (!r.brief || r.brief === r.note) ? Text.WordWrap : Text.NoWrap; maximumLineCount: 3; visible: text; text: r.brief && r.brief !== r.note ? r.note + "\u009c" + r.brief : r.note; small: true; color: r.noteColor }
    }
    QQ.Row {
        id: right
        anchors { right: parent.right; rightMargin: r.iconEnd ? r.look.pad - Math.round((r.look.control - r.look.iconSize * 0.82) / 2) : r.look.pad; verticalCenter: parent.verticalCenter } spacing: r.look.gap
        Busy { look: r.look; visible: r.busy; anchors.verticalCenter: parent.verticalCenter }
    }
}
