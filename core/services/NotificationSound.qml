import QtQuick
import QtMultimedia
import org.kde.plasma.plasma5support as P5
// Plays the first file of a list that exists, then says done.
// Through PipeWire's or PulseAudio's own player, because Qt calls every sound "music": the system then gives it the volume of the last music program, and a quiet song makes notifications silent.
// The volume is the one of our own setting: without restore-props = false WirePlumber would keep it for the notifications of all other programs too. Qt plays only where neither player can.
Item {
    id: p
    property var list: []
    property real volume: 1
    signal done()
    function word(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }      // a path may come from any program: one word for the shell, whatever is in it
    function command(files, volume) {
        const paths = files.map(f => word(decodeURIComponent(String(f).replace(/^file:\/\//, "")))).join(" "), v = Math.max(0, Math.min(1, volume))
        return "for f in " + paths + "; do [ -f \"$f\" ] || continue; pw-play -P '{ state.restore-props = false }' --media-role=Notification --volume=" + v.toFixed(3) + " \"$f\" 2>/dev/null || paplay --property=media.role=event --volume=" + Math.round(65536 * Math.cbrt(v)) + " \"$f\" 2>/dev/null || echo qt; exit 0; done"
    }
    function start(files, volume) { p.volume = volume; list = files.slice(); shell.connectSource(command(files, volume)) }
    function next() { if (!list.length) { done(); return } qt.active = true; qt.item.source = list.shift(); qt.item.play() }
    P5.DataSource { id: shell; engine: "executable"; onNewData: (source, data) => { disconnectSource(source); if (String(data["stdout"]).trim() === "qt") p.next(); else p.done() } }
    Loader {
        id: qt
        active: false
        sourceComponent: MediaPlayer {
            audioOutput: AudioOutput { volume: p.volume }
            onErrorOccurred: Qt.callLater(p.next)
            onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia) p.done()
        }
    }
    Timer { interval: 8000; running: true; onTriggered: p.done() }      // nothing rings longer
}
