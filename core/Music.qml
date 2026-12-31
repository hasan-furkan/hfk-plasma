import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "players.js" as P
import "services" as Services
// Whatever plays on this computer: any program or browser page that announces itself (MPRIS).
Item {
    id: m
    property bool videos: true                  // false = only music, a video is passed over
    property var players: []
    property int starts: 0
    property string picked: ""                  // chosen by hand in the panel, until a player starts to play
    readonly property var seen: players.map((p, n) => ({ id: p.name, playing: p.playing, titled: p.titled, video: p.video, fresh: p.fresh, since: p.since, order: n }))
    readonly property var chosen: { const i = P.choose(seen, videos, picked); return i < 0 ? null : players[i] }
    // all that have something to show: {id, name, icon, title, shown}, in the order they came
    readonly property var choice: players.filter((p, i) => P.shows(seen[i], videos)).map(p => ({ id: p.name, name: p.container.identity, entry: p.container.desktopEntry, icon: p.container.iconName === "emblem-music-symbolic" ? "" : p.container.iconName, title: p.title, shown: p === chosen }))
    function pick(id) { picked = id }
    readonly property var player: chosen?.container ?? null
    readonly property bool live: !!player && chosen.named
    readonly property bool playing: chosen?.playing ?? false
    // between two tracks some players tell nothing for a moment, or go and come back: the old track then stays for two seconds
    readonly property string now: live ? [chosen.title, player.artist, player.artUrl, player.length].join("\n") : ""
    property var kept: null
    readonly property var held: kept && (!player || player.objectName === kept.from) ? kept : null       // never beside the buttons of another player
    onNowChanged: if (live) { pause.stop(); kept = { from: player.objectName, title: chosen.title, artist: player.artist, art: player.artUrl, length: player.length } } else if (kept) pause.restart()
    Timer { id: pause; interval: 2000; onTriggered: m.kept = null }
    property real last: 0
    Connections { target: m.live ? m.player : null; function onPositionChanged() { m.last = m.player.position } }
    readonly property bool hasPlayer: live || !!held || playing
    readonly property string title: live ? chosen.title : held?.title ?? ""
    readonly property string artist: live ? player.artist : held?.artist ?? player?.artist ?? ""
    readonly property url art: live ? player.artUrl : held?.art ?? player?.artUrl ?? ""
    // microseconds on the bus, seconds here
    readonly property real length: Math.max(0, live || !held ? player?.length ?? 0 : held.length) / 1e6
    readonly property real elapsed: Math.max(0, Math.min(length || Infinity, (live || !held ? player?.position ?? 0 : last) / 1e6))
    // a player that does not tell its position stays at 0: after a few seconds of playing that is no position but none at all
    readonly property bool timed: length > 0 && (elapsed > 0 || !silent)
    property bool silent: false
    readonly property string track: (player?.objectName ?? "") + "\n" + title + "\n" + length
    // Without the length: that of a live stream grows. Some browsers give every track the same id, so the rest counts beside it
    readonly property string trackId: [player?.objectName ?? "", title, artist, player?.album ?? "", chosen?.trackId ?? "", chosen?.restarts ?? 0].join("\n")
    onTrackChanged: { silent = false; patience.restart() }
    onPlayingChanged: if (playing) patience.restart()
    Timer { id: patience; interval: 4500; onTriggered: m.silent = m.playing && m.elapsed === 0 }
    readonly property bool canSeek: timed && live && player.canSeek
    readonly property string shuffle: chosen?.shuffle ?? ""
    readonly property string repeat: chosen?.repeat ?? ""
    function playPause() { if (player) player.PlayPause() }
    function next() { if (player && player.canGoNext) player.Next() }
    function previous() { if (player && player.canGoPrevious) player.Previous() }
    function seekTo(s) { if (canSeek) player.position = chosen.place = Math.round(Math.max(0, Math.min(length, s)) * 1e6) }
    function toggleShuffle() { chosen?.toggleShuffle() }
    function cycleRepeat() { chosen?.cycleRepeat() }
    // brings the window of the player forward, whatever program it belongs to: a browser tells the process it runs in, not always a desktop entry
    function show() { if (!player) return; if (player.canRaise) player.Raise(); front.active = false; front.active = true }
    Loader { id: front; active: false; sourceComponent: Services.Windows { pid: m.player?.kdePid || m.player?.instancePid || 0; app: m.player?.desktopEntry ?? ""; onDone: Qt.callLater(() => front.active = false) } }
    function renew() { const list = []; for (let i = 0; i < all.count; ++i) { const o = all.objectAt(i); if (o && !o.isMultiplexer) list.push(o) } players = list }
    Instantiator {
        id: all
        model: Mpris.Mpris2Model {}
        delegate: Player { onStarted: { since = ++m.starts; m.picked = "" } }
        onObjectAdded: Qt.callLater(m.renew)
        onObjectRemoved: Qt.callLater(m.renew)
    }
    // players do not announce their position; ask only while something plays
    Timer { interval: 1000; repeat: true; running: m.playing; onTriggered: if (m.player) m.player.updatePosition() }
}
