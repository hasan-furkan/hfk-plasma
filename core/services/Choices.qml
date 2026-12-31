import QtCore
import QtQuick
// What the person has chosen for all themes at once. Kept beside the pinned programs, so it survives a change of theme and an update.
// The picker can be a window of its own, another process: the folder is watched, and a dock follows at once.
Item {
    id: c
    property bool videos: true                  // the music piece also shows videos
    function setVideos(on) { videos = on; kept.setValue("videos", on); kept.sync() }
    readonly property string folder: String(StandardPaths.writableLocation(StandardPaths.GenericDataLocation)) + "/hfk-plasma"
    function read() { kept.sync(); videos = String(kept.value("videos", true)) !== "false" }
    Settings { id: kept; location: c.folder + "/choices.conf" }
    // written once at the start, and only then watched: a folder that is not there cannot be
    Component.onCompleted: { if (kept.value("videos") === undefined) { kept.setValue("videos", true); kept.sync() } read(); watch.active = true }
    // without the module nothing is watched; the setting then holds from the next start of the dock
    Loader { id: watch; active: false; source: "Watch.qml"; onLoaded: { item.changed.connect(c.read); item.folder = c.folder } }
}
