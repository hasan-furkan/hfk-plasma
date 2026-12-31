import QtQuick
import org.kde.plasma.plasmoid
import "i18n.js" as Lang
// Shared data for every design. The property and function names are the contract (see CONTRACT.md); designs only read them.
// Every service lives in its own file behind a Loader: one that is missing leaves its neutral value (0, NaN, "" or an empty list).
QtObject {
    id: d
    property bool demo: false            // true in previews: values the isolated session cannot have (music, volume, network, tasks) are made up
    // time
    property date now: new Date()
    readonly property string time: Lang.time(now)
    readonly property string dateShort: Lang.dayShort(now)
    readonly property string dateLong: Lang.dayLong(now)
    readonly property string greeting: now.getHours() < 6 ? Lang.t("Good night") : now.getHours() < 12 ? Lang.t("Good morning") : now.getHours() < 18 ? Lang.t("Good afternoon") : Lang.t("Good evening")
    // system: percentages 0..100, sizes in bytes, temperatures in °C (NaN = unknown); histories hold the last 60 samples: one every 3 s, every second while a panel that shows them is open
    property real cpu: sys.item?.cpu ?? 0
    property real cpuTemp: sys.item?.cpuTemp ?? NaN
    property var cpuHistory: sys.item?.cpuHistory ?? []
    property bool hasGpu: sys.item?.hasGpu ?? false               // a card that is awake and tells its load; without it a design shows no such piece and closes the gap
    property real gpu: sys.item?.gpu ?? 0
    property real gpuTemp: sys.item?.gpuTemp ?? NaN
    property var gpuHistory: sys.item?.gpuHistory ?? []
    property real gpuMemUsed: sys.item?.gpuMemUsed ?? 0
    property real gpuMemTotal: sys.item?.gpuMemTotal ?? 0         // 0 = unknown: then a design hides it
    readonly property real gpuMem: gpuMemTotal > 0 ? gpuMemUsed / gpuMemTotal * 100 : 0
    property bool gpuLists: sys.item?.gpuLists ?? false           // gpuPrograms can be known at all
    property var gpuPrograms: sys.item?.gpuPrograms ?? []         // [{name, bytes}], only while the panel "gpu" or "system" is open
    property real memUsed: sys.item?.memUsed ?? 0
    property real memTotal: sys.item?.memTotal ?? 0
    readonly property real mem: memTotal > 0 ? memUsed / memTotal * 100 : 0
    property real diskFree: sys.item?.diskFree ?? 0
    property real diskTotal: sys.item?.diskTotal ?? 0
    readonly property bool hasBattery: !isNaN(battery)
    property real battery: sys.item?.battery ?? NaN               // 0..100 of the computer's own battery, NaN = there is none: then a design hides it
    property bool charging: sys.item?.charging ?? false           // on the mains
    readonly property string batteryName: charging ? Lang.t("Battery, plugged in") : Lang.t("Battery")
    readonly property bool settled: memTotal > 0 && diskTotal > 0 && (sys.item?.settled ?? true)      // every piece knows whether it exists: a dock may show itself
    property var topMemory: top.item?.topMemory ?? []
    property var topCpu: top.item?.topCpu ?? []
    property bool wantProcesses: false   // a design sets it while a panel that lists processes is open
    property string openPanel: ""        // a design sets it to the open panel (its openModule value), "" when all are closed: that panel gets a value every second, everything else rests
    // sound, network, music
    property real volume: sound?.volume ?? (demo ? fake.volume : 0)
    property bool muted: sound?.muted ?? (demo && fake.muted)
    function setVolume(v) { if (sound) sound.setVolume(v); else if (demo) fake.volume = Math.max(0, Math.min(100, v)) }
    function toggleMute() { if (sound) sound.toggleMute(); else if (demo) fake.muted = !fake.muted }
    property bool online: network?.online ?? demo
    property string networkName: network?.name ?? (demo ? "Home" : "")
    property real netDown: sys.item?.netDown ?? 0    // bytes per second
    property real netUp: sys.item?.netUp ?? 0
    property bool hasPlayer: demo || (music.item?.hasPlayer ?? false)
    property bool playing: demo ? fake.playing : music.item?.playing ?? false
    property string trackTitle: demo ? "Still Water" : music.item?.title ?? ""
    property string trackId: music.item?.trackId ?? ""                     // changes with the track and with the player
    property string trackArtist: demo ? "Elin Vale" : music.item?.artist ?? ""
    property url trackArt: demo ? "" : music.item?.art ?? ""
    // where the track is. A radio tells no length and some players no position: then trackTimed is false and a design shows neither line nor time
    property real trackLength: demo ? 230 : music.item?.length ?? 0        // seconds, 0 = unknown
    property real trackElapsed: demo ? 84 : music.item?.elapsed ?? 0       // seconds
    property bool trackTimed: demo || (music.item?.timed ?? false)
    readonly property real trackPosition: trackTimed ? Math.max(0, Math.min(1, trackElapsed / trackLength)) : 0    // 0..1
    readonly property string trackTime: trackTimed ? minutes(trackElapsed) : ""            // "1:24"
    readonly property string trackTotal: trackTimed ? minutes(trackLength) : ""            // "3:50", never shorter than trackTime
    readonly property string trackTimes: trackTimed ? trackTime + " / " + trackTotal : ""
    function playPause() { if (demo) fake.playing = !fake.playing; else music.item?.playPause() }
    function nextTrack() { music.item?.next() }
    function previousTrack() { music.item?.previous() }
    // the players that have something to show: [{id, name, icon, title, shown}]; with more than one the panel lets choose (core/shell/PlayerRow.qml)
    property var players: demo ? [] : (music.item?.choice ?? []).map(p => Object.assign({}, p, { icon: tasks.find(t => t.id.replace(/\.desktop$/, "") === p.entry)?.icon ?? (p.icon || p.entry) }))
    function pickPlayer(id) { music.item?.pick(id) }
    signal playerShown()                 // the window of the player comes forward: a dock closes its panel
    function showPlayer() { music.item?.show(); playerShown() }
    property bool canSeek: demo || (music.item?.canSeek ?? false)          // the player lets the track be moved, and its length is known
    function seekTo(seconds) { if (demo) trackElapsed = seconds; else music.item?.seekTo(seconds) }
    property string shuffle: demo ? "off" : music.item?.shuffle ?? ""      // "off", "on"; "" = the player does not have it: then no sign
    property string repeat: demo ? "all" : music.item?.repeat ?? ""        // "off", "all", "one"; "" as above
    function toggleShuffle() { if (demo) shuffle = shuffle === "on" ? "off" : "on"; else music.item?.toggleShuffle() }
    function cycleRepeat() { if (demo) repeat = { off: "all", all: "one", one: "off" }[repeat]; else music.item?.cycleRepeat() }
    // programs: pinned ones first, then other running ones
    property var tasks: demo ? fake.tasks : taskList.item?.tasks ?? []
    function activateTask(id) { taskList.item?.activate(id) }         // start, bring forward, or minimise when already in front
    function closeTask(id) { taskList.item?.close(id) }                // all windows of the program
    function newWindow(id) { taskList.item?.newWindow(id) }
    // launcher: apps filtered by appQuery
    property string appQuery: ""
    property var apps: demo && !(programs.item?.all.length > 0) ? fake.tasks.filter(a => Lang.fold(a.name).includes(Lang.fold(appQuery))) : programs.item?.found ?? []
    function launchApp(id) { programs.item?.launch(id) }
    // virtual desktops
    property int desktopCount: demo ? 4 : desktops.item?.count ?? 1
    property int currentDesktop: demo ? fake.currentDesktop : desktops.item?.current ?? 0
    function switchDesktop(i) { if (demo) fake.currentDesktop = i; else desktops.item?.go(i) }
    // helpers
    function gb(bytes) { return Lang.number(bytes / 1073741824, 1) + " GB" }
    function minutes(s) {                // 84 -> "1:24", 3723 -> "1:02:03"
        s = Math.max(0, Math.floor(s))
        const two = n => String(n).padStart(2, "0"), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60
        return (h ? h + ":" + two(m) : m) + ":" + two(s % 60)
    }
    // "now" moves once a minute, exactly on the minute; every second only while the calendar panel is open
    property Timer clock: Timer {
        interval: 1000; running: true
        onTriggered: d.tick()
    }
    onOpenPanelChanged: { tick(); if (openPanel === "appearance") appearanceLoader.active = true }
    function tick() {
        now = new Date()
        clock.interval = openPanel === "calendar" ? 1000 : 60010 - now.getTime() % 60000
        clock.restart()
    }
    // services of core/services, used by the components of core/ui: the service itself, or null when its file or its KDE module is missing.
    // In demo mode the file of the same name in core/services/demo is loaded instead: same names, made-up values, nothing real is touched.
    readonly property var sound: soundLoader.item
    readonly property var network: networkLoader.item
    readonly property var bluetooth: bluetoothLoader.item
    readonly property var tray: trayLoader.item
    readonly property var notifications: notificationsLoader.item
    readonly property var clipboard: clipboardLoader.item
    readonly property var devices: devicesLoader.item
    readonly property var session: sessionLoader.item            // lock, sleep, log out, restart, shut down
    readonly property var appearance: appearanceLoader.item      // the picker; loaded when its panel opens for the first time
    function serviceFile(name) { return (demo ? "services/demo/" : "services/") + name + ".qml" }
    readonly property Loader soundLoader: Loader { source: d.serviceFile("Sound") }
    readonly property Loader networkLoader: Loader { source: d.serviceFile("Network") }
    readonly property Loader bluetoothLoader: Loader { source: d.serviceFile("Bluetooth") }
    readonly property Loader trayLoader: Loader { source: d.serviceFile("Tray") }
    readonly property Loader notificationsLoader: Loader { source: d.serviceFile("Notifications") }
    readonly property Loader clipboardLoader: Loader { source: d.serviceFile("Clipboard") }
    readonly property Loader devicesLoader: Loader { source: d.serviceFile("Devices") }
    readonly property Loader sessionLoader: Loader { source: d.serviceFile("Session") }
    readonly property var choices: choicesLoader.item            // what holds for all themes at once: choices.videos, choices.setVideos(on)
    readonly property Loader choicesLoader: Loader { source: d.serviceFile("Choices") }
    readonly property Loader appearanceLoader: Loader { active: false; source: d.serviceFile("Appearance") }
    // sources; not part of the contract
    readonly property Demo fake: Demo {}
    readonly property Loader sys: Loader { source: "System.qml"
        Binding { target: d.sys.item; property: "fast"; value: d.wantProcesses || ["system", "cpu", "gpu", "memory", "disk", "sound", "network"].includes(d.openPanel); when: d.sys.item !== null }
        Binding { target: d.sys.item; property: "gpuOpen"; value: d.openPanel === "gpu" || d.openPanel === "system"; when: d.sys.item !== null }
        Binding { target: d.sys.item; property: "diskOpen"; value: d.openPanel === "disk" || d.openPanel === "system"; when: d.sys.item !== null }
        // a timer stands still during suspend; put the clock right soon after waking up
        Connections { target: d.sys.item; function onSampled() { if (Math.floor(Date.now() / 60000) !== Math.floor(d.now.getTime() / 60000)) d.tick() } } }
    readonly property Loader top: Loader { source: "TopPrograms.qml"
        Binding { target: d.top.item; property: "wanted"; value: d.wantProcesses; when: d.top.item !== null }
        Binding { target: d.top.item; property: "threads"; value: d.sys.item?.threads ?? 1; when: d.top.item !== null } }
    readonly property Loader programs: Loader { source: "Apps.qml"
        Binding { target: d.programs.item; property: "query"; value: d.appQuery; when: d.programs.item !== null } }
    readonly property Loader music: Loader { active: !d.demo; source: "Music.qml"
        Binding { target: d.music.item; property: "videos"; value: d.choices?.videos ?? true; when: d.music.item !== null } }
    readonly property Loader desktops: Loader { active: !d.demo; source: "Desktops.qml" }
    readonly property Loader taskList: Loader { active: !d.demo; source: "Tasks.qml"
        Binding { target: d.taskList.item; property: "pinned"; value: d.Plasmoid.configuration?.pinned ?? []; when: d.taskList.item !== null }
        Binding { target: d.taskList.item; property: "appsById"; value: d.programs.item?.byId ?? ({}); when: d.taskList.item !== null }
        Binding { target: d.taskList.item; property: "appsReady"; value: d.programs.item?.ready ?? false; when: d.taskList.item !== null } }
}
