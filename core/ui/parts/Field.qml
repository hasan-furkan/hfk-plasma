import QtQuick
import org.kde.kirigami as Kirigami
import "../../i18n.js" as Lang
// One-line text field. password: dots, with an eye to show the text. Enter = accepted, Escape = cancelled (only when `escapes`; otherwise Escape goes on to the panel).
Rectangle {
    id: f
    required property var look
    property alias text: input.text
    property alias input: input
    property string placeholder: ""
    property string icon: ""
    property bool password: false
    property bool shown: false          // password in plain letters
    property bool wrong: false          // red border
    property bool escapes: false
    signal accepted()
    signal cancelled()
    function take() { input.forceActiveFocus(Qt.TabFocusReason) }
    function clear() { input.clear(); shown = false }
    implicitWidth: 240; implicitHeight: look.control
    radius: look.controlRadius
    color: look.well
    border.width: 1; border.color: wrong ? look.alarm : input.activeFocus ? look.focus : look.line
    opacity: enabled ? 1 : look.dim
    Behavior on border.color { ColorAnimation { duration: f.look.fast } }
    Kirigami.Icon { id: pic; visible: f.icon; source: f.icon; width: Math.round(f.look.iconSize * 0.82); height: width; x: f.look.pad; anchors.verticalCenter: parent.verticalCenter; color: f.look.soft; isMask: true }
    TextInput {
        id: input
        anchors { left: parent.left; leftMargin: f.icon ? f.look.pad * 1.7 + pic.width : f.look.pad; right: eye.visible ? eye.left : parent.right; rightMargin: eye.visible ? 4 : f.look.pad; verticalCenter: parent.verticalCenter }
        color: f.look.text; selectionColor: f.look.accent; selectedTextColor: f.look.ink
        font.family: f.look.font; font.weight: f.look.weight; font.features: f.look.features; font.pixelSize: f.look.textSize
        clip: true; selectByMouse: true; activeFocusOnTab: true
        echoMode: f.password && !f.shown ? TextInput.Password : TextInput.Normal
        inputMethodHints: f.password ? Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase : Qt.ImhNone
        Accessible.role: Accessible.EditableText; Accessible.name: f.placeholder; Accessible.passwordEdit: f.password
        onAccepted: f.accepted()
        Keys.onEscapePressed: e => { if (f.escapes) f.cancelled(); else e.accepted = false }
        Txt { look: f.look; anchors.fill: parent; visible: !input.text && !input.preeditText; text: f.placeholder; color: f.look.faint }
        HoverHandler { cursorShape: Qt.IBeamCursor }
    }
    Button { id: eye; look: f.look; visible: f.password; quiet: true; implicitHeight: f.height - 6; anchors { right: parent.right; rightMargin: 3; verticalCenter: parent.verticalCenter } icon: f.shown ? "view-hidden-symbolic" : "view-visible-symbolic"; label: f.shown ? Lang.t("Hide the password") : Lang.t("Show the password"); onClicked: f.shown = !f.shown }
}
