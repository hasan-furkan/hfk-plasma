import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import "parts" as Parts
import "../i18n.js" as Lang
// Icons of the programs that run in the background. Fits into the dock itself or into a panel.
// Left click opens the program, middle click and wheel go to it, right click shows its own menu.
Base {
    id: c
    required property var look
    required property var data
    property int size: look.iconSize            // icon
    property int cell: size + 14
    property bool inPanel: false                // true inside a popup: the menu opens below the icons, a window of its own would close the popup
    property bool showHidden: false             // programs that say they have nothing to show
    property int maxWidth: 0                    // 0 = one line, otherwise it wraps
    property int popupDirection: Qt.TopEdge
    readonly property var service: data.tray
    readonly property var list: showHidden ? [...(service?.shown ?? []), ...(service?.hidden ?? [])] : service?.shown ?? []
    readonly property bool menuOpen: current !== null
    property var current: null                  // the item whose menu is open
    property Item currentIcon: null
    readonly property bool empty: (service?.items ?? []).length === 0
    implicitWidth: inPanel ? 320 : flow.width; implicitHeight: flow.height + (below.active ? below.height + look.gap : 0)
    function show(item, icon) { if (current?.id === item.id) { hide(); return } hide(); current = item; currentIcon = icon; item.menu.open() }
    function hide() { current?.menu?.close(); current = null }
    onVisibleChanged: if (!visible) hide()
    Connections { target: c.service
        function onItemsChanged() { if (c.current && !(c.service?.items ?? []).some(i => i.id === c.current.id)) c.current = null }     // the program ended
        function onWantsMenu(id) { for (let i = 0; i < icons.count; ++i) if (icons.itemAt(i)?.key === id) c.show(icons.itemAt(i).it, icons.itemAt(i)) } }

    Parts.Txt { look: c.look; small: true; visible: c.empty && c.inPanel; text: Lang.t("No programs in the background"); height: c.cell; leftPadding: c.look.pad }
    Flow {
        id: flow
        width: c.maxWidth > 0 ? Math.min(c.maxWidth, many * c.cell) : many * c.cell
        readonly property int many: icons.count + (arrow.visible ? 1 : 0)
        Parts.Each {
            id: icons
            items: c.list
            delegate: Rectangle {
                id: i
                required property string key
                readonly property var it: icons.of(key)
                width: c.cell; height: c.cell; radius: c.look.radius
                color: area.pressed || c.current?.id === key ? c.look.press : area.containsMouse ? c.look.hover : "transparent"
                border.width: activeFocus ? 1 : 0; border.color: c.look.focus
                Behavior on color { ColorAnimation { duration: c.look.fast } }
                opacity: it?.passive ? 0.55 : 1
                activeFocusOnTab: true
                function use(button) {
                    if (!it) return
                    const at = i.mapToGlobal(i.width / 2, i.height / 2)
                    if (button === Qt.RightButton) c.show(it, i)
                    else if (button === Qt.MiddleButton) c.service.middle(key, at.x, at.y)
                    else { c.hide(); if (!c.service.activate(key, at.x, at.y)) c.show(it, i) }
                }
                Keys.onReturnPressed: use(Qt.LeftButton)
                Keys.onSpacePressed: use(Qt.LeftButton)
                Keys.onMenuPressed: use(Qt.RightButton)
                Accessible.role: Accessible.Button; Accessible.name: it?.title ?? ""; Accessible.description: it?.note ?? ""
                Image { id: own; anchors.centerIn: parent; width: c.size; height: c.size; source: i.it?.picture ?? ""; visible: status === Image.Ready; mipmap: true; fillMode: Image.PreserveAspectFit }
                Kirigami.Icon { anchors.centerIn: parent; width: c.size; height: c.size; visible: !own.visible; source: visible ? i.it?.icon ?? "" : ""; fallback: "application-x-executable"; Kirigami.Theme.inherit: false; Kirigami.Theme.textColor: c.look.text }
                Rectangle { visible: !!i.it?.attention; width: 9; height: 9; radius: 5; color: c.look.accent; border { width: 2; color: c.look.popup } x: i.width / 2 + c.size / 2 - 6; y: i.height / 2 - c.size / 2 - 2 }
                MouseArea {
                    id: area
                    property int rest: 0
                    anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: e => i.use(e.button)
                    onWheel: w => { if (w.angleDelta.y) c.service.wheel(i.key, w.angleDelta.y, false); else if (w.angleDelta.x) c.service.wheel(i.key, w.angleDelta.x, true) }
                }
                PlasmaCore.ToolTipArea { anchors.fill: parent; z: -1; active: !c.menuOpen; mainText: i.it?.title ?? ""; subText: i.it?.note ?? ""; textFormat: Text.PlainText }
            }
        }
        Parts.Button { id: arrow; look: c.look; quiet: true; visible: (c.service?.hidden ?? []).length > 0; width: c.cell; height: c.cell; icon: c.showHidden ? "arrow-left-symbolic" : "arrow-right-symbolic"; label: c.showHidden ? Lang.t("Hide quiet programs") : Lang.t("Show quiet programs"); onClicked: c.showHidden = !c.showHidden }
    }
    Loader {
        id: below
        active: c.inPanel && c.menuOpen; y: flow.height + c.look.gap; width: parent.width
        sourceComponent: Rectangle { implicitHeight: inner.implicitHeight; radius: c.look.radius; color: c.look.well
            TrayMenu { id: inner; width: parent.width; look: c.look; menu: c.current?.menu ?? null; title: c.current?.title ?? ""; onDone: c.hide(); Component.onCompleted: forceActiveFocus() } }
    }
    // the window opens when the menu is read: one that grows right after opening stays cut off
    property bool ready: false
    readonly property bool reading: menuOpen && !!current.menu?.busy
    onReadingChanged: if (!reading && menuOpen) ready = true
    onCurrentChanged: { ready = false; if (current) Qt.callLater(() => { if (c.current && !c.reading) c.ready = true }) }
    Timer { interval: 1500; running: c.menuOpen && !c.ready; onTriggered: c.ready = true }      // a program that does not answer: say so
    Loader {
        active: !c.inPanel && c.menuOpen && c.ready
        sourceComponent: PlasmaCore.Dialog {
            id: window
            visualParent: c.currentIcon; location: c.popupDirection === Qt.BottomEdge ? PlasmaCore.Types.TopEdge : PlasmaCore.Types.BottomEdge
            type: PlasmaCore.Dialog.PopupMenu; flags: Qt.WindowStaysOnTopHint; backgroundHints: PlasmaCore.Dialog.NoBackground; hideOnWindowDeactivate: true
            Component.onCompleted: { visible = true; requestActivate() }
            onActiveChanged: if (active) Qt.callLater(() => sheet.forceActiveFocus())       // earlier the menu is not inside the window yet
            onVisibleChanged: if (!visible) Qt.callLater(c.hide)
            // the icon sits inside the dock; the free strip lifts the menu above the dock's edge
            readonly property int lift: (c.currentIcon ? c.currentIcon.mapToItem(null, 0, 0).y : 0) + 8
            mainItem: Item { width: sheet.implicitWidth; height: sheet.implicitHeight + window.lift
              Rectangle {
                y: c.popupDirection === Qt.BottomEdge ? window.lift : 0
                width: sheet.implicitWidth; height: sheet.implicitHeight; radius: c.look.radius + 6; color: c.look.popup; border { width: 1; color: c.look.line }
                TrayMenu { id: sheet; anchors.fill: parent; focus: true; look: c.look; menu: c.current?.menu ?? null; title: c.current?.title ?? ""; onDone: c.hide() }
              }
            }
        }
    }
}
