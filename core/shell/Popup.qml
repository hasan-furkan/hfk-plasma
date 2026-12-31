import QtQuick
import org.kde.plasma.core as PlasmaCore
// Window of the panel a Shell has open. The theme gives `content` (sizes itself through implicitWidth and implicitHeight) and `ground` (what lies behind it).
// The frame and the shadow come from the desktop theme: dialogs/background, and the same file again as widgets/tooltip, which is used while the panel is open by hover.
PlasmaCore.Dialog {
    id: w
    required property var shell
    required property var modelData             // shell.current, from the Instantiator
    property Item within: null                  // the panel stays between the ends of this item
    property Component content
    property Component ground
    property bool stay: false                   // previews: do not close when another window comes to the front
    property int gap: 0                         // between dock and panel
    readonly property alias item: loader.item
    location: PlasmaCore.Types.Floating         // with BottomEdge Plasma drops the lower edge of the frame and a square strip shows under the round corners
    // KWin gives a window of type Tooltip no keyboard. As AppletPopup the same window can take it, without being built again
    type: shell.pinned ? PlasmaCore.Dialog.AppletPopup : PlasmaCore.Dialog.Tooltip
    hideOnWindowDeactivate: false
    visualParent: Item {
        parent: w.shell
        readonly property real middle: w.modelData.piece ? w.modelData.piece.mapToItem(w.shell, w.modelData.piece.width / 2, 0).x : 0
        readonly property real from: w.within ? w.within.x : 0
        readonly property real to: w.within ? w.within.x + w.within.width : w.shell.width
        width: box.width; y: -w.gap; height: w.shell.height + w.gap      // the gap belongs to the place, not to the window: its frame would fill it
        x: Math.round(Math.max(from, Math.min(to - width, middle - width / 2)))
    }
    function take() { requestActivate(); loader.forceActiveFocus() }
    readonly property bool mine: shell.current?.turn === modelData.turn
    readonly property bool wanted: shell.pinned && mine
    onWantedChanged: if (wanted && visible) Qt.callLater(take)
    Component.onCompleted: { visible = true; if (wanted) take() }
    // outside click: the window had the keyboard and lost it. While one panel replaces another the focus wanders for a moment
    property bool had: false
    onActiveChanged: { if (active) had = true; else if (had) lost.restart() }
    onVisibleChanged: if (!visible && had && !gone) end()
    property bool gone: false
    readonly property Connections farewell: Connections { target: w.shell; function onLeavingPanel() { w.gone = true; w.visible = false } }
    function end() { if (mine && !gone) shell.close() }
    readonly property Timer lost: Timer { interval: 80; onTriggered: if (!w.active && !w.stay) w.end() }
    mainItem: Item {
        id: box
        width: loader.implicitWidth; height: loader.implicitHeight
        // KWin answers a change of focus with the size it knew. If the content grew in that moment, the answer is old and shrinks window and content again: ask for the right size once more
        readonly property bool off: width !== loader.implicitWidth || height !== loader.implicitHeight
        property int tries: 0
        onOffChanged: if (off) refit.start(); else if (!refit.running) tries = 0
        Timer { id: refit; interval: 20; onTriggered: if (box.off && box.tries < 8) { box.tries++; box.width = Qt.binding(() => loader.implicitWidth); box.height = Qt.binding(() => loader.implicitHeight); restart() } else box.tries = 0 }
        focus: true
        Keys.onEscapePressed: w.shell.close()
        HoverHandler { onHoveredChanged: if (w.mine && !w.gone) w.shell.overPanel = hovered }
        Loader { sourceComponent: w.ground; width: box.width; height: box.height }
        Loader { id: loader; focus: true; sourceComponent: w.content }
        Item { anchors.fill: parent; z: 1000; PointHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; onActiveChanged: if (active) w.shell.pin() } }
    }
}
