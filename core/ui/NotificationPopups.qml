import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.layershell as Shell
// Popups at the right edge of the screen. Put one into the dock; it draws nothing there, it opens windows of its own.
// Ordinary ones are on the layer below full-screen windows, critical ones above everything.
Base {
    id: p
    required property var look
    required property var data
    property var screen: undefined      // default: the screen of the dock
    readonly property var service: data.notifications
    readonly property int most: 3
    Stack { id: urgent; list: p.service?.critical ?? null; over: true; room: p.most }
    Stack { list: p.service?.normal ?? null; over: false; room: Math.max(0, p.most - urgent.seen); offset: urgent.visible ? urgent.contentSize + p.look.toastGap : 0 }

    component Stack: Window {
        id: w
        property var list
        property bool over
        property int room
        property int offset: 0
        property int seen: 0
        readonly property int side: p.look.shadowSize
        readonly property bool top: p.look.toastEdge !== "bottom"
        readonly property real contentSize: column.implicitHeight
        property var pinned: ({})       // rows a hand is on: they never make room for newer ones
        color: "transparent"; flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
        screen: p.screen ?? p.Screen.virtualX !== undefined ? Qt.application.screens.find(s => s.name === p.Screen.name) ?? Qt.application.screens[0] : null
        width: p.look.toastWidth + side * 2
        height: 10
        visible: false
        Shell.Window.scope: "notification"
        Shell.Window.layer: over ? Shell.Window.LayerOverlay : Shell.Window.LayerTop
        Shell.Window.anchors: (top ? Shell.Window.AnchorTop : Shell.Window.AnchorBottom) | Shell.Window.AnchorRight
        Shell.Window.keyboardInteractivity: Object.values(pinned).includes("reply") ? Shell.Window.KeyboardInteractivityOnDemand : Shell.Window.KeyboardInteractivityNone
        Shell.Window.exclusionZone: 0
        Shell.Window.margins.right: Math.max(0, p.look.toastMargin - side)
        Shell.Window.margins.top: top ? Math.max(0, p.look.toastMargin - side) + offset : 0
        Shell.Window.margins.bottom: top ? 0 : Math.max(0, p.look.toastMargin - side) + offset
        // grows at once, shrinks only after the exit has been played: the surface is not resized in every frame
        readonly property int wish: seen > 0 || cards.count > 0 ? Math.ceil(column.target) + side * 2 : 0
        onWishChanged: if (wish > height || !visible) fit(); else shrink.restart()
        function fit() { if (wish > side * 2) { height = wish; visible = true } else visible = false }
        Timer { id: shrink; interval: p.look.slow + 60; onTriggered: w.fit() }
        function arrange() {
            let free = room, n = 0, sum = 0
            for (let i = 0; i < cards.count; ++i) if (cards.itemAt(i) && pinned[cards.itemAt(i).key]) --free
            for (let i = 0; i < cards.count; ++i) {
                const c = cards.itemAt(i)
                if (!c) continue
                c.shown = !c.leaving && (!!pinned[c.key] || free-- > 0)
                if (c.shown) { ++n; sum += c.full + (n > 1 ? p.look.toastGap : 0) }
            }
            seen = n; column.target = sum
        }
        onRoomChanged: arrange()
        onPinnedChanged: arrange()

        Column {
            id: column
            property real target: 0
            x: w.side; width: p.look.toastWidth
            y: w.top ? w.side : w.height - w.side - implicitHeight
            Repeater {
                id: cards
                model: w.list
                onCountChanged: Qt.callLater(w.arrange)
                delegate: Item {
                    id: slot
                    required property var model
                    required property int index
                    readonly property var n: model.modelData ?? model
                    readonly property string key: String(n.notificationId ?? n.id ?? index)
                    property bool shown: false
                    property bool leaving: false
                    property var after: null
                    readonly property real full: card.implicitHeight
                    onFullChanged: Qt.callLater(w.arrange)
                    width: parent.width; height: shown ? full + (index < cards.count - 1 ? p.look.toastGap : 0) : 0
                    opacity: shown ? 1 : 0; visible: opacity > 0 || height > 0
                    Behavior on height { NumberAnimation { duration: p.look.slow; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: p.look.slow; easing.type: Easing.OutCubic } }
                    function leave(then) { if (leaving) return; after = then; leaving = true; w.arrange(); gone.start() }
                    Timer { id: gone; interval: p.look.slow; onTriggered: if (slot.after) slot.after() }
                    function pin(how) { const m = Object.assign({}, w.pinned); if (how) m[key] = how; else delete m[key]; w.pinned = m }

                    readonly property bool running: n.type === 2 && n.jobState !== 0
                    readonly property int wait: n.timeout === 0 && n.type !== 2 || running ? 0 : n.timeout > 0 ? n.timeout : p.service.popupTime + ((n.urls ?? []).length ? 5000 : 0) + Math.min(8000, String(n.body ?? "").length * 25)   // long texts stay longer
                    Component.onCompleted: { p.service.holdTime(w.list, index); Qt.callLater(w.arrange) }
                    Component.onDestruction: { pin(""); if (!leaving) p.service?.giveTimeBack(w.list, Number(key)) }
                    onWaitChanged: life.again()
                    readonly property var stamp: n.updated
                    onStampChanged: life.again()
                    // counts down while it is seen and nobody looks at it closely
                    NumberAnimation {
                        id: life
                        target: slot; property: "share"; from: 1; to: 0; duration: Math.max(1, slot.wait)
                        running: slot.wait > 0 && !slot.leaving
                        paused: running && (hover.hovered || card.replying || !slot.shown)
                        function again() { if (slot.wait > 0 && running) { stop(); running = Qt.binding(() => slot.wait > 0 && !slot.leaving) } }
                        onFinished: slot.leave(() => p.service.expire(w.list, slot.index, slot.n.resident || !slot.n.transient && (slot.n.hasDefaultAction || (slot.n.actionNames ?? []).length > 0 || slot.n.hasReplyAction)))
                    }
                    property real share: 1

                    RectangularShadow { anchors.fill: plate; radius: plate.radius; blur: p.look.shadowSize; offset.y: 5; color: p.look.shadow }
                    Rectangle {
                        id: plate
                        width: parent.width; height: slot.full; radius: p.look.popupRadius; color: p.look.popup; clip: false
                        border.width: 1; border.color: card.critical ? Qt.alpha(p.look.alarm, 0.6) : p.look.line
                        x: slot.shown ? 0 : 28
                        Behavior on x { NumberAnimation { duration: p.look.slow; easing.type: Easing.OutCubic } }
                        HoverHandler { id: hover; onHoveredChanged: slot.pin(card.replying ? "reply" : hovered ? "hover" : "") }
                        TapHandler { acceptedButtons: Qt.LeftButton; enabled: !card.replying; onTapped: slot.leave(() => p.service.open(w.list, slot.index, slot.n)) }
                        TapHandler { acceptedButtons: Qt.MiddleButton; onTapped: slot.leave(() => p.service.dismissOrClose(w.list, slot.index, slot.n)) }
                        NotificationCard {
                            id: card
                            width: parent.width; look: p.look; data: p.data; list: w.list; row: slot.index; n: slot.n; popup: true; hovered: hover.hovered
                            onReplyingChanged: slot.pin(replying ? "reply" : hover.hovered ? "hover" : "")
                            onClosing: slot.leave(() => p.service.dismissOrClose(w.list, slot.index, slot.n))
                        }
                        Rectangle {     // time left
                            visible: slot.wait > 0; anchors { left: parent.left; bottom: parent.bottom; leftMargin: p.look.popupRadius; bottomMargin: 5 } height: 2; radius: 1
                            width: (parent.width - p.look.popupRadius * 2) * slot.share; color: hover.hovered ? p.look.press : Qt.alpha(card.critical ? p.look.alarm : p.look.accent, 0.55)
                        }
                    }
                }
            }
        }
    }
}
