import QtQuick
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.workspace.dbus as DBus
import "players.js" as P
// One player of the session, with what Plasma's list does not tell: when it started, the address of the track and whether that is a video.
QtObject {
    id: p
    required property var container
    required property bool isMultiplexer
    signal started()                            // it has begun to play
    readonly property bool playing: container.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string name: container.objectName
    readonly property string title: container.track || P.fileName(url)
    readonly property bool named: title !== ""
    // between two tracks a player can have no title, or be stopped, for a moment: it is still there, and has not started anew
    property bool blink: false
    readonly property bool titled: named || blink
    onNamedChanged: if (named) { blink = false; gap.stop() } else { blink = true; gap.restart() }
    readonly property Timer gap: Timer { interval: 1900; onTriggered: p.blink = false }      // shorter than the pause of Music.qml, so that another player can take over without a hole
    property int since: 0
    property bool fresh: false                  // playing, or paused for less than a minute
    readonly property Timer stale: Timer { interval: 60000; onTriggered: p.fresh = false }
    property real halted: 0
    property string url: ""
    property string trackId: ""                 // the player's own name for the track, "" = it has none
    // the position has gone back to the start: another track, or the same one anew
    property int restarts: 0
    property real place: 0                      // the last one told, or the one we have asked for ourselves
    readonly property real position: container.position
    onPositionChanged: { const back = place - position; place = position; if (back > 1e6 && position < 3e6) ++restarts }
    property real picture: 0
    readonly property bool video: P.isVideo({ url: url, album: container.album, picture: picture, types: container.supportedMimeTypes })
    onPlayingChanged: {
        if (playing) { stale.stop(); fresh = true; if (Date.now() - halted > 1900) started(); halted = 0 }
        else { stale.restart(); halted = container.playbackStatus === Mpris.PlaybackStatus.Stopped ? Date.now() : 0 }
    }
    Component.onCompleted: if (!isMultiplexer) { if (playing) { fresh = true; started() } read() }
    // the address and the id of the track are not in the list, and two tracks can be alike in everything that is
    readonly property DBus.SignalWatcher metadata: DBus.SignalWatcher {
        busType: DBus.BusType.Session; enabled: !p.isMultiplexer; service: "org.mpris.MediaPlayer2." + p.container.objectName; path: "/org/mpris/MediaPlayer2"; iface: "org.freedesktop.DBus.Properties"
        function dbusPropertiesChanged(iface, changed, gone) { if (String(iface) === "org.mpris.MediaPlayer2.Player" && changed && "Metadata" in changed) p.read() }
    }
    readonly property string track: container.track + "\n" + container.artUrl + "\n" + container.length
    onTrackChanged: if (!isMultiplexer) { picture = 0; read() }
    property int asks: 0                        // only the last question counts, whatever becomes of the ones before
    function read() {
        const n = ++asks
        DBus.SessionBus.asyncCall({ service: "org.mpris.MediaPlayer2." + container.objectName, path: "/org/mpris/MediaPlayer2", iface: "org.freedesktop.DBus.Properties", member: "Get",
            arguments: ["org.mpris.MediaPlayer2.Player", "Metadata"], signature: "(ss)" }, r => {
                if (n !== p.asks) return
                const u = r.value?.["xesam:url"], t = r.value?.["mpris:trackid"], id = String(t?.value ?? t ?? "")
                p.url = String(u?.value ?? u ?? ""); p.trackId = id === "/org/mpris/MediaPlayer2/TrackList/NoTrack" ? "" : id
            }, () => { if (n === p.asks) p.url = p.trackId = "" })
    }
    // the shape of the cover, from the picture itself
    readonly property Image cover: Image { source: p.isMultiplexer ? "" : p.container.artUrl; asynchronous: true
        onStatusChanged: p.picture = status === Image.Ready && implicitHeight > 0 ? implicitWidth / implicitHeight : 0 }

    // shuffle and repeat: "" = the player does not have it, or has turned a change down
    property bool noShuffle: false
    property bool noRepeat: false
    readonly property int toldShuffle: container.shuffle       // it does change, only later than we waited
    onToldShuffleChanged: noShuffle = false
    readonly property int toldRepeat: container.loopStatus
    onToldRepeatChanged: noRepeat = false
    readonly property string shuffle: noShuffle || container.shuffle === Mpris.ShuffleStatus.Unknown ? "" : container.shuffle === Mpris.ShuffleStatus.On ? "on" : "off"
    readonly property string repeat: noRepeat ? "" : ({ [Mpris.LoopStatus.None]: "off", [Mpris.LoopStatus.Playlist]: "all", [Mpris.LoopStatus.Track]: "one" })[container.loopStatus] ?? ""
    property string hopedShuffle: ""             // what the last clicks asked for; "" = nothing
    property string hopedRepeat: ""
    function toggleShuffle() { if (!shuffle) return; const to = shuffle !== "on"; hopedShuffle = to ? "on" : "off"; container.shuffle = to ? Mpris.ShuffleStatus.On : Mpris.ShuffleStatus.Off; answer.restart() }
    function cycleRepeat() {
        if (!repeat) return
        const to = { off: "all", all: "one", one: "off" }[repeat]
        hopedRepeat = to
        container.loopStatus = { off: Mpris.LoopStatus.None, all: Mpris.LoopStatus.Playlist, one: Mpris.LoopStatus.Track }[to]; answer.restart()
    }
    readonly property Timer answer: Timer { interval: 1500; onTriggered: {
        if (p.hopedShuffle && p.shuffle !== p.hopedShuffle) p.noShuffle = true
        if (p.hopedRepeat && p.repeat !== p.hopedRepeat) p.noRepeat = true
        p.hopedShuffle = p.hopedRepeat = "" } }
}
