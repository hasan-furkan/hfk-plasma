import QtQuick
import QtMultimedia
// Plays the first file of a list that exists, then says done.
Item {
    id: p
    property var list: []
    signal done()
    function start(files, volume) { out.volume = volume; list = files.slice(); next() }
    function next() { if (!list.length) { done(); return } player.source = list.shift(); player.play() }
    MediaPlayer {
        id: player
        audioOutput: AudioOutput { id: out }
        onErrorOccurred: Qt.callLater(p.next)
        onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia) p.done()
    }
    Timer { interval: 8000; running: true; onTriggered: p.done() }      // nothing rings longer
}
