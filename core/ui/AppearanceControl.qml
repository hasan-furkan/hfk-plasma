import QtQuick
import org.kde.kirigami as Kirigami
import "parts" as Parts
import "appearance.js" as T
// The picker "Appearance": the theme in use large, the others beside it, one click changes. Below, apart from them, the way back to the old desktop.
// In a panel of the dock, or in the window of appearance/plasmoid. Width from outside, 640 and more; for the whole row of five 780 to 900 is best.
Base {
    id: c
    required property var look
    required property var data
    property int maxHeight: 700
    property bool titled: true                  // false in a window, which has the title in its frame
    readonly property var service: data.appearance
    readonly property bool busy: service?.busy ?? false
    readonly property bool wrong: !busy && ["failed", "partly", "unread"].includes(service?.state ?? "")
    property bool sure: false                   // asks before it goes back
    readonly property string goal: busy ? service.target : ""
    function say(key, values) { return T.say(key, values) }
    readonly property var all: service?.themes ?? []
    readonly property var first: all.find(t => t.id === service.current) ?? all[0] ?? null
    readonly property var others: all.filter(t => t !== first)

    implicitWidth: 840; implicitHeight: column.implicitHeight
    Binding { target: c.service; property: "wanted"; value: c.visible; when: c.service !== null }
    Component.onDestruction: if (service) service.wanted = false
    Component.onCompleted: forceActiveFocus()
    onBusyChanged: if (busy) sure = false
    function put(id) { if (busy) return; sure = false; if (id !== service.current || wrong) service.put(id) }
    function outcome(more) {
        const s = service, back = s.target === "restore", kind = s.state === "unread" ? "unread" : back ? "backFailed" : s.state
        const steps = s.failed.map(f => T.step(f)).join(", ")
        return say(more ? kind + (steps ? "More" : "Plain") : kind, { theme: all.find(t => t.id === s.target)?.name ?? s.target, steps: steps })
    }

    // two small pictures with their names are exactly as high as the large one with its name
    readonly property int space: 14
    readonly property int caption: look.control + 4
    readonly property int small: Math.floor((width - 2 * look.pad - 2 * space - (caption + space) / 0.625) / 4)
    readonly property int large: width - 2 * look.pad - 2 * space - 2 * small

    Keys.onPressed: e => {
        if (e.key === Qt.Key_Escape && sure) { sure = false; forceActiveFocus(); e.accepted = true; return }
        const list = [large_, ...Array.from({ length: rest.count }, (x, i) => rest.itemAt(i))].filter(i => i && i.visible), at = list.findIndex(i => i.activeFocus)
        const by = { [Qt.Key_Right]: 1, [Qt.Key_Left]: -1, [Qt.Key_Down]: at > 0 ? 2 : 1, [Qt.Key_Up]: at > 2 ? -2 : -1 }[e.key]
        if (!by || !list.length) return
        list[Math.max(0, Math.min(list.length - 1, at < 0 ? 0 : at + by))].forceActiveFocus(Qt.TabFocusReason); e.accepted = true
    }

    component Card: Item {
        id: k
        property var theme: null
        property bool big: false
        readonly property bool used: !!theme && theme.id === c.service?.current
        readonly property bool coming: !!theme && c.goal === theme.id
        readonly property bool lit: !c.busy && !used && (area.containsMouse || activeFocus)
        height: width * 0.625 + c.caption
        activeFocusOnTab: true
        Keys.onReturnPressed: c.put(theme.id)
        Keys.onEnterPressed: c.put(theme.id)
        Keys.onSpacePressed: c.put(theme.id)
        Accessible.role: Accessible.RadioButton; Accessible.name: theme?.name ?? ""; Accessible.checked: used
        Accessible.onPressAction: c.put(theme.id)
        opacity: c.busy && !coming ? 0.45 : 1
        Behavior on opacity { NumberAnimation { duration: c.look.slow } }
        Kirigami.ShadowedImage {
            id: picture
            width: parent.width; height: Math.round(width * 0.625)
            radius: Math.min(c.look.radius, k.big ? 18 : 14); color: c.look.well
            source: k.theme?.picture ? "file://" + k.theme.picture : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true
            sourceSize: Qt.size(960, 600)
            scale: area.pressed && !k.used && !c.busy ? 0.985 : 1
            Behavior on scale { NumberAnimation { duration: c.look.fast } }
            Rectangle { anchors.fill: parent; radius: parent.radius; color: k.coming ? Qt.rgba(0, 0, 0, 0.55) : "transparent"; border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.12)
                Behavior on color { ColorAnimation { duration: c.look.slow } }
                Parts.Busy { look: c.look; visible: k.coming; anchors.centerIn: parent; width: k.big ? 34 : 26; height: width }
            }
            Rectangle {      // ring, a little outside the picture
                anchors { fill: parent; margins: -4 } radius: parent.radius + 4; color: "transparent"; border.width: 2
                border.color: k.used || k.coming ? c.look.accent : k.activeFocus ? c.look.focus : c.look.soft
                opacity: k.used || k.coming ? 1 : k.lit ? 0.7 : 0
                Behavior on opacity { NumberAnimation { duration: c.look.fast } }
            }
        }
        Item {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: c.caption - 4
            Parts.Txt { id: name; look: c.look; text: k.theme?.name ?? ""; color: k.used || k.lit || k.coming ? c.look.text : c.look.soft; font.weight: k.used ? Font.DemiBold : c.look.weight; anchors { left: parent.left; leftMargin: 2; verticalCenter: parent.verticalCenter } }
            Row {
                visible: k.used; spacing: 5; anchors { right: parent.right; rightMargin: 2; verticalCenter: parent.verticalCenter }
                Kirigami.Icon { width: 16; height: 16; source: "checkmark-symbolic"; isMask: true; color: c.look.accent; anchors.verticalCenter: parent.verticalCenter }
                Parts.Txt { look: c.look; small: true; visible: k.big; text: c.say("inUse"); anchors.verticalCenter: parent.verticalCenter }
            }
            Parts.Txt { look: c.look; small: true; text: c.say("use"); color: c.look.accent; opacity: k.lit ? 1 : 0; anchors { right: parent.right; rightMargin: 2; verticalCenter: parent.verticalCenter } Behavior on opacity { NumberAnimation { duration: c.look.fast } } }
        }
        MouseArea { id: area; anchors.fill: parent; enabled: !c.busy; hoverEnabled: true; cursorShape: k.used ? Qt.ArrowCursor : Qt.PointingHandCursor; onClicked: c.put(k.theme.id) }
    }

    Column {
        id: column
        width: parent.width; spacing: c.look.gap
        Text { visible: c.titled; text: c.say("title"); x: c.look.pad; height: c.look.control; verticalAlignment: Text.AlignVCenter; color: c.look.text; font { family: c.look.titleFont; features: c.look.features; pixelSize: c.look.titleSize }
            Accessible.role: Accessible.Heading; Accessible.name: text }
        Column {
            visible: (c.service?.known ?? true) && !c.first; width: parent.width; spacing: 4; topPadding: 60; bottomPadding: 60
            Parts.Txt { look: c.look; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: c.say(!c.service || c.service.broken ? "broken" : "none") }
            Parts.Txt { look: c.look; small: true; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: c.say("brokenMore") }
        }
        Parts.Scroll {
            look: c.look; visible: !!c.first; x: c.look.pad - 4; width: parent.width - 2 * x; maxHeight: Math.max(220, c.maxHeight - 3 * c.look.control - 5 * c.look.gap - 28)
            Item {
                width: parent.width; height: Math.max(large_.height, grid.height) + 8
                Card { id: large_; big: true; theme: c.first; x: 4; y: 4; width: c.large }
                Grid {
                    id: grid
                    x: c.large + c.space + 4; y: 4; columns: 2; spacing: c.space
                    Repeater { id: rest; model: c.others; Card { required property var modelData; theme: modelData; width: c.small } }
                }
            }
        }
        Rectangle { visible: line.visible; x: c.look.pad; width: parent.width - 2 * x; height: 1; color: c.look.line }
        Item {      // settings that hold for every theme
            id: settings
            visible: !!c.first; x: c.look.pad; width: parent.width - 2 * x; height: c.look.control + 8
            Parts.Toggle { id: videos; look: c.look; visible: !!c.data.choices; anchors.verticalCenter: parent.verticalCenter; checked: c.data.choices?.videos ?? true; label: c.say("videos"); onToggled: on => c.data.choices.setVideos(on) }
            Column {
                id: about
                visible: videos.visible; x: videos.width + 14; width: Math.min(implicitWidth, settings.width - x); anchors.verticalCenter: parent.verticalCenter
                Parts.Txt { look: c.look; text: c.say("videos") }
                Parts.Txt { look: c.look; small: true; text: c.say("videosMore") }
            }
            MouseArea { visible: videos.visible; x: 0; width: about.x + about.width; height: parent.height; z: -1; cursorShape: Qt.PointingHandCursor; onClicked: c.data.choices.setVideos(!videos.checked) }
        }
        Item {      // one line for the way back, its question, the running change and what went wrong; its height never changes
            visible: !!c.first || (c.service?.canReturn ?? false) || mode !== ""; x: c.look.pad; width: parent.width - 2 * x; height: c.look.control + 8      // the way back is there without any theme too
            readonly property string mode: c.busy ? "busy" : c.sure ? "sure" : c.wrong ? "wrong" : ""
            id: line
            Parts.Button { look: c.look; quiet: true; visible: line.mode === "" && c.service.canReturn; x: -c.look.pad; anchors.verticalCenter: parent.verticalCenter; text: c.say("old"); icon: "edit-undo-symbolic"; onClicked: { c.sure = true; no.forceActiveFocus() } }
            Parts.Txt { look: c.look; small: true; visible: line.mode === "" && !c.service.canReturn && c.service.current === ""; anchors.verticalCenter: parent.verticalCenter; text: c.say("oldInUse") }
            Column {
                visible: line.mode !== ""; anchors { left: parent.left; right: buttons.left; rightMargin: c.look.pad; verticalCenter: parent.verticalCenter }
                Parts.Txt { look: c.look; width: parent.width; color: line.mode === "wrong" ? c.look.alarm : c.look.text
                    text: line.mode === "sure" ? c.say("question") : line.mode === "wrong" ? c.outcome(false) : c.say(c.goal === "restore" ? "goingBack" : "changing") }
                Parts.Txt { look: c.look; width: parent.width; small: true; text: line.mode === "sure" ? c.say("questionMore") : line.mode === "wrong" ? c.outcome(true) : c.service?.step ? T.step(c.service.step) : c.say("briefly") }
            }
            Row {
                id: buttons
                spacing: c.look.gap; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                Parts.Busy { look: c.look; visible: line.mode === "busy"; anchors.verticalCenter: parent.verticalCenter }
                Parts.Button { id: no; look: c.look; visible: line.mode === "sure"; text: c.say("cancel"); onClicked: { c.sure = false; c.forceActiveFocus() } }
                Parts.Button { look: c.look; visible: line.mode === "sure"; text: c.say("goBack"); primary: true; onClicked: { c.sure = false; c.service.put("restore") } }
                Parts.Button { look: c.look; visible: line.mode === "wrong"; text: c.say("close"); onClicked: c.service.forget() }
                Parts.Button { look: c.look; visible: line.mode === "wrong"; text: c.say("again"); primary: true; onClicked: c.service.state === "unread" ? c.service.refresh() : c.service.put(c.service.target) }
            }
        }
    }
}
