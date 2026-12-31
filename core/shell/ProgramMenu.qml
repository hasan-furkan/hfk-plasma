import QtQuick
import org.kde.kirigami as Kirigami
import "../ui/parts" as Parts
import "../i18n.js" as Lang
// The menu of a program in the dock: its windows, its own actions, its tray menu, pinning, closing, ending. Draws no ground; for the content of a Popup.
//   ProgramMenu { look: …; data_: data; config: Plasmoid.configuration; task: shell.subject; onDone: shell.close() }
FocusScope {
    id: m
    required property var look
    required property var data_                 // the Data
    required property var task                  // an entry of data.tasks
    property var config: null                   // Plasmoid.configuration; without `pinned` in it there is no pinning
    property int maxHeight: 700
    property int pad: 8
    signal done()
    property var path: []                       // titles or ids of the tray submenus we are in
    property bool sure: false                   // asks before it ends a program
    implicitWidth: look.menuWidth + 2 * pad; implicitHeight: Math.min(maxHeight, column.implicitHeight + 2 * pad)
    Programs { id: info; data_: m.data_; task: m.task; config: m.config }
    readonly property bool starts: !info.windows.length
    onStartsChanged: if (!starts) sure = false      // it has a window now: the question was about a program without one
    readonly property var trayMenu: info.tray?.menu ?? null
    Component.onCompleted: { fresh(); Qt.callLater(forceActiveFocus) }
    Component.onDestruction: trayMenu?.close()
    onTrayMenuChanged: Qt.callLater(fresh)
    function fresh() { if (path.length) path = []; trayMenu?.open() }

    readonly property var trayHere: { let l = trayMenu?.entries ?? []; for (const id of path) l = l.find(e => (e.id ?? e.title) === id)?.submenu ?? []; return l }
    readonly property string above: { let l = trayMenu?.entries ?? [], t = ""; for (const id of path) { const e = l.find(e => (e.id ?? e.title) === id); t = e?.title ?? ""; l = e?.submenu ?? [] } return t }
    function fromTray(list) {
        return list.map(e => e.separator ? { line: true } : { title: e.title, icon: e.kind ? (e.checked ? (e.kind === "radio" ? "radio" : "checkmark-symbolic") : "") : e.icon, off: !e.enabled, opens: !!e.submenu, stay: !!e.submenu,
            act: () => { if (e.submenu) { e.fill(); m.path = [...m.path, e.id ?? e.title] } else e.trigger() } })
    }
    // [{title, icon, act(), head, line, off, opens, stay, strong, close()}]
    readonly property var rows: {
        if (path.length) return [{ title: above, icon: "go-previous-symbolic", strong: true, stay: true, act: () => m.path = m.path.slice(0, -1) }, ...fromTray(trayHere)]
        const n = info.windows.length, name = task?.name ?? "", out = [], part = list => { if (list.length) { if (out.length) out.push({ line: true }); out.push(...list) } }
        part(info.windows.slice(0, 8).map(w => ({ title: w.title || name, icon: "window-symbolic", dot: w.active, faint: w.minimized, act: () => info.show(w), close: () => info.close(w) })))
        const own = info.actions.map(a => ({ title: a.title, icon: a.icon, act: a.trigger }))
        if (starts) own.unshift({ title: Lang.t("Open"), icon: "media-playback-start-symbolic", act: () => m.data_.activateTask(m.task.id) })
        else if (info.several) own.unshift({ title: Lang.t("New window"), icon: "window-new-symbolic", act: () => m.data_.newWindow(m.task.id) })
        part(own)
        if (trayHere.length) part([{ title: Lang.t("In the background"), head: true }, ...fromTray(trayHere)])
        const end = []
        if (info.canPin) end.push(info.isPinned ? { title: Lang.t("Remove from the dock"), icon: "window-unpin-symbolic", act: () => info.setPinned(false) } : { title: Lang.t("Pin to the dock"), icon: "window-pin-symbolic", act: () => info.setPinned(true) })
        if (n) end.push({ title: Lang.n(n, "Close the window", "Close {n} windows"), icon: "window-close-symbolic", act: () => info.closeAll() })
        else if (info.pids.length && !info.tray) end.push({ title: Lang.t("Quit the program…"), icon: "application-exit-symbolic", stay: true, act: () => m.sure = true })
        part(end)
        return out
    }
    onPathChanged: Qt.callLater(() => { forceActiveFocus(); step(1) })
    function step(by) {
        const n = list.count; let at = -1
        for (let i = 0; i < n; ++i) if (list.itemAt(i)?.activeFocus) at = i
        for (let k = 1; k <= n; ++k) { const r = list.itemAt(((at < 0 && by < 0 ? 0 : at) + by * k + n * 2) % n); if (r?.usable) { r.forceActiveFocus(Qt.TabFocusReason); return } }
    }
    Keys.onDownPressed: step(1)
    Keys.onUpPressed: step(-1)
    Keys.onTabPressed: e => { if (sure) e.accepted = false; else step(1) }
    Keys.onBacktabPressed: e => { if (sure) e.accepted = false; else step(-1) }
    Keys.onLeftPressed: if (path.length) path = path.slice(0, -1)
    Keys.onEscapePressed: { if (sure) sure = false; else if (path.length) path = path.slice(0, -1); else done() }

    Flickable {
        anchors { fill: parent; margins: m.pad }
        contentHeight: column.implicitHeight; clip: contentHeight > height; interactive: contentHeight > height; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: column
            width: parent.width
            Text { visible: !m.path.length; width: parent.width; height: visible ? m.look.menuRow + 6 : 0; leftPadding: m.look.pad; rightPadding: m.look.pad; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; textFormat: Text.PlainText
                text: m.task?.name ?? ""; color: m.look.text; font { family: m.look.titleFont; features: m.look.features; pixelSize: m.look.textSize + 2; weight: Font.Medium } }
            Column {
                visible: m.sure; width: parent.width; spacing: m.look.gap; topPadding: 2; bottomPadding: 6
                Parts.Txt { look: m.look; x: m.look.pad; width: parent.width - 2 * x; wrapMode: Text.WordWrap; text: Lang.t("Quit the program?") }
                Parts.Txt { look: m.look; small: true; x: m.look.pad; width: parent.width - 2 * x; wrapMode: Text.WordWrap; text: Lang.t("It has no window but is running. Unfinished work may be lost.") }
                Row { x: m.look.pad; spacing: m.look.gap; topPadding: 4
                    Parts.Button { id: no; look: m.look; text: Lang.t("Cancel"); onClicked: m.sure = false }
                    Parts.Button { look: m.look; text: Lang.t("Quit"); danger: true; onClicked: info.quit(() => m.done()) }
                }
                onVisibleChanged: if (visible) no.forceActiveFocus(); else m.forceActiveFocus()
            }
            Repeater {
                id: list
                model: m.sure ? [] : m.rows
                delegate: Rectangle {
                    id: r
                    required property var modelData
                    readonly property var e: modelData
                    readonly property bool usable: !e.line && !e.head && !e.off
                    readonly property bool lit: area.containsMouse || shut.containsMouse
                    readonly property bool indent: m.path.length === 0 || m.rows.some(x => x.icon)
                    function choose() { if (!usable) return; const stay = e.stay, end = m.done; e.act(); if (!stay) end() }
                    width: column.width; height: e.line ? 11 : e.head ? m.look.menuRow - 6 : m.look.menuRow; radius: m.look.radius
                    color: !usable ? "transparent" : area.pressed ? m.look.press : lit || activeFocus ? m.look.hover : "transparent"
                    Keys.onReturnPressed: choose()
                    Keys.onEnterPressed: choose()
                    Keys.onSpacePressed: choose()
                    Keys.onRightPressed: if (e.opens) choose()
                    Keys.onDeletePressed: if (e.close) e.close()
                    Accessible.role: e.line ? Accessible.Separator : Accessible.MenuItem; Accessible.name: e.title ?? ""
                    Accessible.onPressAction: choose()
                    MouseArea { id: area; anchors.fill: parent; enabled: r.usable; hoverEnabled: true; onClicked: r.choose() }
                    Rectangle { visible: !!r.e.line; anchors { left: parent.left; right: parent.right; margins: m.look.pad; verticalCenter: parent.verticalCenter } height: 1; color: m.look.line }
                    Rectangle { visible: r.e.icon === "radio"; width: 7; height: 7; radius: 4; color: m.look.accent; x: m.look.pad + 5; anchors.verticalCenter: parent.verticalCenter }
                    Kirigami.Icon { visible: !!r.e.icon && r.e.icon !== "radio"; source: visible ? r.e.icon : ""; width: 17; height: 17; x: m.look.pad; anchors.verticalCenter: parent.verticalCenter; isMask: String(r.e.icon).endsWith("-symbolic")
                        color: r.e.dot || String(r.e.icon).startsWith("checkmark") ? m.look.accent : m.look.soft; opacity: r.e.off ? m.look.dim : 1 }
                    Parts.Txt { visible: !r.e.line; look: m.look; small: !!r.e.head; text: r.e.title ?? ""; color: r.e.head ? m.look.faint : r.e.faint ? m.look.soft : m.look.text; font.weight: r.e.strong ? Font.DemiBold : Font.Normal; opacity: r.e.off ? m.look.dim : 1
                        anchors { left: parent.left; leftMargin: m.look.pad + (r.indent && !r.e.head ? 27 : 0); right: parent.right; rightMargin: r.e.opens || r.e.close ? 34 : m.look.pad; verticalCenter: parent.verticalCenter } }
                    Kirigami.Icon { visible: !!r.e.opens; source: "go-next-symbolic"; isMask: true; color: m.look.soft; width: 14; height: 14; anchors { right: parent.right; rightMargin: m.look.pad; verticalCenter: parent.verticalCenter } }
                    Rectangle {      // closes this one window; the menu stays
                        visible: !!r.e.close && (r.lit || r.activeFocus); width: 26; height: 26; radius: 13; anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } color: shut.containsMouse ? m.look.press : "transparent"
                        Kirigami.Icon { anchors.centerIn: parent; width: 14; height: 14; source: "window-close-symbolic"; isMask: true; color: shut.containsMouse ? m.look.alarm : m.look.soft }
                    }
                    MouseArea { id: shut; enabled: !!r.e.close; visible: enabled; hoverEnabled: true; width: 32; height: parent.height; anchors.right: parent.right; onClicked: r.e.close() }
                }
            }
        }
    }
}
