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
        readonly property alias wall: wall_
        readonly property real screenY: wall_.screenH - height      // the dock lies on the lower edge of the screen
        property real screenX: 0                                // Plasma keeps a few pixels free at the ends of the panel
        onWidthChanged: screenX = mapToItem(null, 0, 0).x
        readonly property int rowY: 6
        readonly property int edge: 16
        readonly property var tasks: d.tasks || []
        // on a narrow screen pieces are left out, see core/shell/Fit.qml
        Shell.Fit {
            id: fit
            tasks: bar.tasks; least: 32
            room: bar.width - 2 * bar.edge - start.width - 8 - 12 - 2 * 24 - (spots.width + 16) - 8 - 104 - ((bar.d.tray?.items ?? []).length ? 16 + 30 + 8 : 0)
            widths: ({ desktops: bar.d.desktopCount > 1 ? bar.d.desktopCount * 24 + 28 + 8 : 0, music: bar.d.hasPlayer ? tune.least + 8 : 0, tray: Math.min(5, back.shown.length) * 32,
                cpu: system.widths.cpu + 12 + 8, gpu: bar.d.hasGpu ? system.widths.gpu : 0, memory: system.widths.memory, disk: system.widths.disk })
        }
        readonly property int trayRoom: fit.has("tray") ? 5 : 0       // icons in the dock, the rest is one click away
        Core.Data { id: data_; demo: Plasmoid.configuration.demo; openPanel: bar.openModule; wantProcesses: bar.openModule === "system" }
        Wall { id: wall_ }

        function register(m, item) { panelShell.register(m, item) }
        function toggle(m, item, subject) { group.toggle(m, item, subject) }
        readonly property Shell.SystemGroup group: Shell.SystemGroup { shell: panelShell }
        function close() { panelShell.close() }
        onOpenModuleChanged: if (openModule) wall_.look()
        Shell.Shell { id: panelShell; hoverOpen: Plasmoid.configuration.hoverOpen ?? true }
        Connections { target: bar.d; function onPlayerShown() { panelShell.close() } }
        Shell.ClipboardKey { onPressed: bar.toggle("clipboard") }
        Shell.MenuKey { onPressed: bar.toggle("launcher") }
        Theme { id: theme }
        Theme { id: small; radius: 15 }           // behind the icons of the background programs
        Ui.NotificationPopups { look: theme; data: bar.d }
        readonly property string wanted: Plasmoid.configuration.openModule
        onWantedChanged: starter.restart()
        Component.onCompleted: { screenX = mapToItem(null, 0, 0).x; if (wanted) starter.restart() }
        Timer { id: starter; interval: 1200; onTriggered: { bar.screenX = bar.mapToItem(null, 0, 0).x; if (bar.wanted) bar.toggle(bar.wanted) } }

        readonly property var bodies: ({ launcher: launcherBody, system: systemBody, sound: soundBody, calendar: calendarBody, music: musicBody,
            network: networkBody, bluetooth: bluetoothBody, devices: devicesBody, clipboard: clipBody, notifications: notesBody, background: backBody, tray: trayBody, program: programBody, dock: dockBody, appearance: appearanceBody })
        Component { id: launcherBody; LauncherPanel { d: bar.d; dock: bar; look: theme; tallest: panelShell.above } }
        Component { id: systemBody; SystemPanel { d: bar.d; part: bar.group.part } }
        Component { id: soundBody; SoundPanel { d: bar.d; look: theme } }
        Component { id: calendarBody; CalendarPanel { d: bar.d } }
        Component { id: musicBody; MusicPanel { d: bar.d } }
        readonly property int tallest: Math.min(600, panelShell.above - 90)
        Component { id: networkBody; ControlPanel { title: Lang.t("Network"); note: bar.d.online ? "↓ " + Lang.speed(bar.d.netDown) + "   ↑ " + Lang.speed(bar.d.netUp) : Lang.t("No connection"); control: Component { Ui.NetworkControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: bluetoothBody; ControlPanel { title: Lang.t("Wireless devices"); control: Component { Ui.BluetoothControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: devicesBody; FreePanel { control: Component { Ui.DevicesControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: clipBody; FreePanel { control: Component { Ui.ClipboardControl { look: theme; data: bar.d; maxHeight: bar.tallest; onTaken: Qt.callLater(panelShell.close) } } } }
        Component { id: notesBody; FreePanel { control: Component { Ui.NotificationList { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: backBody; ControlPanel { inner: 268; title: Lang.t("In the background"); control: Component { Ui.TrayControl { look: small; data: bar.d; inPanel: true; showHidden: true; maxWidth: 300 } } } }
        Component { id: trayBody; FreePanel { side: 8; above: 8; below: 8; contentWidth: theme.menuWidth + 12; control: Component { Shell.TrayIconMenu { look: theme; data_: bar.d; key: panelShell.subject; onDone: Qt.callLater(panelShell.close) } } } }
        Component { id: programBody; Shell.ProgramMenu { pad: 14; look: theme; data_: bar.d; config: Plasmoid.configuration; task: panelShell.subject; onDone: Qt.callLater(panelShell.close) } }
        readonly property int pickerWidth: Math.min(840, width - 80)
        Component { id: appearanceBody; FreePanel { contentWidth: bar.pickerWidth; control: Component { Ui.AppearanceControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: dockBody; FreePanel { side: 8; above: 8; below: 8; contentWidth: theme.menuWidth + 50; control: Component { Shell.DockMenu { look: theme; config: Plasmoid.configuration; appearance: () => panelShell.after = { module: "appearance", piece: spot }; editDesktop: () => Plasmoid.containment.corona.editMode = true; onDone: Qt.callLater(panelShell.close) } } } }
        // right click beside the pieces, or on one: our own menu instead of Plasma's
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => { spot.x = e.x; bar.toggle("dock", spot) } Item { id: spot; width: 1; height: parent.height } }
        Item { id: middleOfDock; x: bar.edge; width: parent.width - 2 * x; height: parent.height }
        Instantiator {
            model: panelShell.current && bar.bodies[panelShell.module] ? [panelShell.current] : []
            delegate: Panel { shell: panelShell; dock: bar; within: middleOfDock; stay: bar.d.demo; body: bar.bodies[modelData.module] }
        }

        Row {   // left: programs
            id: left
            x: bar.edge; y: bar.rowY; spacing: 8
            Piece {
                id: start
                dock: bar; module: "launcher"; width: 56
                Accessible.name: Lang.t("Programs")
                Symbol { anchors.centerIn: parent; width: 28; height: 28; weight: 1.9; name: "mark" }
            }
            Piece {
                id: programs
                dock: bar; visible: bar.tasks.length > 0
                readonly property real room: bar.width - 2 * bar.edge - start.width - middle.width - right.width - 8 - 2 * 24
                readonly property real pitch: Math.floor(Math.max(32, Math.min(50, (room - 12) / Math.max(1, fit.programs.length))))
                width: 12 + pitch * fit.programs.length
                Row { x: 6; Repeater { model: fit.programs; TaskButton { d: bar.d; dock: bar; pitch: programs.pitch } } }
            }
        }

        Row {   // middle: the virtual desktops and the music; moves aside when many programs are open
            id: middle
            y: bar.rowY; spacing: 8
            x: Math.round(Math.max(left.x + left.width + 24, Math.min(right.x - 24 - width, (bar.width - width) / 2)))
            Piece {   // virtual desktops
                id: day
                visible: fit.has("desktops")
                dock: bar; width: desks.width + 28
                onWheel: n => bar.d.switchDesktop(Math.max(0, Math.min(bar.d.desktopCount - 1, bar.d.currentDesktop - n)))
                Row {
                    id: desks
                    x: 14; spacing: 0
                    Repeater {
                        model: bar.d.desktopCount
                        Item {
                            id: desk
                            required property int index
                            readonly property bool here: bar.d.currentDesktop === index
                            width: 24; height: day.height
                            Rectangle { anchors.centerIn: parent; width: 18; height: 4; radius: 2; color: desk.here ? Style.accent : Qt.rgba(1, 1, 1, km.containsMouse ? 0.66 : 0.44)
                                Behavior on color { ColorAnimation { duration: Style.fast } } }
                            MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.d.switchDesktop(desk.index) }
                        }
                    }
                }
            }
            Piece {
                id: tune
                dock: bar; module: "music"; visible: fit.has("music"); width: least + more
                Accessible.name: Lang.t("Music")
                readonly property int least: 58 + 112 + 16
                readonly property int more: fit.spare(50, 68)           // room for a longer title, and from 44 px on for the button
                readonly property bool button: more >= 44
                Tune { d: bar.d; room: tune.width - 58 - 16 - (tune.button ? 38 : 0) }
                IconButton { visible: tune.button; x: parent.width - 47; y: 8; symbol: bar.d.playing ? "pause" : "play"; glyph: 18; hint: bar.d.playing ? Lang.t("Pause") : Lang.t("Play"); onClicked: bar.d.playPause() }
            }
        }

        Row {   // right: instruments and the clock
            id: right
            x: bar.width - bar.edge - width; y: bar.rowY; spacing: 8
            SystemPiece { id: system; dock: bar; shown: m => fit.has(m); visible: bar.group.parts.some(m => fit.has(m)) }
            Piece {   // programs in the background: up to five icons, the others behind the arrow
                id: back
                readonly property var shown: bar.d.tray?.shown ?? []
                dock: bar; visible: (bar.d.tray?.items ?? []).length > 0; width: icons.width + 16
                Row {
                    id: icons
                    x: 8
                    Repeater {
                        model: back.shown.slice(0, bar.trayRoom).map(i => i.id)
                        Shell.TrayIcon { id: ti; required property string modelData; look: small; data_: bar.d; key: modelData; size: 20; width: 32; height: 56; open: panelShell.module === "tray" && panelShell.subject === modelData; onMenu: bar.toggle("tray", ti, modelData) }
                    }
                    Spot { dock: bar; module: "background"; label: Lang.t("Other programs in the background"); symbol: "more"; color: Style.soft; width: 30; visible: (bar.d.tray?.hidden ?? []).length > 0 || back.shown.length > bar.trayRoom }
                }
            }
            Piece {   // network, Bluetooth, sound, drives, clipboard, notifications: one lens, a target each
                dock: bar; width: spots.width + 16
                onWheel: n => bar.d.setVolume(bar.d.volume + n * 5)
                Row {
                    id: spots
                    x: 8
                    Spot { dock: bar; module: "network"; label: Lang.t("Network"); symbol: bar.d.online ? "net" : "offline"; color: bar.d.online ? Style.text : Style.alarm }
                    Spot { dock: bar; module: "bluetooth"; label: "Bluetooth"; symbol: "bluetooth"; color: (bar.d.bluetooth?.connectedCount ?? 0) > 0 ? Style.text : Style.faint; visible: bar.d.bluetooth?.available ?? false }
                    Spot { dock: bar; module: "sound"; label: Lang.t("Sound"); symbol: bar.d.muted ? "mute" : bar.d.volume < 40 ? "low" : "volume"; color: bar.d.muted ? Style.faint : Style.text }
                    Spot { dock: bar; module: "devices"; label: Lang.t("Devices"); symbol: "stick"; visible: (bar.d.devices?.count ?? 0) > 0 }
                    Spot { dock: bar; module: "clipboard"; label: Lang.t("Clipboard"); symbol: "clipboard" }
                    Spot { dock: bar; module: "notifications"; label: Lang.t("Notifications"); symbol: bar.d.notifications?.quiet ? "quiet" : "bell"; color: bar.d.notifications?.quiet ? Style.faint : Style.text
                        Rectangle { visible: (bar.d.notifications?.unread ?? 0) > 0; x: 13; y: -1; width: 10; height: 10; radius: 5; color: Style.accent; border { width: 2; color: "#1a222b" } } }
                    Item {      // the computer's own battery: only a value, no panel
                        id: power
                        visible: bar.d.hasBattery; width: share.implicitWidth + 44; height: 56
                        readonly property color tint: bar.d.battery < 15 && !bar.d.charging ? Style.alarm : Style.text
                        Accessible.role: Accessible.StaticText; Accessible.name: bar.d.batteryName + " " + Style.pct(bar.d.battery)
                        Parts.Battery { x: 6; anchors.verticalCenter: parent.verticalCenter; level: bar.d.battery; charging: bar.d.charging; color: power.tint }
                        Label { id: share; x: 36; anchors.verticalCenter: parent.verticalCenter; text: Style.pct(bar.d.battery); color: power.tint }
                    }
                }
            }
            Piece {
                dock: bar; module: "calendar"; width: 104
                Accessible.name: Lang.t("Calendar")
                Pair { x: 17; width: 80; readonly property var parts: Lang.clock(bar.d.now); value: parts[0]; unit: parts[1]; label: bar.d.dateShort }
            }
        }
    }
}
