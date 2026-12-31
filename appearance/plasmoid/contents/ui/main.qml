import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "core" as Core
import "core/services" as Services
import "core/ui" as Ui
// The picker in a window: `plasmawindowed org.hfk.appearance`. A process of its own, so it works beside the stock bar and stays while Plasma restarts.
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    fullRepresentation: Rectangle {
        id: page
        Layout.minimumWidth: 880; Layout.minimumHeight: Math.ceil(control.implicitHeight) + 36
        color: Qt.alpha(look.popup, 1)
        // the look of the theme in use, from its installed dock; without one, KDE's own colours
        readonly property string current: service.current
        property var look: plain
        onCurrentChanged: dress()
        function dress() {
            const old = look
            look = plain
            if (old !== plain) old.destroy()
            if (!current) return
            const home = String(StandardPaths.writableLocation(StandardPaths.GenericDataLocation))
            const made = Qt.createComponent(home + "/plasma/plasmoids/org.hfk.dock." + current + "/contents/ui/Theme.qml")
            const l = made.status === Component.Ready ? made.createObject(page) : null
            if (l) look = l; else console.warn("no look for", current, made.errorString())
        }
        Core.Look {
            id: plain
            readonly property color ground: Kirigami.Theme.backgroundColor
            font: Kirigami.Theme.defaultFont.family
            text: Kirigami.Theme.textColor; soft: Qt.alpha(text, 0.75); faint: Qt.alpha(text, 0.6); accent: Kirigami.Theme.highlightColor; ink: Kirigami.Theme.highlightedTextColor; alarm: Kirigami.Theme.negativeTextColor
            well: Qt.alpha(text, 0.07); hover: Qt.alpha(text, 0.09); press: Qt.alpha(text, 0.15); line: Qt.alpha(text, 0.13); popup: ground; knob: text
            radius: 8; controlRadius: 5
        }
        Services.Appearance { id: service; window: true }
        Services.Choices { id: chosen }
        Ui.AppearanceControl {
            id: control
            focus: true; titled: false
            look: page.look; data: QtObject { readonly property var appearance: service; readonly property var choices: chosen }
            width: Math.min(1100, Math.max(856, parent.width - 24)); anchors.centerIn: parent
            maxHeight: Math.max(480, page.height - 24)
        }
    }
}
