import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import "core" as Core
import "core/ui" as Ui
import "core/shell" as Shell
import "core/ui/parts" as Parts
import "core/i18n.js" as Lang
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    fullRepresentation: Item {
        id: bar
        Layout.fillWidth: true; Layout.fillHeight: true
        readonly property string openModule: panelShell.module
        readonly property string menuOf: panelShell.module === "program" ? panelShell.subject?.id ?? "" : ""
        readonly property var d: data_
        readonly property var tasks: d.tasks || []
        readonly property var trayItems: d.tray?.shown ?? []
        readonly property int trayRoom: fit.has("tray") ? 5 : 0       // icons in the dock, the rest is one click away
        // the width everything would like, by rough measure: first the captions get shorter, then the programs move together
        readonly property real wish: 1130 - (d.hasGpu ? 0 : 130) + (d.hasBattery ? 104 : 0) + tasks.length * 46 + (d.hasPlayer ? 189 : 0) + Math.min(5, trayItems.length) * 30 + (d.desktopCount > 1 ? d.desktopCount * 21 + 35 : 0)
        readonly property bool tight: wish > width
        // on a narrow screen pieces are left out, see core/shell/Fit.qml
        Shell.Fit {
            id: fit
            tasks: bar.tasks; least: 28
            room: bar.width - bar.side * 2 - 28 - [start, status, sound, power, clock].reduce((sum, p) => sum + (p !== power || bar.d.hasBattery ? p.implicitWidth + 6 : 0), 0) - ((bar.d.tray?.items ?? []).length ? 12 + 36 + 6 : 0)
            widths: ({ desktops: bar.d.desktopCount > 1 ? desks.implicitWidth + 6 : 0, music: bar.d.hasPlayer ? tune.least + 6 : 0, tray: Math.min(5, bar.trayItems.length) * 30,
                cpu: system.widths.cpu + 10 + 6, gpu: bar.d.hasGpu ? system.widths.gpu : 0, memory: system.widths.memory, disk: system.widths.disk })
        }
        Core.Data { id: data_; demo: Plasmoid.configuration.demo; openPanel: bar.openModule; wantProcesses: bar.openModule === "system" }

        function register(m, item) { panelShell.register(m, item) }
        function toggle(m, item, subject) { group.toggle(m, item, subject) }
        readonly property Shell.SystemGroup group: Shell.SystemGroup { shell: panelShell }
        function close() { panelShell.close() }
        Shell.Shell { id: panelShell; hoverOpen: Plasmoid.configuration.hoverOpen ?? true }
        readonly property string wanted: Plasmoid.configuration.openModule
        onWantedChanged: starter.restart()
        Timer { id: starter; interval: 2000; onTriggered: if (bar.wanted) bar.toggle(bar.wanted) }
        Component.onCompleted: if (wanted) starter.restart()

        readonly property var panels: ({ launcher: launcherBody, system: systemBody, sound: soundBody, calendar: calendarBody, music: musicBody,
            network: networkBody, bluetooth: bluetoothBody, notifications: notesBody, clipboard: clipBody, devices: devicesBody, background: backBody, tray: trayBody, program: programBody, dock: dockBody, appearance: appearanceBody })
        Component { id: launcherBody; LauncherPanel { d: bar.d; dock: bar; look: theme; tallest: panelShell.above } }
        Component { id: systemBody; SystemPanel { d: bar.d; part: bar.group.part } }
        Component { id: soundBody; SoundPanel { d: bar.d; control: Component { Ui.SoundControl { look: theme; data: bar.d; volumeRow: false; maxHeight: bar.tallest - 270 } } } }
        Component { id: calendarBody; CalendarPanel { d: bar.d } }
        Component { id: musicBody; MusicPanel { d: bar.d } }
        readonly property int tallest: Math.min(760, panelShell.above - 20)
        Theme { id: theme }
        Theme { id: hot; hot: true }
        Component { id: networkBody; NetworkPanel { d: bar.d; control: Component { Ui.NetworkControl { look: theme; data: bar.d; maxHeight: bar.tallest - 180 } } } }
        Component { id: bluetoothBody; BluetoothPanel { d: bar.d; control: Component { Ui.BluetoothControl { look: theme; data: bar.d; maxHeight: bar.tallest - 210 } } } }
        Component { id: notesBody; FreePanel { count: bar.d.notifications?.unread ?? 0; unit: Lang.t("new"); control: Component { Ui.NotificationList { look: theme; data: bar.d; maxHeight: bar.tallest - 110 } } } }
        Component { id: clipBody; FreePanel { count: bar.d.clipboard?.found ?? 0; counts: (bar.d.clipboard?.count ?? 0) > 0; unit: Lang.n(count, "entry", "entries"); control: Component { Ui.ClipboardControl { look: theme; data: bar.d; maxHeight: bar.tallest - 110; onTaken: Qt.callLater(panelShell.close) } } } }
        Component { id: devicesBody; FreePanel { count: bar.d.devices?.count ?? 0; unit: Lang.t("plugged in"); control: Component { Ui.DevicesControl { look: theme; data: bar.d; maxHeight: bar.tallest - 110 } } } }
        Component { id: backBody; Body { title: Lang.t("In the background"); note: Lang.n((bar.d.tray?.items ?? []).length, "{n} program", "{n} programs"); inner: 280; Reach { focus: true; control: Component { Ui.TrayControl { look: hot; data: bar.d; inPanel: true; showHidden: true; maxWidth: 300 } } } } }
        Component { id: trayBody; FreePanel { plain: true; contentWidth: theme.menuWidth; control: Component { Shell.TrayIconMenu { look: theme; data_: bar.d; key: panelShell.subject; onDone: Qt.callLater(panelShell.close) } } } }
        Component { id: programBody; Shell.ProgramMenu { look: theme; data_: bar.d; config: Plasmoid.configuration; task: panelShell.subject; onDone: Qt.callLater(panelShell.close) } }
        readonly property int pickerWidth: Math.min(840, width - 80)
        Component { id: appearanceBody; FreePanel { contentWidth: bar.pickerWidth; control: Component { Ui.AppearanceControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: dockBody; FreePanel { plain: true; contentWidth: theme.menuWidth + 56; control: Component { Shell.DockMenu { look: theme; config: Plasmoid.configuration; appearance: () => panelShell.after = { module: "appearance", piece: spot }; editDesktop: () => Plasmoid.containment.corona.editMode = true; onDone: Qt.callLater(panelShell.close) } } } }
        Ui.NotificationPopups { look: hot; data: bar.d }
        Connections { target: bar.d; function onPlayerShown() { panelShell.close() } }
        Shell.ClipboardKey { onPressed: bar.toggle("clipboard") }
        Shell.MenuKey { onPressed: bar.toggle("launcher") }
        // right click beside the pieces: our own menu instead of Plasma's
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => { spot.x = e.x; bar.toggle("dock", spot) } Item { id: spot; width: 1; height: parent.height } }
        Item { id: span; x: bar.side; width: bar.width - 2 * bar.side }     // panels never pass the ends of the dock
        Instantiator {
            model: panelShell.current && bar.panels[panelShell.module] ? [panelShell.current] : []
            delegate: Panel { shell: panelShell; within: span; stay: bar.d.demo; body: bar.panels[modelData.module] }
        }

        // shown once the programs and the first values are there, instead of growing in view
        property bool ready: false
        readonly property bool filled: tasks.length > 0 && d.settled
        onFilledChanged: if (filled) reveal.restart()
        Timer { id: reveal; interval: 150; onTriggered: bar.ready = true }
        Timer { interval: 2000; running: !bar.ready; onTriggered: bar.ready = true }
        readonly property int side: 14
        readonly property int rowY: 6
        // what the programs may take before the two groups would touch; from the other pieces only, never from the row they stand in (that would run in a circle)
        readonly property real others: [start, desks, tune, system, back, status, sound, power, clock].reduce((sum, p) => sum + (p.visible ? p.implicitWidth + 6 : 0), 0)
        readonly property real room: width - side * 2 - others - 10 - 18
        readonly property real pitch: Math.max(28, Math.min(46, room / Math.max(1, fit.programs.length)))

        Row {
            id: left
            x: bar.side; y: bar.rowY; spacing: 6; opacity: bar.ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Style.slow } }
            Piece {   // start
                id: start
                module: "launcher"; dock: bar; label: Lang.t("Programs"); pad: 16
                Grid {
                    anchors.verticalCenter: parent.verticalCenter; columns: 2; spacing: 4
                    Repeater { model: 4; Rectangle { required property int index; width: 8; height: 8; radius: 2.5; color: index === 1 ? Style.accent : start.fg } }
                }
            }
            Piece {
                id: programs
                dock: bar; label: Lang.t("Open programs"); pad: 5; spacing: 0; visible: bar.tasks.length > 0
                Repeater { model: fit.programs; Task { d: bar.d; dock: bar; pitch: bar.pitch } }
            }
            Piece {   // virtual desktops: the numbers themselves
                id: desks
                dock: bar; label: Lang.t("Desktops"); pad: 8; spacing: 0; visible: fit.has("desktops")
                onWheel: n => bar.d.switchDesktop(Math.max(0, Math.min(bar.d.desktopCount - 1, bar.d.currentDesktop - n)))
                Repeater {
                    model: bar.d.desktopCount
                    Item {
                        id: desk
                        required property int index
                        readonly property bool here: bar.d.currentDesktop === index
                        width: here ? 34 : 21; height: 52
                        Accessible.role: Accessible.Button; Accessible.name: Lang.t("Desktop {n}", { n: index + 1 })
                        Fig { anchors.horizontalCenter: parent.horizontalCenter; y: 38 - height; value: desk.index + 1; size: desk.here ? 34 : 15; color: desk.here || km.containsMouse ? Style.text : Style.faint }
                        MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.d.switchDesktop(desk.index) }
                    }
                }
            }
            Piece {
                id: tune
                module: "music"; dock: bar; label: Lang.t("Music"); visible: fit.has("music"); pad: 8; spacing: 0
                readonly property int least: 8 + 47 + 112 + 6 + 8
                Tune { d: bar.d; piece: tune; room: 112 + fit.spare(46, 30) }
                Item { width: 6; height: 1 }
            }
        }
        Row {
            id: right
            anchors.right: parent.right; anchors.rightMargin: bar.side
            y: bar.rowY; spacing: 6; opacity: bar.ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Style.slow } }
            SystemPiece { id: system; dock: bar; shown: m => fit.has(m); visible: bar.group.parts.some(m => fit.has(m)) }
            Piece {   // programs in the background
                id: back
                dock: bar; label: Lang.t("Programs in the background"); pad: 6; spacing: 0; visible: (bar.d.tray?.items ?? []).length > 0
                Repeater {
                    model: bar.trayItems.slice(0, bar.trayRoom).map(i => i.id)
                    Shell.TrayIcon { id: ti; required property string modelData; look: hot; data_: bar.d; key: modelData; y: 7; open: panelShell.module === "tray" && panelShell.subject === modelData; onMenu: bar.toggle("tray", ti, modelData) }
                }
                Target { module: "background"; label: Lang.t("Other programs in the background"); dock: bar; glyph: "more"; color: Style.soft; visible: (bar.d.tray?.hidden ?? []).length > 0 || bar.trayItems.length > bar.trayRoom }
            }
            Piece {   // everything that is only a sign
                id: status
                dock: bar; label: Lang.t("Connections and notifications"); pad: 5; spacing: 0
                Target { module: "network"; label: Lang.t("Network"); dock: bar; glyph: bar.d.online ? "net" : "offline"; color: bar.d.online ? Style.text : Style.accent }
                Target { module: "bluetooth"; label: "Bluetooth"; dock: bar; glyph: "bluetooth"; visible: bar.d.bluetooth?.available ?? false; color: (bar.d.bluetooth?.connectedCount ?? 0) > 0 ? Style.text : Style.faint }
                Target { module: "devices"; label: Lang.t("Devices"); dock: bar; glyph: "stick"; visible: (bar.d.devices?.count ?? 0) > 0 }
                Target { module: "clipboard"; label: Lang.t("Clipboard"); dock: bar; glyph: "clipboard" }
                Target { module: "notifications"; label: Lang.t("Notifications"); dock: bar; glyph: bar.d.notifications?.quiet ? "quiet" : "bell"; color: bar.d.notifications?.quiet ? Style.faint : Style.text
                    readonly property int fresh: bar.d.notifications?.unread ?? 0
                    figure: fresh > 0 ? String(Math.min(99, fresh)) : "" }
            }
            Piece {
                id: sound
                module: "sound"; dock: bar; label: Lang.t("Sound")
                onWheel: n => bar.d.setVolume(bar.d.volume + n * 5)
                Fig { y: 14; pre: Style.before; post: Style.after; value: Style.num(bar.d.volume); widest: "100"; color: bar.d.muted ? sound.quiet : sound.fg; quiet: sound.quiet }
                Caption { y: 14; over: Lang.t("Sound"); under: bar.d.muted ? Lang.c("under the volume", "muted") : ""; color: sound.fg; quiet: sound.quiet }
            }
            Piece {   // the computer's own battery: only a value, no panel
                id: power
                dock: bar; visible: bar.d.hasBattery; label: bar.d.batteryName + " " + Lang.percent(bar.d.battery)
                readonly property color tint: bar.d.battery < 15 && !bar.d.charging ? Style.accent : Style.text
                Fig { y: 14; pre: Style.before; post: Style.after; value: Style.num(bar.d.battery); color: power.tint }
                Parts.Battery { anchors.verticalCenter: parent.verticalCenter; level: bar.d.battery; charging: bar.d.charging; color: power.tint }
            }
            Piece {
                id: clock
                module: "calendar"; dock: bar; label: Lang.t("Clock and calendar")
                Fig { readonly property var parts: Lang.clock(bar.d.now); y: 14; value: parts[0]; post: parts[1]; widest: "88:88"; color: clock.fg }
                Caption { y: 14; over: Lang.dayMonthShort(bar.d.now); under: bar.tight ? Lang.weekdayShort(bar.d.now) : Lang.weekday(bar.d.now); color: clock.fg; quiet: clock.quiet }
            }
        }
    }
}
