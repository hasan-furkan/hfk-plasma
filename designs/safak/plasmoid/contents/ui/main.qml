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
        readonly property var d: store
        readonly property var tasks: d.tasks || []
        readonly property var trayItems: d.tray?.shown ?? []
        readonly property int trayRoom: fit.has("tray") ? 5 : 0       // icons in the dock, the rest is one click away
        // rough width of everything at its best; above it launcher and clock lose a little margin, before the programs move together
        readonly property bool tight: 1480 - (d.hasGpu ? 0 : 133) + (d.hasBattery ? 74 : 0) + tasks.length * 48 + (d.hasPlayer ? 195 : 0) + Math.min(5, trayItems.length) * 30 > width - 24
        // on a narrow screen pieces are left out, see core/shell/Fit.qml
        Shell.Fit {
            id: fit
            readonly property int gap: row.spacing
            tasks: bar.tasks; least: 32
            room: bar.width - 24 - 12 - start.width - links.width - papers.width - clock.width - 4 * gap - ((bar.d.tray?.items ?? []).length ? 14 + 28 + gap : 0)
            widths: ({ desktops: bar.d.desktopCount > 1 ? Math.ceil(bar.d.desktopCount / 2) * 27 + 26 + gap : 0, music: bar.d.hasPlayer ? tune.least + gap : 0, tray: Math.min(5, bar.trayItems.length) * 30,
                cpu: system.widths.cpu + gap, gpu: bar.d.hasGpu ? system.widths.gpu : 0, memory: system.widths.memory, disk: system.widths.disk })
        }
        Core.Data { id: store; demo: Plasmoid.configuration.demo; openPanel: bar.openModule; wantProcesses: bar.openModule === "system" }

        function register(m, item) { panelShell.register(m, item) }
        function toggle(m, item, subject) { group.toggle(m, item, subject) }
        readonly property Shell.SystemGroup group: Shell.SystemGroup { shell: panelShell }
        function close() { panelShell.close() }
        Shell.Shell { id: panelShell; hoverOpen: Plasmoid.configuration.hoverOpen ?? true }
        readonly property string wanted: Plasmoid.configuration.openModule
        onWantedChanged: starter.restart()
        Timer { id: starter; interval: 1500; running: bar.wanted !== ""; onTriggered: if (bar.wanted) bar.toggle(bar.wanted) }

        readonly property var bodies: ({ launcher: launcherBody, system: systemBody, sound: soundBody, calendar: calendarBody, music: musicBody,
            network: networkBody, bluetooth: bluetoothBody, notifications: notesBody, clipboard: clipBody, devices: devicesBody, background: backBody, tray: trayBody, program: programBody, dock: dockBody, appearance: appearanceBody })
        Component { id: launcherBody; LauncherPanel { d: bar.d; dock: bar; look: theme; tallest: panelShell.above } }
        Component { id: systemBody; SystemPanel { d: bar.d; part: bar.group.part } }
        Component { id: soundBody; SoundPanel { d: bar.d; control: Component { Ui.SoundControl { look: theme; data: bar.d; volumeRow: false; maxHeight: bar.tallest - 180 } } } }
        Component { id: calendarBody; CalendarPanel { d: bar.d } }
        Component { id: musicBody; MusicPanel { d: bar.d } }
        readonly property int tallest: Math.min(720, panelShell.above - 30)
        Theme { id: theme }
        Component { id: networkBody; HeroPanel {
            readonly property var here: (bar.d.network?.networks ?? []).find(n => n.state === "on") ?? null
            title: Lang.t("Network"); note: bar.d.online ? "↓ " + Style.speed(bar.d.netDown) + "   ↑ " + Style.speed(bar.d.netUp) : ""
            figure: bar.d.online ? bar.d.networkName || Lang.t("Connected") : Lang.t("No connection"); size: figure.length > 7 ? 34 : 54
            value: !bar.d.online ? NaN : here ? here.signal : 100       // Wi-Fi: how strong it is
            control: Component { Ui.NetworkControl { look: theme; data: bar.d; maxHeight: bar.tallest - 150 } } } }
        Component { id: bluetoothBody; HeroPanel {
            readonly property var near: (bar.d.bluetooth?.known ?? []).find(k => k.state === "on") ?? null
            readonly property int many: bar.d.bluetooth?.connectedCount ?? 0
            title: Lang.t("Wireless devices"); note: near && near.battery >= 0 ? Lang.t("Battery {percent}", { percent: Style.pct(near.battery) }) : ""
            figure: !(bar.d.bluetooth?.on ?? false) ? Lang.t("Off") : many ? String(many) : Lang.t("No device connected"); unit: many ? Lang.t("connected") : ""; size: many || !(bar.d.bluetooth?.on ?? false) ? 54 : 34
            value: !many ? NaN : near && near.battery >= 0 ? near.battery : 100
            control: Component { Ui.BluetoothControl { look: theme; data: bar.d; maxHeight: bar.tallest - 150 } } } }
        Component { id: notesBody; FreePanel { control: Component { Ui.NotificationList { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: clipBody; FreePanel { control: Component { Ui.ClipboardControl { look: theme; data: bar.d; maxHeight: bar.tallest; onTaken: Qt.callLater(panelShell.close) } } } }
        Component { id: devicesBody; FreePanel { control: Component { Ui.DevicesControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: backBody; FreePanel { title: Lang.t("In the background"); contentWidth: 300; control: Component { Ui.TrayControl { look: theme; data: bar.d; inPanel: true; showHidden: true; maxWidth: 300 } } } }
        Component { id: trayBody; FreePanel { plain: true; contentWidth: theme.menuWidth; control: Component { Shell.TrayIconMenu { look: theme; data_: bar.d; key: panelShell.subject; onDone: Qt.callLater(panelShell.close) } } } }
        Component { id: programBody; Shell.ProgramMenu { look: theme; data_: bar.d; config: Plasmoid.configuration; task: panelShell.subject; onDone: Qt.callLater(panelShell.close) } }
        readonly property int pickerWidth: Math.min(840, width - 80)
        Component { id: appearanceBody; FreePanel { contentWidth: bar.pickerWidth; control: Component { Ui.AppearanceControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: dockBody; FreePanel { plain: true; contentWidth: theme.menuWidth + 40; control: Component { Shell.DockMenu { look: theme; config: Plasmoid.configuration; appearance: () => panelShell.after = { module: "appearance", piece: spot }; editDesktop: () => Plasmoid.containment.corona.editMode = true; onDone: Qt.callLater(panelShell.close) } } } }
        Ui.NotificationPopups { look: theme; data: bar.d }
        Connections { target: bar.d; function onPlayerShown() { panelShell.close() } }
        Shell.ClipboardKey { onPressed: bar.toggle("clipboard") }
        Shell.MenuKey { onPressed: bar.toggle("launcher") }
        // right click beside the programs: our own menu instead of Plasma's
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => { spot.x = e.x; bar.toggle("dock", spot) } Item { id: spot; width: 1; height: parent.height } }
        Instantiator {
            model: panelShell.current && bar.bodies[panelShell.module] ? [panelShell.current] : []
            delegate: Panel { shell: panelShell; within: row; stay: bar.d.demo; body: bar.bodies[modelData.module] }
        }

        Row {
            id: row
            x: Math.round((bar.width - width) / 2); y: 6; spacing: 8
            // shown once the programs and the first values are there, instead of growing in view
            property bool ready: false
            readonly property bool filled: bar.tasks.length > 0 && bar.d.settled
            onFilledChanged: if (filled) reveal.restart()
            Timer { id: reveal; interval: 150; onTriggered: row.ready = true }
            Timer { interval: 2000; running: !row.ready; onTriggered: row.ready = true }
            opacity: ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.slow } }
            readonly property real rest: { let s = 0; for (const c of children) if (c.visible && c !== programs) s += c.width + spacing; return s }
            readonly property real pitch: Math.max(32, Math.min(48, Math.floor((bar.width - 24 - rest - 12) / Math.max(1, fit.programs.length))))

            Piece { id: start; module: "launcher"; label: Lang.t("Programs"); dock: bar; pad: bar.tight ? 10 : 14; Mark { y: 14 } }
            Piece {
                id: programs
                dock: bar; pad: 6; visible: bar.tasks.length > 0
                Row { Repeater { model: fit.programs; TaskButton { d: bar.d; dock: bar; pitch: row.pitch } } }
            }
            Piece {   // the desktops as small screens, two rows
                dock: bar; pad: 13; label: Lang.t("Desktops"); visible: fit.has("desktops")
                onWheel: n => bar.d.switchDesktop(Math.max(0, Math.min(bar.d.desktopCount - 1, bar.d.currentDesktop - n)))
                Grid {
                    y: 11; rows: 2; flow: Grid.TopToBottom
                    Repeater { model: bar.d.desktopCount
                        Item {
                            id: desk
                            required property int index
                            readonly property bool here: bar.d.currentDesktop === index
                            width: 27; height: 17
                            Accessible.role: Accessible.Button; Accessible.name: Lang.t("Desktop {n}", { n: index + 1 })
                            Rectangle { anchors.centerIn: parent; width: 22; height: 13; radius: 4
                                color: Qt.rgba(0.72, 0.82, 1, dm.containsMouse ? 0.62 : 0.46)
                                Behavior on color { ColorAnimation { duration: Style.fast } }
                                Rectangle { anchors.fill: parent; radius: 4; opacity: desk.here ? 1 : 0
                                    Behavior on opacity { NumberAnimation { duration: Style.slow } }
                                    gradient: Gradient { GradientStop { position: 0; color: "#d79a92" } GradientStop { position: 1; color: "#f8cfa9" } } } }
                            MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.d.switchDesktop(desk.index) }
                        } }
                }
            }
            Piece {
                id: tune
                module: "music"; label: Lang.t("Music"); dock: bar; pad: 9; padRight: 17; visible: fit.has("music")
                readonly property int least: 9 + 49 + 112 + 17
                Tune { d: bar.d; room: 112 + fit.spare(48, 30) }
            }
            SystemPiece { id: system; dock: bar; visible: visibles.length > 0; shown: m => fit.has(m) }
            Piece {   // programs in the background
                dock: bar; pad: 7; label: Lang.t("Programs in the background"); visible: (bar.d.tray?.items ?? []).length > 0
                Row {
                    y: 9
                    Repeater {
                        model: bar.trayItems.slice(0, bar.trayRoom).map(i => i.id)
                        Shell.TrayIcon { id: ti; required property string modelData; look: theme; data_: bar.d; key: modelData; open: panelShell.module === "tray" && panelShell.subject === modelData; onMenu: bar.toggle("tray", ti, modelData) }
                    }
                    Item {
                        id: more
                        visible: (bar.d.tray?.hidden ?? []).length > 0 || bar.trayItems.length > bar.trayRoom
                        width: 28; height: 38
                        Accessible.role: Accessible.Button; Accessible.name: Lang.t("Other programs in the background")
                        Rectangle { anchors.centerIn: parent; width: 28; height: 32; radius: 10; color: bar.openModule === "background" ? theme.press : mm.containsMouse ? theme.hover : "transparent"; Behavior on color { ColorAnimation { duration: Style.fast } } }
                        Glyph { anchors.centerIn: parent; width: 16; height: 16; name: "more"; color: Style.soft }
                        MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.toggle("background") }
                        Component.onCompleted: bar.register("background", more)
                    }
                }
            }
            // one horizon cut into segments: each has its own light, which means "connected", the level, or "something new"
            Row {
                id: links
                spacing: 2
                Piece { module: "network"; label: Lang.t("Network"); dock: bar; pad: 11; corners: [17, 5, 5, 17]; value: bar.d.online ? 100 : NaN; strength: 0.7
                    Glyph { y: 18; name: bar.d.online ? "net" : "offline"; color: bar.d.online ? Style.text : Style.alarm } }
                Piece { id: bt; module: "bluetooth"; label: "Bluetooth"; dock: bar; pad: 11; corners: [5, 5, 5, 5]; visible: bar.d.bluetooth?.available ?? false
                    readonly property bool linked: (bar.d.bluetooth?.connectedCount ?? 0) > 0
                    value: linked ? 100 : NaN; strength: 0.7
                    Glyph { y: 18; name: "bluetooth"; color: bt.linked ? Style.text : Style.faint } }
                Piece { module: "sound"; label: Lang.t("Sound"); dock: bar; pad: 11; corners: bar.d.hasBattery ? [5, 5, 5, 5] : [5, 17, 17, 5]; value: bar.d.muted ? 0 : bar.d.volume
                    onWheel: n => bar.d.setVolume(bar.d.volume + n * 5)
                    Glyph { y: 18; name: bar.d.muted ? "mute" : bar.d.volume < 40 ? "low" : "volume"; color: bar.d.muted ? Style.soft : Style.text } }
                Piece { id: power; label: bar.d.batteryName + " " + Style.pct(bar.d.battery); dock: bar; pad: 11; corners: [5, 17, 17, 5]; visible: bar.d.hasBattery; value: bar.d.battery       // only a value, no panel
                    readonly property color tint: bar.d.battery < 15 && !bar.d.charging ? Style.alarm : Style.text
                    Parts.Battery { y: 22; level: bar.d.battery; charging: bar.d.charging; color: power.tint }
                    Label { x: 30; y: 19; text: Style.pct(bar.d.battery); font.weight: Font.Medium; color: power.tint } }
            }
            Row {
                id: papers
                spacing: 2
                Piece { id: plugged; module: "devices"; label: Lang.t("Devices"); dock: bar; pad: 11; corners: [17, 5, 5, 17]; visible: (bar.d.devices?.count ?? 0) > 0
                    readonly property var drive: (bar.d.devices?.items ?? []).find(i => i.mounted && i.total > 0 && i.free >= 0) ?? null
                    value: drive ? (1 - drive.free / drive.total) * 100 : NaN
                    Glyph { y: 18; name: "stick" } }
                Piece { module: "clipboard"; label: Lang.t("Clipboard"); dock: bar; pad: 11; corners: plugged.visible ? [5, 5, 5, 5] : [17, 5, 5, 17]
                    Glyph { y: 18; name: "clipboard" } }
                Piece { id: notes; module: "notifications"; label: Lang.t("Notifications"); dock: bar; pad: 11; corners: [5, 17, 17, 5]
                    readonly property bool fresh: (bar.d.notifications?.unread ?? 0) > 0
                    value: fresh ? 100 : NaN
                    Glyph { y: 18; name: bar.d.notifications?.quiet ? "quiet" : "bell"; color: notes.fresh ? "#ffe0c6" : bar.d.notifications?.quiet ? Style.soft : Style.text } }
            }
            Piece {   // date and time; the light is how much of the day has passed
                id: clock
                module: "calendar"; label: Lang.t("Calendar"); dock: bar; pad: bar.tight ? 14 : 18
                value: (bar.d.now.getHours() * 60 + bar.d.now.getMinutes()) / 14.4
                Reading { id: hello; word: Lang.weekday(bar.d.now); value: "" ; minimum: day.implicitWidth
                    Label { id: day; y: 26; text: Lang.dayMonth(bar.d.now); font.pixelSize: 15 } }
                Label { x: hello.width + 20; y: 10; text: bar.d.time; font.pixelSize: 28; font.weight: Font.Light }
            }
        }
    }
}
