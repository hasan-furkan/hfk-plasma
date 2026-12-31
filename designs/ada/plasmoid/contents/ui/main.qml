import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "core" as Core
import "core/ui" as Ui
import "core/shell" as Shell
import "core/ui/parts" as Parts
import "core/i18n.js" as Lang
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    signal asked()
    Connections { target: Plasmoid; function onActivated() { root.asked() } }    // Meta key, when the dock is the launcher
    fullRepresentation: Item {
        id: bar
        Layout.fillWidth: true; Layout.fillHeight: true
        readonly property int lead: height - Style.unit - below
        readonly property int below: 12
        readonly property int side: 20
        property bool ready: false
        // Shell decides what is open; the panels in `growing` grow out of their piece, menus are free-standing popups above the dock
        readonly property string openModule: growing.includes(panelShell.module) ? panelShell.module : ""
        readonly property string menuOf: panelShell.module === "program" ? panelShell.subject?.id ?? "" : ""
        property string hoverModule: ""
        readonly property var d: data_
        readonly property var tasks: d.tasks || []
        readonly property real screenX: Screen.virtualX + (ready ? mapToItem(null, 0, 0).x : 0)
        readonly property real screenY: Screen.virtualY + Screen.height - height
        // one width for all neighbours: then the next piece, pushed aside by an open panel, lies exactly where its own panel will be, and stays under the hand
        readonly property int wide: 360
        // twice as much for the system; on a narrow screen what lies free between programs and signs. The music stays under the hand while its neighbour is open
        readonly property int systemWide: Math.max(wide, Math.min(540, width - side - room(ending) - 2 * air - beforePrograms - fit.programs.length * fit.least - 12))
        readonly property int launcherWide: 5 * 108 + 2 * 20
        readonly property var growing: ["launcher", "system", "music", "network", "bluetooth", "sound", "devices", "clipboard", "notifications", "calendar"]
        // asked one by one: as one object the width of the system, which follows from the others, would lead back to all of them
        function panelWidth(m) { return !growing.includes(m) ? 0 : m === "system" ? systemWide : m === "launcher" ? launcherWide : wide }
        readonly property var bodies: ({ launcher: launcherBody, system: systemBody, music: musicBody, sound: soundBody, calendar: calendarBody,
            network: networkBody, bluetooth: bluetoothBody, devices: devicesBody, clipboard: clipBody, notifications: notesBody })
        readonly property var menus: ({ program: programBody, tray: trayBody, background: backBody, dock: dockBody, appearance: appearanceBody })
        Core.Data { id: data_; demo: Plasmoid.configuration.demo; wantProcesses: bar.openModule === "system"; openPanel: panelShell.module }
        // on a narrow screen pieces are left out, see core/shell/Fit.qml. Counted with every piece at rest
        Shell.Fit {
            id: fit
            readonly property int one: Style.unit + Style.gap
            readonly property int ends: ["calendar", "battery", "back"].reduce((n, m) => n - (bar.ending.includes(m) ? 1 : 0), bar.ending.length)      // round ones that always stay
            tasks: bar.tasks; least: 30
            room: bar.width - bar.beforePrograms - 12 - Style.gap - 2 * bar.air - bar.side - ends * one - calendar.rest - Style.gap - (battery.known ? battery.goal + Style.gap : 0) - (back.known ? 12 + 32 + Style.gap : 0)
            widths: ({ desktops: desks.count > 1 ? desks.count * 14 + 38 + Style.gap : 0, music: bar.d.hasPlayer ? 50 + 112 + 20 + Style.gap : 0, tray: Math.min(5, back.shown.length) * 34, cpu: bar.dialWidths.cpu + 6 + Style.gap, gpu: bar.d.hasGpu ? bar.dialWidths.gpu : 0, memory: bar.dialWidths.memory, disk: bar.dialWidths.disk })
        }
        function shows(part) { return fit.has(part) }
        readonly property var dialWidths: ({ cpu: 92, gpu: 92, memory: 92, disk: 142 })       // fixed, so that the dock stands still while the values change
        readonly property real titleRoom: 112 + fit.spare(44, 30)
        readonly property Shell.SystemGroup group: Shell.SystemGroup { shell: panelShell }
        Theme { id: theme }
        Theme { id: round; radius: 18 }           // discs behind the icons of the background programs
        Theme { id: capsule; grooveSize: 20 }     // sliders like the volume above them

        // opening and closing
        Shell.Shell {
            id: panelShell
            hoverOpen: Plasmoid.configuration.hoverOpen ?? true
            onCurrentChanged: {         // openModule follows a moment later
                const m = current?.module ?? ""
                bar.hoverModule = ""
                if (bar.growing.includes(m) && bar.has(m) < 0) live.append({ module: m })
            }
            // a panel closed by hand shrinks and its neighbours glide back under the resting pointer: none of them may open now
            onOverChanged: if (Date.now() < bar.quietUntil) hushed = over
        }
        property real quietUntil: 0
        property point hand: Qt.point(-99, -99)        // last known place of the pointer, also while it is over a panel
        HoverHandler { onPointChanged: if (hovered) bar.hand = point.position }
        ListModel { id: live }             // panels on screen: the open one and those still shrinking
        function has(m) { for (let i = 0; i < live.count; ++i) if (live.get(i).module === m) return i; return -1 }
        function toggle(m, item, subject) { const was = panelShell.current; group.toggle(m, item, subject); if (was && !panelShell.current) quietUntil = Date.now() + 600 }
        function close() { if (!panelShell.current) return; panelShell.close(); quietUntil = Date.now() + 600 }
        Instantiator {
            model: live
            delegate: PanelWindow {
                dock: bar; shell: panelShell; body: bar.bodies[module]
                Component.onCompleted: start()
                onFinished: Qt.callLater(m => { const i = bar.has(m); if (i >= 0 && bar.openModule !== m) live.remove(i) }, module)
            }
        }
        Instantiator {
            model: panelShell.current && bar.menus[panelShell.module] ? [panelShell.current] : []
            delegate: Shell.Popup { shell: panelShell; within: middleOfDock; stay: bar.d.demo; content: bar.menus[modelData.module] }
        }
        Item { id: middleOfDock; x: bar.side - 10; width: parent.width - 2 * x; height: parent.height }
        Connections { target: root; function onAsked() { bar.toggle("launcher") } }
        Connections { target: bar.d; function onPlayerShown() { bar.close() } }
        Shell.ClipboardKey { onPressed: bar.toggle("clipboard") }
        Shell.MenuKey { onPressed: bar.toggle("launcher") }
        Ui.NotificationPopups { look: theme; data: bar.d }

        // where everything stands: only goals are computed here, the pieces travel to them
        readonly property var pieces: ({ launcher: launcher, music: music, system: system, back: back, network: network, bluetooth: bluetooth, sound: sound, devices: devices, clipboard: clipboard, notifications: notifications, calendar: calendar, battery: battery })
        readonly property var hub: ["music", "system"].filter(m => pieces[m].known)
        // on a narrow screen an open panel needs the room of its neighbours: they step aside until it closes
        readonly property var middle: {
            const programsEnd = beforePrograms + fit.programs.length * fit.least + 12, desksEnd = programsEnd + (desks.goal ? Style.gap + desks.goal : 0)
            const free = width - side - room(ending) - 2 * air - (openModule === "launcher" ? Math.max(desksEnd, side + launcherWide) : desksEnd)
            let list = hub
            for (const m of ["system", "music"]) { if (room(list) <= free) break; if (m !== openModule && m !== hoverModule) list = list.filter(n => n !== m) }
            return list
        }
        readonly property var ending: ["calendar", "battery", "notifications", "clipboard", "devices", "sound", "bluetooth", "network", "back"].filter(m => m === "devices" ? devices.known : m === "bluetooth" ? bluetooth.known : m === "back" ? back.known : m === "battery" ? battery.known : true)
        function room(list) { return list.reduce((sum, m) => sum + pieces[m].goal + Style.gap, -Style.gap) }
        function widest(list) { return Math.ceil(Math.max(0, ...list.map(m => pieces[m].natural))) }
        readonly property real wideRight: widest(ending.filter(m => !["calendar", "back", "battery"].includes(m)))         // widened pieces are equally wide, for the same reason as the panels
        readonly property int air: 24                              // between the groups
        readonly property real middleRest: hub.reduce((sum, m) => sum + pieces[m].rest + Style.gap, -Style.gap)
        readonly property real beforePrograms: side + Style.unit + Style.gap
        readonly property real spare: width - beforePrograms - 12 - Style.gap - desks.goal - air - room(middle) - air - room(ending) - Style.gap - side      // for the programs
        readonly property int pitch: Math.max(30, Math.min(44, Math.floor(spare / Math.max(1, fit.programs.length))))
        property real shownPitch: pitch
        Behavior on shownPitch { enabled: bar.ready; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
        readonly property real leftEnd: openModule === "launcher" ? Math.max(desks.goalEnd, side + launcherWide) : desks.goalEnd
        readonly property var places: {
            const p = {}
            let x = width - side + Style.gap
            for (const m of ending) { x -= Style.gap + pieces[m].goal; p[m] = x }
            let at = Math.max(leftEnd + air, Math.min((width - middleRest) / 2, x - air - room(middle)))
            for (const m of middle) { p[m] = Math.round(at); at += pieces[m].goal + Style.gap }
            p.launcher = side
            for (const m in pieces) if (!(m in p)) p[m] = Math.round(Math.max(side, Math.min(at, width - side - panelWidth(m))))      // left out now, but its panel can be open
            return p
        }
        function goalX(m) { return places[m] || 0 }

        // widening: a short wait, so that a cursor passing over the dock does not stir it
        property string under: ""
        function point(m, on) { if (on) under = m; else if (under === m) under = ""; pause.restart() }
        Timer { id: pause; interval: bar.under ? 70 : 160; onTriggered: if (!bar.openModule) bar.hoverModule = bar.under }
        onOpenModuleChanged: if (!openModule) pause.restart()

        // a popup shown while the dock is still loading loses its position
        readonly property string wanted: Plasmoid.configuration.openModule
        onWantedChanged: starter.restart()
        Timer { id: starter; interval: 1500; onTriggered: { if (bar.wanted.startsWith("hover:")) bar.hoverModule = bar.wanted.slice(6); else if (bar.wanted && bar.openModule !== bar.wanted) bar.toggle(bar.wanted) } }
        Timer { interval: 400; running: true; onTriggered: { bar.ready = true; if (bar.wanted) starter.restart() } }

        // right click beside the pieces, or on one: our own menu instead of Plasma's
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => { if (e.button === Qt.LeftButton) return bar.close(); spot.x = e.x; bar.toggle("dock", spot) } Item { id: spot; width: 1; height: parent.height } }

        component Dial: Island {      // a piece that shows its head, widens on hover and opens a panel
            id: dial
            dock: bar
            readonly property bool wide: bar.hoverModule === module && !["music", "system"].includes(module)       // these two always say what they have to say
            readonly property bool taken: bar.openModule === module
            property bool known: true          // there is something to show
            readonly property real natural: face.fullWidth
            readonly property real rest: face.headWidth
            goal: taken ? bar.panelWidth(module) : !wide ? face.headWidth : module === "calendar" ? Math.ceil(natural) : face.mirrored ? bar.wideRight : natural
            // a piece that comes in waits until its neighbours have made room, so that none ever lies over another
            readonly property bool wanted: known && (!bar.hub.includes(module) || bar.middle.includes(module))
            property bool arrived: false
            onWantedChanged: { arrived = wanted && !bar.ready; if (wanted && bar.ready) arrival.restart() }
            Timer { id: arrival; interval: Style.move + 20; onTriggered: { dial.arrived = dial.wanted; appear.restart() } }
            NumberAnimation { id: appear; target: dial; property: "opacity"; from: 0; to: 1; duration: Style.quick }
            visible: wanted && arrived && !gone
            Component.onCompleted: { arrived = wanted; panelShell.register(module, dial) }
            x: bar.goalX(module)
            gone: bar.covered.includes(module)
            onHoveredChanged: bar.point(module, hovered)
            Accessible.name: face.facts.name + " " + face.facts.value
            Strip { id: face; width: parent.width; spare: dial.wide && !dial.taken ? Math.max(0, dial.goal - dial.natural) / 2 : 0;  module: dial.module; d: bar.d; dock: bar
                reveal: dial.wide || dial.taken ? 1 : 0
                Behavior on reveal { enabled: bar.ready; NumberAnimation { duration: dial.wide ? Style.move : Style.quick; easing.type: Easing.OutCubic } } }
        }
        // pieces whose panel window has drawn itself over them
        function cover(m, on) { covered = covered.filter(c => c !== m).concat(on ? [m] : []) }
        property var covered: []

        Dial { id: launcher; module: "launcher" }
        Island {   // programs
            id: programs
            dock: bar; action: false
            x: bar.side + Style.unit + Style.gap
            goal: Math.round(fit.programs.length * bar.pitch) + 12
            visible: bar.tasks.length > 0
            Row { x: 6; Repeater { model: fit.programs; Program { d: bar.d; dock: bar; pitch: bar.shownPitch } } }
        }
        Island {   // virtual desktops: dots at rest, numbers under the cursor
            id: desks
            readonly property bool wide: bar.hoverModule === "desks"
            readonly property int count: Math.max(1, bar.d.desktopCount || 1)
            readonly property real goalEnd: visible ? x_ + goal : x_ - Style.gap
            readonly property real x_: programs.visible ? bar.side + Style.unit + 2 * Style.gap + programs.goal : programs.x
            dock: bar; action: false; x: x_; visible: fit.has("desktops")
            goal: !visible ? 0 : wide ? count * 34 + 14 : count * 14 + 14 + 24
            onHoveredChanged: bar.point("desks", hovered)
            onWheel: n => bar.d.switchDesktop(Math.max(0, Math.min(count - 1, bar.d.currentDesktop - n)))
            Row {
                x: desks.wide ? 7 : 12
                Behavior on x { enabled: bar.ready; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
                Repeater {
                    model: desks.count
                    Item {
                        id: desk
                        required property int index
                        readonly property bool here: bar.d.currentDesktop === index
                        width: desks.wide ? 34 : here ? 28 : 14; height: Style.unit
                        Behavior on width { enabled: bar.ready; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
                        Rectangle {
                            anchors.centerIn: parent; radius: height / 2
                            width: desks.wide ? 30 : desk.here ? 22 : 7; height: desks.wide ? 30 : 7
                            color: desk.here ? (desks.wide ? Style.accent : Style.text) : desks.wide ? (over.containsMouse ? "#4a4b50" : "#323338") : "#6b6c71"
                            Behavior on width { enabled: bar.ready; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
                            Behavior on height { enabled: bar.ready; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: Style.quick } }
                            T { anchors.centerIn: parent; visible: opacity > 0; opacity: desks.wide ? 1 : 0; text: desk.index + 1; font.family: Style.figure; font.weight: Font.Medium; color: desk.here ? Style.ink : Style.text
                                Behavior on opacity { NumberAnimation { duration: Style.quick } } }
                        }
                        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { bar.close(); bar.d.switchDesktop(desk.index) }
                            Accessible.role: Accessible.Button; Accessible.name: Lang.t("Desktop {n}", { n: desk.index + 1 }) }
                    }
                }
            }
        }
        Dial { id: music; module: "music"; known: fit.has("music") }
        Dial { id: system; module: "system"; known: bar.group.parts.some(m => fit.has(m)) }
        Island {   // programs in the background: up to five icons, the others behind the arrow
            id: back
            readonly property int room: fit.has("tray") ? 5 : 0
            readonly property var shown: bar.d.tray?.shown ?? []
            readonly property bool more: (bar.d.tray?.hidden ?? []).length > 0 || shown.length > room
            readonly property bool known: (bar.d.tray?.items ?? []).length > 0
            dock: bar; action: false; visible: known
            x: bar.goalX("back"); goal: 12 + Math.min(room, shown.length) * 34 + (more ? 32 : 0)
            Row {
                x: 6
                Repeater {
                    model: back.shown.slice(0, back.room).map(i => i.id)
                    Shell.TrayIcon { id: ti; required property string modelData; look: round; data_: bar.d; key: modelData; size: 20; width: 34; height: Style.unit; open: panelShell.module === "tray" && panelShell.subject === modelData; onMenu: bar.toggle("tray", ti, modelData) }
                }
                Item {
                    id: others
                    visible: back.more; width: 32; height: Style.unit
                    Rectangle { anchors.centerIn: parent; width: 32; height: 32; radius: 16; color: panelShell.module === "background" ? "#424348" : om.containsMouse ? "#34353a" : "#0034353a"; Behavior on color { ColorAnimation { duration: Style.quick } } }
                    Glyph { anchors.centerIn: parent; name: "more"; color: Style.soft }
                    MouseArea { id: om; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.toggle("background") }
                    Accessible.role: Accessible.Button; Accessible.name: Lang.t("Other programs in the background")
                    Component.onCompleted: panelShell.register("background", others)
                }
            }
        }
        Dial { id: network; module: "network" }
        Dial { id: bluetooth; module: "bluetooth"; known: bar.d.bluetooth?.available ?? false }
        Dial { id: devices; module: "devices"; known: (bar.d.devices?.count ?? 0) > 0 }
        Dial { id: clipboard; module: "clipboard" }
        Dial { id: notifications; module: "notifications" }
        Dial { id: sound; module: "sound"; onWheel: n => bar.d.setVolume(bar.d.volume + n * 5) }
        Dial { id: calendar; module: "calendar" }
        Island {   // the computer's own battery: only a value, no panel
            id: battery
            readonly property bool known: bar.d.hasBattery
            readonly property color tint: bar.d.battery < 15 && !bar.d.charging ? Style.alarm : Style.text
            dock: bar; action: false; visible: known
            x: bar.goalX("battery"); goal: Math.ceil(share.implicitWidth) + 62
            Accessible.name: bar.d.batteryName + " " + Style.pct(bar.d.battery)
            Parts.Battery { x: 16; anchors.verticalCenter: parent.verticalCenter; level: bar.d.battery; charging: bar.d.charging; color: battery.tint }
            T { id: share; x: 46; anchors.verticalCenter: parent.verticalCenter; text: Style.pct(bar.d.battery); font.weight: Font.DemiBold; color: battery.tint }
        }

        Component { id: launcherBody; LauncherPanel { d: bar.d; dock: bar; look: theme; tallest: panelShell.above } }
        Component { id: systemBody; SystemPanel { d: bar.d; dock: bar } }
        Component { id: musicBody; MusicPanel { d: bar.d; dock: bar } }
        Component { id: soundBody; SoundPanel { d: bar.d; dock: bar; look: capsule } }
        Component { id: calendarBody; CalendarPanel { d: bar.d; dock: bar } }
        readonly property int tallest: Math.min(600, panelShell.above - 40)
        Component { id: networkBody; ControlBody { control: Component { Ui.NetworkControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: bluetoothBody; ControlBody { control: Component { Ui.BluetoothControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: devicesBody; ControlBody { control: Component { Ui.DevicesControl { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        Component { id: clipBody; ControlBody { control: Component { Ui.ClipboardControl { look: theme; data: bar.d; maxHeight: bar.tallest; onTaken: Qt.callLater(bar.close) } } } }
        Component { id: notesBody; ControlBody { control: Component { Ui.NotificationList { look: theme; data: bar.d; maxHeight: bar.tallest } } } }
        // menus: the frame of the desktop theme has 10 px of its own
        Component { id: programBody; Shell.ProgramMenu { look: theme; data_: bar.d; config: Plasmoid.configuration; pad: 0; task: panelShell.subject; onDone: Qt.callLater(panelShell.close) } }
        Component { id: trayBody; Shell.TrayIconMenu { look: theme; data_: bar.d; key: panelShell.subject; onDone: Qt.callLater(panelShell.close) } }
        Component { id: backBody; Item { implicitWidth: 300; implicitHeight: bg.implicitHeight; Ui.TrayControl { id: bg; width: parent.width; focus: true; look: round; data: bar.d; inPanel: true; showHidden: true; maxWidth: 300 } } }
        readonly property int pickerWidth: Math.min(840, width - 80)
        Component { id: appearanceBody; Item { implicitWidth: bar.pickerWidth; implicitHeight: ac.implicitHeight + 8; Ui.AppearanceControl { id: ac; y: 4; focus: true; width: parent.width; look: theme; data: bar.d; maxHeight: bar.tallest } } }
        Component { id: dockBody; Item { implicitWidth: theme.menuWidth + 44; implicitHeight: dm.implicitHeight
            Shell.DockMenu { id: dm; width: parent.width; focus: true; look: theme; config: Plasmoid.configuration; appearance: () => panelShell.after = { module: "appearance", piece: spot }; editDesktop: () => Plasmoid.containment.corona.editMode = true; onDone: Qt.callLater(panelShell.close) } } }
    }
}
