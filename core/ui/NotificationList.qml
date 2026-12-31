import QtQuick
import QtQuick as QQ
import "parts" as Parts
import "../i18n.js" as Lang
// History by program, do not disturb, sound. Contents of a panel.
Base {
    id: l
    required property var look
    required property var data
    property int maxHeight: 560
    readonly property var service: data.notifications
    property bool choosing: false       // the lengths of do not disturb
    property bool tuning: false         // sound settings
    implicitWidth: 380; implicitHeight: column.implicitHeight
    onVisibleChanged: if (!visible) { choosing = tuning = false; service?.markRead() }
    Component.onDestruction: service?.markRead()
    function quietText() {
        const s = service
        if (!s?.quiet) return Lang.t("Off")
        if (s.byProgram) return s.byProgramName ? Lang.t("{program} asked for it", { program: s.byProgramName }) : Lang.t("A program asked for it")
        return s.quietOpenEnded ? Lang.t("Until you turn it off") : new Date(s.until).toDateString() === new Date(data.now).toDateString() ? Lang.t("Until {time}", { time: Lang.time(s.until) }) : Lang.t("Until {time} tomorrow", { time: Lang.time(s.until) })
    }
    Column {
        id: column
        width: parent.width; spacing: l.look.gap
        Item {
            width: parent.width; height: l.look.control; z: 1       // the word under the sound button lies over the next row
            Text { text: Lang.t("Notifications"); x: l.look.pad; anchors.verticalCenter: parent.verticalCenter; color: l.look.text; font { family: l.look.titleFont; features: l.look.features; pixelSize: l.look.titleSize } }
            QQ.Row {
                anchors { right: parent.right; rightMargin: l.look.pad / 2 } spacing: 2
                Parts.Button { look: l.look; quiet: true; icon: l.service?.soundOn ? "audio-volume-medium-symbolic" : "audio-volume-muted-symbolic"; label: l.service?.soundOn ? Lang.t("Notification sound is on") : Lang.t("Notification sound is off"); hint: label; checked: l.tuning; onClicked: { l.tuning = !l.tuning; l.choosing = false } }
                Parts.Button { look: l.look; quiet: true; text: Lang.t("Clear"); visible: (l.service?.count ?? 0) > 0; onClicked: l.service.clear() }
            }
        }
        Column {
            width: parent.width; visible: l.tuning; spacing: l.look.gap
            Parts.Row { look: l.look; width: parent.width; flat: true; title: Lang.t("Notification sound"); Parts.Toggle { look: l.look; label: Lang.t("Notification sound"); checked: l.service?.soundOn ?? false; onToggled: on => { l.service.soundOn = on; if (on) l.service.testSound() } } }
            Item { width: parent.width; height: l.look.control; enabled: l.service?.soundOn ?? false
                Parts.Slider { look: l.look; x: l.look.pad; width: parent.width - x * 2; anchors.verticalCenter: parent.verticalCenter; value: l.service?.soundVolume ?? 0; muted: !parent.enabled; onMoved: v => { l.service.soundVolume = Math.round(v); hear.restart() } } }
            Timer { id: hear; interval: 250; onTriggered: l.service.testSound() }
        }
        Parts.Row {
            look: l.look; width: parent.width; icon: l.service?.quiet ? "notifications-disabled-symbolic" : "notifications-symbolic"; title: Lang.t("Do not disturb"); note: l.quietText()
            onClicked: { l.choosing = !l.choosing; l.tuning = false }
            Parts.Toggle { look: l.look; label: Lang.t("Do not disturb"); checked: l.service?.quiet ?? false; anchors.verticalCenter: parent.verticalCenter; onToggled: on => { l.choosing = on; l.service.setQuiet(on ? -1 : 0) } }
        }
        Flow {
            visible: l.choosing; x: l.look.pad; width: parent.width - x * 2; spacing: l.look.gap
            Repeater {
                model: [[Lang.t("30 minutes"), 30], [Lang.t("1 hour"), 60], [Lang.t("4 hours"), 240], [Lang.t("Until morning"), -2], [Lang.t("Until I turn it off"), -1]]
                delegate: Parts.Button { required property var modelData; look: l.look; text: modelData[0]; onClicked: { if (modelData[1] === -2) l.service.setQuietUntilMorning(); else l.service.setQuiet(modelData[1]); l.choosing = false } }
            }
        }
        Rectangle { width: parent.width - l.look.pad * 2; x: l.look.pad; height: 1; color: l.look.line }
        Column {
            visible: !l.service || !l.service.valid || l.service.count === 0; width: parent.width; topPadding: 26; bottomPadding: 30; spacing: 4
            Parts.Txt { look: l.look; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: !l.service || !l.service.valid ? Lang.t("Notifications not available") : Lang.t("No new notifications") }
            Parts.Txt { look: l.look; small: true; width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: text; text: l.service?.valid === false ? (l.service.otherServer ? Lang.t("{program} has taken over the notifications", { program: l.service.otherServer }) : Lang.t("The notification server is not running")) : "" }
        }
        ListView {
            id: rows
            readonly property int room: l.maxHeight - y
            width: parent.width; height: Math.min(contentHeight, Math.max(120, room)); visible: count > 0; clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 400
            model: l.visible ? l.service?.history ?? null : null
            delegate: Item {
                id: slot
                required property var model
                required property int index
                readonly property var n: model.modelData ?? model
                readonly property bool head: !!n.isGroup
                width: ListView.view.width; height: head ? title.height + 4 : body.implicitHeight + (n.isInGroup ? 0 : 0) + (more.visible ? more.height : 0)
                HoverHandler { id: over }
                Item {
                    id: title
                    visible: slot.head; width: parent.width; height: l.look.row
                    Parts.Row { anchors.fill: parent; look: l.look; icon: slot.n.applicationIconName || slot.n.iconName || "preferences-desktop-notification-bell"; title: slot.n.applicationName || Lang.t("Notification")
                        onClicked: l.service.expand(l.service.history, slot.index, !slot.n.isGroupExpanded)
                        Parts.Txt { look: l.look; small: true; text: Lang.n(slot.n.groupChildrenCount ?? 0, "{n} notification", "{n} notifications"); anchors.verticalCenter: parent.verticalCenter }
                        Parts.Button { look: l.look; quiet: true; icon: "window-close-symbolic"; label: Lang.t("Delete this program's notifications"); anchors.verticalCenter: parent.verticalCenter; onClicked: l.service.closeGroup(l.service.history, slot.index) } }
                }
                Rectangle {
                    visible: !slot.head; anchors { fill: body } radius: l.look.radius; color: tap.pressed ? l.look.press : over.hovered ? l.look.well : "transparent"
                    TapHandler { id: tap; enabled: !body.replying && !body.running; onTapped: l.service.open(l.service.history, slot.index, slot.n) }
                }
                NotificationCard { id: body; visible: !slot.head; width: parent.width - (slot.n.isInGroup ? l.look.pad : 0); x: slot.n.isInGroup ? l.look.pad : 0; look: l.look; data: l.data; list: l.service?.history ?? null; row: slot.index; n: slot.n; pad: l.look.pad; hovered: over.hovered
                    onClosing: l.service.dismissOrClose(l.service.history, slot.index, slot.n) }
                // under the last shown row of a program that has more
                Parts.Button {
                    id: more
                    readonly property int all: slot.n.groupChildrenCount ?? 0
                    readonly property int seen: slot.n.expandedGroupChildrenCount ?? 0
                    visible: !slot.head && !!slot.n.isInGroup && all > 2 && rows.isLast(slot.index)
                    look: l.look; quiet: true; x: l.look.pad; anchors.top: body.bottom; text: slot.n.isGroupExpanded ? Lang.t("Show less") : Lang.n(all - Math.max(2, seen), "{n} more notification", "{n} more notifications")
                    onClicked: l.service.expand(l.service.history, slot.index, !slot.n.isGroupExpanded)
                }
            }
            function isLast(i) { const next = itemAtIndex(i + 1); return i === count - 1 || !!next && !next.n.isInGroup }
            Rectangle { visible: rows.contentHeight > rows.height; anchors.right: parent.right; width: l.look.scrollWidth; radius: width / 2; color: l.look.press; height: Math.max(24, rows.height * rows.visibleArea.heightRatio); y: rows.visibleArea.yPosition * rows.height }
        }
    }
}
