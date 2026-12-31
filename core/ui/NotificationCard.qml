import QtQuick
import QtQuick as QQ
import org.kde.kirigami as Kirigami
import "parts" as Parts
import "../i18n.js" as Lang
// One notification or file copy: program and time, title, text, picture, buttons, reply, progress. Used by the popups and by the history; no ground of its own.
Base {
    id: c
    required property var look
    required property var data
    required property var list          // the service's model this row is in
    required property int row
    required property var n             // the row's roles
    property bool popup: false
    property bool whole: false         // all of the text instead of six lines
    property bool replying: false
    property bool hovered: false
    property int pad: look.toastPad
    readonly property var service: data.notifications
    readonly property bool job: n.type === 2
    readonly property bool running: job && n.jobState !== 0
    readonly property bool paused: job && n.jobState === 2
    readonly property bool failed: job && !running && (n.jobError ?? 0) !== 0
    readonly property bool critical: !job && n.urgency === 4
    readonly property var details: n.jobDetails ?? null
    readonly property bool typing: replying && answer.text !== ""
    signal closing()                   // the popup plays its exit first; the history closes at once
    signal acted()

    function clean(html) { return String(html ?? "").replace(/<\?xml[^>]*\?>/g, "").replace(/<\/?html>/g, "").replace(/<img[^>]*>/gi, "").trim().replace(/\n/g, "<br>").replace(/(<br\s*\/?>\s*)+$/i, "") }
    readonly property string body: job ? jobText() : clean(n.body)
    readonly property url preview: { const u = (n.urls ?? []).map(String).find(u => /^file:.*\.(png|jpe?g|webp|gif|bmp)$/i.test(u)); return u ?? "" }
    readonly property date time: { const u = n.updated; return u && !isNaN(new Date(u).getTime()) ? u : n.created ?? new Date() }
    function ago() {
        const now = data.now, s = (now - time) / 1000
        if (s < 60) return Lang.t("now")
        if (s < 3600) return Lang.t("{n} min ago", { n: Math.floor(s / 60) })
        const day = Math.floor((new Date(now).setHours(0, 0, 0, 0) - new Date(time).setHours(0, 0, 0, 0)) / 86400000), clock = Lang.time(time)
        return day === 0 ? clock : day === 1 ? Lang.t("yesterday {time}", { time: clock }) : Lang.t("{date} {time}", { date: Lang.dayMonthShort(time), time: clock })
    }
    function jobText() {
        const j = details, out = []
        if (failed) return clean(n.body) || Lang.t("Could not finish")
        if (!running) return Lang.t("Finished")
        if (paused) out.push(Lang.t("Paused"))
        if (j?.totalFiles > 1) out.push(Lang.n(j.totalFiles, "{done} of {n} file", "{done} of {n} files", { done: j.processedFiles }))
        if (j?.totalBytes > 0) out.push(Lang.t("{done} of {all}", { done: Lang.size(j.processedBytes), all: Lang.size(j.totalBytes) }))
        if (!paused && j?.speed > 0) {
            const s = Math.round((j.totalBytes - j.processedBytes) / j.speed)
            out.push(Lang.t("{size}/s", { size: Lang.size(j.speed) }))
            if (j.totalBytes > 0) out.push(s >= 3600 ? Lang.t("{n} h left", { n: Math.round(s / 3600) }) : s >= 60 ? Lang.t("{n} min left", { n: Math.round(s / 60) }) : Lang.t("{n} s left", { n: s }))
        }
        return out.map(v => v.replace(/ /g, "\u00a0")).join(" · ") || Lang.t("Preparing")        // a line breaks between two facts, not inside one
    }
    readonly property string destination: { const u = decodeURIComponent(String(details?.destUrl ?? "")).replace(/^file:\/\//, "").replace(/\/$/, ""); return running && u ? u : "" }

    implicitWidth: look.toastWidth
    implicitHeight: column.implicitHeight + pad * 2
    Column {
        id: column
        x: c.pad; y: c.pad; width: c.width - c.pad * 2; spacing: c.look.gap
        // program and time
        Item {
            width: parent.width; height: Math.max(from.implicitHeight, shut.height)
            Kirigami.Icon { id: badge; source: c.n.applicationIconName || (c.job ? "document-save" : c.n.iconName) || "preferences-desktop-notification-bell"; width: c.look.smallSize + 5; height: width; anchors.verticalCenter: parent.verticalCenter }
            Parts.Txt { id: from; look: c.look; small: true; x: badge.width + c.look.gap; width: Math.min(implicitWidth, shut.x - x - when.implicitWidth - c.look.gap * 2); text: (c.critical ? Lang.t("Urgent") + " · " : "") + (c.n.applicationName || Lang.t("Notification")) + (c.n.originName ? " · " + c.n.originName : ""); color: c.critical ? c.look.alarm : c.look.soft; anchors.verticalCenter: parent.verticalCenter }
            Parts.Txt { id: when; look: c.look; small: true; color: c.look.faint; x: from.x + from.width + c.look.gap; text: c.ago(); anchors.verticalCenter: parent.verticalCenter }
            Parts.Button {
                id: shut
                look: c.look; quiet: true; icon: c.running ? "arrow-down-symbolic" : "window-close-symbolic"; label: c.running ? Lang.t("Hide") : Lang.t("Close")
                height: c.look.iconSize + 4; width: height; anchors { right: parent.right; rightMargin: -5; verticalCenter: parent.verticalCenter }
                visible: c.popup || !c.running
                opacity: c.popup || c.hovered || activeFocus ? 1 : 0
                onClicked: c.closing()
            }
        }
        // title and text, picture at the right
        Item {
            width: parent.width; height: Math.max(words.implicitHeight, face.visible ? face.height : 0)
            Column {
                id: words
                width: parent.width - (face.visible ? face.width + c.look.pad : 0); spacing: 3
                Parts.Txt { id: head; look: c.look; visible: text; width: parent.width; text: String(c.n.summary ?? ""); font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: c.whole ? 20 : 2; lineHeight: 1.08 }
                Parts.Txt { look: c.look; visible: c.destination; width: parent.width; small: true; text: Lang.t("To: {folder}", { folder: c.destination }); elide: Text.ElideMiddle }
                Flickable {     // six lines; the whole text scrolls when even that is too long
                    width: parent.width; visible: c.body !== ""; height: Math.min(text.implicitHeight, c.look.textSize * 24); contentHeight: text.implicitHeight; clip: contentHeight > height; interactive: contentHeight > height; boundsBehavior: Flickable.StopAtBounds
                    Text {
                        id: text
                        width: parent.width; text: c.body; textFormat: c.job ? Text.PlainText : Text.StyledText; wrapMode: Text.Wrap; elide: Text.ElideRight; maximumLineCount: c.whole ? 400 : 6; lineHeight: 1.15
                        color: c.failed ? c.look.alarm : c.look.soft; linkColor: c.look.accent; font { family: c.look.font; features: Object.assign({}, c.look.features, { "tnum": 1 }); pixelSize: c.job ? c.look.smallSize : c.look.textSize - 1 }
                        onLinkActivated: u => c.service.openUrl(u)
                        HoverHandler { enabled: text.hoveredLink !== ""; cursorShape: Qt.PointingHandCursor }
                    }
                }
            }
            Kirigami.Icon {
                id: face
                readonly property var pic: c.job ? null : c.n.image || (c.n.iconName && c.n.iconName !== badge.source ? c.n.iconName : null)
                visible: !!pic && !String(c.preview); source: pic ?? ""; width: c.look.pictureSize; height: width; anchors.right: parent.right; y: 2
            }
        }
        Parts.Button { look: c.look; quiet: true; visible: text.truncated || head.truncated || c.whole && !c.job; text: c.whole ? Lang.t("Less") : Lang.t("Show all"); implicitHeight: c.look.control - 6; x: -c.look.pad; onClicked: c.whole = !c.whole }
        // a screenshot or a photo
        Rectangle {
            visible: String(c.preview) !== "" && shotPic.status !== Image.Error; width: parent.width; height: Math.min(200, shotPic.implicitWidth > 0 ? width * shotPic.implicitHeight / shotPic.implicitWidth : 120); radius: c.look.radius; color: c.look.well; clip: true
            Image { id: shotPic; anchors.fill: parent; source: c.preview; sourceSize.width: 800; asynchronous: true; fillMode: Image.PreserveAspectFit }
        }
        // progress
        Row {
            visible: c.running; width: parent.width; spacing: c.look.gap
            Rectangle {
                width: parent.width - share.width - (stop.visible ? stop.width + parent.spacing : 0) - (hold.visible ? hold.width + parent.spacing : 0) - parent.spacing; height: c.look.grooveSize; radius: height / 2; color: c.look.groove; anchors.verticalCenter: parent.verticalCenter
                Rectangle { width: Math.max(height, parent.width * Math.min(100, c.n.percentage ?? 0) / 100); height: parent.height; radius: height / 2; color: c.paused ? c.look.soft : c.look.accent; Behavior on width { NumberAnimation { duration: c.look.slow } } }
            }
            Parts.Txt { id: share; look: c.look; small: true; text: Lang.percent(c.n.percentage ?? 0); width: c.look.smallSize * 2.8; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; font.features: { "tnum": 1 } }
            Parts.Button { id: hold; look: c.look; quiet: true; visible: !!c.n.suspendable; icon: c.paused ? "media-playback-start-symbolic" : "media-playback-pause-symbolic"; label: c.paused ? Lang.t("Resume") : Lang.t("Pause"); onClicked: c.paused ? c.service.resume(c.list, c.row) : c.service.pause(c.list, c.row) }
            Parts.Button { id: stop; look: c.look; quiet: true; visible: !!c.n.killable; icon: "dialog-cancel-symbolic"; label: Lang.c("job", "Cancel"); onClicked: c.service.cancel(c.list, c.row) }
        }
        // buttons
        Flow {
            width: parent.width; spacing: c.look.gap; visible: !c.replying && (buttons.count > 0 || !!c.n.hasReplyAction)
            Parts.Button { look: c.look; visible: !!c.n.hasReplyAction; text: c.n.replyActionLabel || Lang.t("Reply"); onClicked: { c.replying = true; answer.take() } }
            Repeater {
                id: buttons
                model: c.n.actionNames ?? []
                delegate: Parts.Button { required property string modelData; required property int index; look: c.look; text: String((c.n.actionLabels ?? [])[index] ?? ""); width: Math.min(implicitWidth, column.width); visible: text !== ""; onClicked: { c.service.act(c.list, c.row, modelData, !!c.n.resident); c.acted() } }
            }
        }
        Row {
            width: parent.width; spacing: c.look.gap; visible: c.replying
            Parts.Field { id: answer; look: c.look; width: parent.width - post.width - parent.spacing; placeholder: c.n.replyPlaceholderText || Lang.t("Your reply"); escapes: true; onCancelled: { clear(); c.replying = false } onAccepted: post.clicked() }
            Parts.Button { id: post; look: c.look; primary: true; text: c.n.replySubmitButtonText || Lang.t("Send"); enabled: answer.text.trim() !== ""; onClicked: if (enabled) { c.service.reply(c.list, c.row, answer.text, !!c.n.resident); c.replying = false } }
        }
    }
}
