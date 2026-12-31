import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "core" as Core
import "core/ui" as Ui
import "core/shell" as Shell
import "core/ui/parts" as Parts
import "programs.js" as Programs
import "core/i18n.js" as Lang
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    fullRepresentation: Item {
        id: bar
        Layout.fillWidth: true; Layout.fillHeight: true
        readonly property string openModule: panelShell.module
        readonly property var d: data_
        readonly property var tasks: d.tasks || []
        readonly property var trayItems: d.tray?.shown ?? []
        // processor, graphics card, memory and disk in one piece with one panel, or four of each
        readonly property bool grouped: Plasmoid.configuration.systemGrouped ?? true
        readonly property var parts: ["cpu", "gpu", "memory", "disk"]
        property string part: "cpu"             // the part that is lit in the system panel
        readonly property Watch watch: Watch { d: data_ }
        readonly property int trayRoom: fit.has("tray") ? 5 : 0       // icons in the dock, the rest is one click away
        // the width everything would like to have, by rough measure; the dock shortens itself before the programs move together
        readonly property real wish: (grouped ? 890 : 1168) - (d.hasGpu ? 0 : grouped ? 90 : 140) + (d.hasBattery ? 70 : 0) + tasks.length * 46 + (d.hasPlayer ? 145 : 0) + Math.min(5, trayItems.length) * 30 + (d.desktopCount > 1 ? d.desktopCount * 17 + 50 : 0)
        readonly property bool tight: wish > width - 24
        // on a narrow screen pieces are left out, see core/shell/Fit.qml
        Shell.Fit {
            id: fit
            tasks: bar.tasks; room: bar.width - 24 - 76 - status.implicitWidth - 2 * row.spacing - ((bar.d.tray?.items ?? []).length ? 18 + 24 + row.spacing : 0)
            readonly property var system_: system.item?.widths ?? ({})
            widths: ({ desktops: bar.d.desktopCount > 1 ? desks.implicitWidth + row.spacing : 0, music: bar.d.hasPlayer ? tune.least + row.spacing : 0, tray: Math.min(5, bar.trayItems.length) * 30,
                cpu: system_.cpu ?? 0, gpu: bar.d.hasGpu ? system_.gpu ?? 0 : 0, memory: system_.memory ?? 0, disk: system_.disk ?? 0 })
        }
        Core.Data { id: data_; demo: Plasmoid.configuration.demo; openPanel: bar.openModule; wantProcesses: bar.openModule === "system" || bar.openModule === "cpu" || bar.openModule === "memory" }

        function register(m, item) { panelShell.register(m, item) }
        function toggle(m, item, subject) {
            if (m === "system" && !grouped) m = part
            else if (grouped && parts.includes(m)) {
                const other = part !== m
                part = m; m = "system"
                if (other && openModule === m && panelShell.pinned) return      // the panel stays, another part comes forward
            }
            panelShell.toggle(m, item, subject)
        }
        function rest(m) { if (!panelShell.pinned) part = m }
        readonly property string menuOf: panelShell.module === "program" ? panelShell.subject?.id ?? "" : ""
        function close() { panelShell.close() }
        Shell.Shell { id: panelShell; hoverOpen: Plasmoid.configuration.hoverOpen ?? true }
        readonly property string wanted: Plasmoid.configuration.openModule
        onWantedChanged: starter.restart()
        Timer { id: starter; interval: 2000;
            onTriggered: if (bar.wanted) bar.toggle(bar.wanted) }
        Component.onCompleted: if (wanted) starter.restart()

        readonly property var panels: ({
            launcher: [Style.accent, launcherBody], system: [Style.text, systemBody], cpu: [Style.cpu, cpuBody], gpu: [Style.gpu, gpuBody], memory: [Style.memory, memoryBody], disk: [Style.disk, diskBody],
            sound: [Style.sound, soundBody], network: [Style.sound, networkBody], bluetooth: [Style.sound, bluetoothBody], calendar: [Style.sound, calendarBody], music: [Style.music, musicBody],
            notifications: [Style.sound, notesBody], clipboard: [Style.sound, clipBody], devices: [Style.disk, devicesBody], background: [Style.accent, backBody], tray: [Style.accent, trayBody],
            program: [Style.accent, programBody], dock: [Style.accent, dockBody], appearance: [Style.accent, appearanceBody] })
        Component { id: launcherBody; LauncherPanel { d: bar.d; dock: bar; look: theme; tallest: panelShell.above } }
        Component { id: systemBody; SystemPanel { d: bar.d; watch: bar.watch; part: bar.part } }
        Component { id: cpuBody; LoadPanel { title: Lang.t("CPU"); value: bar.d.cpu; temp: bar.d.cpuTemp; history: bar.d.cpuHistory; tint: Style.cpu; entries: bar.d.topCpu } }
        Component { id: gpuBody; LoadPanel { title: Lang.t("GPU"); value: bar.d.gpu; temp: bar.d.gpuTemp; history: bar.d.gpuHistory; tint: Style.gpu; hot: bar.watch.gpuLimit
            memUsed: bar.d.gpuMemUsed ?? 0; memTotal: bar.d.gpuMemTotal ?? 0; listTitle: Lang.t("Using GPU memory"); entries: bar.d.gpuLists ? Programs.readable(bar.d.gpuPrograms, bar.d.tasks, Style.size) : null } }
        Component { id: memoryBody; MemoryPanel { d: bar.d } }
        Component { id: diskBody; DiskPanel { d: bar.d } }
        readonly property int tallest: Math.min(620, panelShell.above - 90)
        Component { id: soundBody; ControlPanel { id: sp; d: bar.d; title: Lang.t("Sound"); control: Component { Ui.SoundControl { look: sp.look; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: networkBody; ControlPanel { id: np; d: bar.d; title: Lang.t("Network"); note: bar.d.online ? "↓ " + Style.speed(bar.d.netDown) + "   ↑ " + Style.speed(bar.d.netUp) : Lang.t("No connection"); control: Component { Ui.NetworkControl { look: np.look; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: bluetoothBody; ControlPanel { id: bp; d: bar.d; title: Lang.t("Wireless devices"); control: Component { Ui.BluetoothControl { look: bp.look; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: calendarBody; CalendarPanel { d: bar.d } }
        Component { id: musicBody; MusicPanel { d: bar.d } }
        Theme { id: theme }
        Ui.NotificationPopups { look: theme; data: bar.d }
        Connections { target: bar.d; function onPlayerShown() { panelShell.close() } }
        Shell.ClipboardKey { onPressed: bar.toggle("clipboard") }
        Shell.MenuKey { onPressed: bar.toggle("launcher") }
        Component { id: notesBody; FreePanel { control: Component { Ui.NotificationList { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: clipBody; FreePanel { control: Component { Ui.ClipboardControl { look: theme; data: bar.d; maxHeight: bar.tallest; onTaken: Qt.callLater(panelShell.close) } } } }
        Component { id: devicesBody; FreePanel { control: Component { Ui.DevicesControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: backBody; ControlPanel { d: bar.d; title: Lang.t("In the background"); contentWidth: 280; control: Component { Ui.TrayControl { look: theme; data: bar.d; inPanel: true; showHidden: true; maxWidth: 300 } } } }
        Component { id: trayBody; FreePanel { side: 3; above: 3; below: 3; contentWidth: theme.menuWidth + 18; control: Component { Shell.TrayIconMenu { look: theme; data_: bar.d; key: panelShell.subject; onDone: Qt.callLater(panelShell.close) } } } }
        Component { id: programBody; Shell.ProgramMenu { look: theme; data_: bar.d; config: Plasmoid.configuration; task: panelShell.subject; onDone: Qt.callLater(panelShell.close) } }
        readonly property int pickerWidth: Math.min(840, width - 80)
        Component { id: appearanceBody; FreePanel { side: 14; contentWidth: bar.pickerWidth; control: Component { Ui.AppearanceControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: dockBody; Item { implicitWidth: theme.menuWidth + 44; implicitHeight: dm.implicitHeight + 6
            Shell.DockMenu { id: dm; x: 3; y: 3; width: parent.width - 6; focus: true; look: theme; config: Plasmoid.configuration; appearance: () => panelShell.after = { module: "appearance", piece: spot }; editDesktop: () => Plasmoid.containment.corona.editMode = true; onDone: Qt.callLater(panelShell.close)
                // one more entry, below the one for hovering
                onMenuChanged: if (menu && !menu.more) menu = Object.assign({}, menu, { more: true, entries: [menu.entries[0],
                    entry(Lang.t("System values in one piece"), { kind: "checkmark", checked: bar.grouped, trigger: () => config.systemGrouped = !config.systemGrouped }), ...menu.entries.slice(1)] }) } } }
        Ground { id: sheet; anchors.fill: parent }
        readonly property real share: sheet.tiles ? sheet.share : 0
        readonly property color tile: sheet.tile
        // right click next to the programs: our own menu instead of Plasma's
        MouseArea { id: ground; anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => { spot.x = e.x; bar.toggle("dock", spot) } Item { id: spot; width: 1; height: parent.height } }
        Instantiator {
            model: panelShell.current && bar.panels[panelShell.module] ? [panelShell.current] : []
            delegate: Panel { shell: panelShell; within: row; stay: bar.d.demo; tint: bar.panels[modelData.module][0]; content: bar.panels[modelData.module][1] }
        }

        Component { id: together; SystemPiece { dock: bar; shown: m => fit.has(m) } }
        Component {
            id: apart
            Row {
            readonly property var widths: ({ cpu: cpu.implicitWidth + 10, gpu: gpu.implicitWidth + 10, memory: mem.implicitWidth + 10, disk: disk.implicitWidth + 10 })
            spacing: 10
            Piece {
                id: cpu
                visible: fit.has("cpu")
                module: "cpu"; dock: bar; tint: Style.cpu
                Glyph { name: "cpu"; color: Style.cpu }
                Figure { text: Style.pct(bar.d.cpu) }
                Graph { Layout.preferredWidth: bar.tight ? 40 : 54; Layout.preferredHeight: 22; values: bar.d.cpuHistory; color: Style.cpu; ceiling: Math.max(25, ...(bar.d.cpuHistory || []).filter(v => Style.known(v))) }
            }
            Piece {
                id: gpu
                visible: fit.has("gpu")
                module: "gpu"; dock: bar; tint: Style.gpu
                Glyph { name: "gpu"; color: Style.gpu }
                Figure { text: Style.pct(bar.d.gpu) }
                Graph { Layout.preferredWidth: bar.tight ? 40 : 54; Layout.preferredHeight: 22; values: bar.d.gpuHistory; color: Style.gpu; ceiling: Math.max(25, ...(bar.d.gpuHistory || []).filter(v => Style.known(v))) }
            }
            Piece {
                id: mem
                visible: fit.has("memory")
                module: "memory"; dock: bar; tint: Style.memory; padLeft: 9
                Ring { Layout.preferredWidth: 30; Layout.preferredHeight: 30; value: bar.d.mem; color: Style.memory
                    Glyph { anchors.centerIn: parent; width: 15; height: 15; name: "memory"; color: Style.memory } }
                Figure { text: bar.d.memTotal > 0 ? Style.pct(bar.d.mem) : "–" }
                Figure { visible: !bar.tight; widest: "88,8 GB"; font.weight: Font.Normal; text: bar.d.memTotal > 0 && Style.known(bar.d.memUsed) ? bar.d.gb(bar.d.memUsed) : "–"; color: Style.soft; Layout.leftMargin: -2 }
            }
            Piece {
                id: disk
                visible: fit.has("disk")
                module: "disk"; dock: bar; tint: Style.disk; padLeft: 9
                Ring { Layout.preferredWidth: 30; Layout.preferredHeight: 30; value: bar.d.diskTotal > 0 ? (bar.d.diskTotal - bar.d.diskFree) / bar.d.diskTotal * 100 : NaN; color: Style.disk
                    Glyph { anchors.centerIn: parent; width: 14; height: 14; name: "disk"; color: Style.disk } }
                Figure { widest: "888 GB"; text: bar.d.diskTotal > 0 ? Style.size(bar.d.diskFree) : "–" }
                Label { text: Lang.t("free"); color: Style.soft; Layout.leftMargin: -4 }
            }
            }
        }

        Row {
            id: row
            anchors.horizontalCenter: parent.horizontalCenter
            y: 8; spacing: 10
            // the dock shows itself once the programs and the first values are there, instead of growing in view
            property bool ready: false
            readonly property bool filled: bar.tasks.length > 0 && bar.d.settled
            onFilledChanged: if (filled) reveal.restart()
            Timer { id: reveal; interval: 150; onTriggered: row.ready = true }
            Timer { interval: 2000; running: !row.ready; onTriggered: row.ready = true }
            opacity: ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.slow } }
            readonly property real others: (desks.visible ? desks.width : 0) + (tune.visible ? tune.width : 0) + (system.visible ? system.width : 0) + (back.visible ? back.width : 0) + status.width
                + spacing * ((system.visible ? 2 : 1) + (desks.visible ? 1 : 0) + (tune.visible ? 1 : 0) + (back.visible ? 1 : 0))
            readonly property real pitch: Math.max(30, Math.min(46, (bar.width - 24 - others - 76) / Math.max(1, fit.programs.length)))

            Piece {   // start and programs
                id: start
                dock: bar; padLeft: 5; padRight: 8; spacing: 0; strength: 0.02
                Item {
                    id: startButton
                    Layout.preferredWidth: 46; Layout.preferredHeight: 46
                    Accessible.role: Accessible.Button
                    Accessible.name: Lang.t("Programs")
                    Rectangle { x: 0; anchors.verticalCenter: parent.verticalCenter; width: 36; height: 36; radius: 18
                        color: bar.openModule === "launcher" ? Style.accent : Style.alpha(Style.accent, sm.containsMouse ? 0.30 : 0.18)
                        scale: sm.pressed ? 0.94 : 1
                        Behavior on color { ColorAnimation { duration: Style.fast } }
                        Behavior on scale { NumberAnimation { duration: Style.fast } }
                        Glyph { anchors.centerIn: parent; width: 22; height: 22; name: "smoke"; weight: 2; color: bar.openModule === "launcher" ? Style.ink : "#f0bd80" } }
                    MouseArea { id: sm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.toggle("launcher") }
                    Component.onCompleted: bar.register("launcher", startButton)
                }
                Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 20; color: Qt.rgba(1, 1, 1, 0.14); Layout.rightMargin: 5 }
                Repeater { model: fit.programs.length; TaskButton { required property int index; modelData: fit.programs[index] || ({}); d: bar.d; dock: bar; pitch: row.pitch } }
            }
            Piece {   // virtual desktops
                id: desks
                visible: fit.has("desktops")
                dock: bar; padLeft: 13; padRight: 13; spacing: 0; strength: 0.02
                onWheel: n => bar.d.switchDesktop(Math.max(0, Math.min(bar.d.desktopCount - 1, bar.d.currentDesktop - n)))
                Repeater {
                    model: bar.d.desktopCount
                    Item {
                        id: desk
                        required property int index
                        readonly property bool here: bar.d.currentDesktop === index
                        Layout.preferredWidth: here ? 30 : 17; Layout.preferredHeight: 46
                        Behavior on Layout.preferredWidth { NumberAnimation { duration: Style.slow; easing.type: Easing.OutCubic } }
                        Rectangle { anchors.centerIn: parent; width: parent.width - 9; height: 8; radius: 4; color: desk.here ? Style.text : Qt.rgba(1, 1, 1, km.containsMouse ? 0.58 : 0.40)
                            Behavior on color { ColorAnimation { duration: Style.fast } } }
                        MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.d.switchDesktop(desk.index) }
                    }
                }
            }
            Piece {   // music
                id: tune
                module: "music"; dock: bar; tint: Style.music; visible: fit.has("music"); padLeft: 7; padRight: 18
                readonly property int least: 7 + 32 + 10 + 112 + 18
                Tune { d: bar.d; room: 112 + fit.spare(46, 30) }
            }
            Loader { id: system; visible: ["cpu", "gpu", "memory", "disk"].some(m => fit.has(m)); sourceComponent: bar.grouped ? together : apart }
            Piece {   // programs in the background
                id: back
                dock: bar; strength: 0.02; padLeft: 9; padRight: 9; spacing: 0; visible: (bar.d.tray?.items ?? []).length > 0
                Repeater {
                    model: bar.trayItems.slice(0, bar.trayRoom).map(i => i.id)
                    Shell.TrayIcon { id: ti; required property string modelData; look: theme; data_: bar.d; key: modelData; open: panelShell.module === "tray" && panelShell.subject === modelData; Layout.preferredWidth: 30; Layout.preferredHeight: 38; onMenu: bar.toggle("tray", ti, modelData) }
                }
                Half { module: "background"; label: Lang.t("Other programs in the background"); dock: bar; side: 4; visible: (bar.d.tray?.hidden ?? []).length > 0 || bar.trayItems.length > bar.trayRoom
                    Glyph { name: "more"; color: Style.soft; width: 16; height: 16 } }
            }
            Piece {   // network, sound, clipboard, notifications, clock: several targets in one piece
                id: status
                dock: bar; tint: Style.sound; strength: 0.05; padLeft: 5; padRight: 5; spacing: 0
                onWheel: n => bar.d.setVolume(bar.d.volume + n * 5)
                Half { id: net; module: "network"; label: Lang.t("Network"); dock: bar
                    Glyph { name: bar.d.online ? "net" : "offline"; color: bar.d.online ? Style.text : Style.alarm } }
                Half { id: bt; module: "bluetooth"; label: "Bluetooth"; dock: bar; visible: bar.d.bluetooth?.available ?? false
                    Glyph { name: "bluetooth"; color: (bar.d.bluetooth?.connectedCount ?? 0) > 0 ? Style.text : Style.faint } }
                Half { id: sound; module: "sound"; label: Lang.t("Sound"); dock: bar
                    Glyph { name: bar.d.muted ? "mute" : bar.d.volume < 40 ? "low" : "volume"; color: bar.d.muted ? Style.faint : Style.text } }
                Half { id: plugged; module: "devices"; label: Lang.t("Devices"); dock: bar; visible: (bar.d.devices?.count ?? 0) > 0
                    Glyph { name: "stick" } }
                Half { id: clip; module: "clipboard"; label: Lang.t("Clipboard"); dock: bar
                    Glyph { name: "clipboard" } }
                Half { id: notes; module: "notifications"; label: Lang.t("Notifications"); dock: bar
                    Glyph { name: bar.d.notifications?.quiet ? "quiet" : "bell"; color: bar.d.notifications?.quiet ? Style.faint : Style.text
                        Rectangle { visible: (bar.d.notifications?.unread ?? 0) > 0; x: 12; y: -1; width: 9; height: 9; radius: 4.5; color: Style.accent; border.width: 1.5; border.color: "#25282c" } } }
                RowLayout {     // the computer's own battery, only a value
                    visible: bar.d.hasBattery; spacing: 6; Layout.leftMargin: 9; Layout.rightMargin: 5
                    readonly property bool low: bar.d.battery < 15 && !bar.d.charging
                    Accessible.role: Accessible.StaticText; Accessible.name: bar.d.batteryName + " " + Style.pct(bar.d.battery)
                    Parts.Battery { level: bar.d.battery; charging: bar.d.charging; color: parent.low ? Style.alarm : Style.text }
                    Figure { text: Style.pct(bar.d.battery); font.weight: Font.Medium; color: parent.low ? Style.alarm : Style.text }
                }
                Half { id: clock; module: "calendar"; label: Lang.t("Calendar"); side: 12; dock: bar
                    Label { text: bar.d.dateShort; color: Style.soft; Layout.alignment: Qt.AlignBaseline }
                    Label { text: bar.d.time; font.pixelSize: 16; font.weight: Font.DemiBold; Layout.alignment: Qt.AlignBaseline }
                }
            }
        }
    }
}
