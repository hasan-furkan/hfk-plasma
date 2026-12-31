import QtQuick
// Thick clear glass, computed once per size and place: every pixel looks through a rounded edge at the wallpaper behind it
// (Snell, index 1.5, a little dispersion), then the lit edge is added. The result is a still picture and costs nothing afterwards.
// The work is done by glass.js on a thread of its own; Wall.qml hands it the wallpaper and keeps the last pictures, so that a panel opened again has its edge at once.
Item {
    id: c
    property var wall                 // Wall.qml
    property real originX: 0          // place on the screen
    property real originY: 0
    property real radius: 20
    property real bevel: 13           // width of the curved edge
    property real depth: 20           // thickness under it
    property bool rimOnly: false      // panels frost their middle themselves
    readonly property string paper: wall && wall.settled ? "for " + wall.paper : ""    // empty = not known yet
    onPaperChanged: again.restart()
    onWidthChanged: again.restart()
    onHeightChanged: again.restart()
    onOriginXChanged: again.restart()
    onOriginYChanged: again.restart()
    Component.onCompleted: again.restart()
    Component.onDestruction: if (wall) wall.forget(c)
    readonly property Timer again: Timer { interval: 30; onTriggered: c.ask() }
    property var parts: []            // {x, y, w, h, url}
    Repeater { model: c.parts; Image { required property var modelData; x: modelData.x; y: modelData.y; width: modelData.w; height: modelData.h; source: modelData.url; cache: false; smooth: false } }
    property string waiting: ""       // the glass that is being made; a change in between is asked for when it is here
    function name() { return [paper, originX, originY, Math.round(width), Math.round(height), radius, bevel, depth, rimOnly].join("|") }
    function ask() {
        const w = Math.round(width), h = Math.round(height), id = name()
        if (!paper || waiting || w < 4 || h < 4) return
        waiting = id
        wall.glass({ id: id, stamp: wall.paper, x: originX, y: originY, w: w, h: h, radius: radius, bevel: bevel, depth: depth, rimOnly: rimOnly }, c)
    }
    function got(m) {
        waiting = ""
        if (Math.round(width) === m.w && Math.round(height) === m.h) parts = m.parts
        if (name() !== m.id) again.restart()
    }
    opacity: parts.length ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 130 } }
}
