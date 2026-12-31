import QtQuick
import QtQuick.Window
import "core/shell" as Shell
// What the pieces stand on while a window reaches down to the dock: one sheet over its whole width that carries on the lowest edge of that window.
Item {
    id: g
    // two choices of the trial, see reports/WORKER-REPORT-zemin-rengi.md
    readonly property bool tiles: false      // false: the pieces stay glass; true: flat tiles in the hue of the ground
    readonly property bool carried: true     // true: every part of the edge goes on below; false: the colour of the longest part everywhere
    readonly property bool joined: edge.joined
    property bool on: false                             // joined, and the colour is there
    property real share: on ? 1 : 0                     // 0 = on the wallpaper, 1 = on the sheet
    readonly property color plain: "#1a1c1f"             // Colors:Window of colors.colors, when the edge has no colour of its own or may not be looked at
    readonly property var want: !seen.parts.length ? [{ from: 0, to: 1, colour: plain }] : carried ? seen.parts : [{ from: 0, to: 1, colour: seen.main }]
    readonly property color main: seen.parts.length ? seen.main : plain
    // a tile: the hue of the ground, dark enough for the light text on it
    readonly property color tile: { const l = 0.2126 * main.r + 0.7152 * main.g + 0.0722 * main.b, dark = l < 0.12; return dark ? Qt.tint(main, Qt.rgba(1, 1, 1, 0.05)) : Qt.hsva(Math.max(0, main.hsvHue), Math.min(0.45, main.hsvSaturation), 0.2, 1) }
    readonly property real over: Math.max(0, (Window.width - width) / 2)     // Plasma keeps a few pixels free at both ends of the panel
    Behavior on share { NumberAnimation { duration: Style.slow; easing.type: Easing.InOutQuad } }
    onJoinedChanged: { if (!joined) on = false; begin() }
    function begin() { if (joined && !on) { if (seen.settled) { set(); on = true } else hurry.start() } }
    Timer { id: hurry; interval: 150; onTriggered: if (g.joined) { g.set(); g.on = true } }
    Shell.Joined { id: edge; depth: g.height; onRetitled: seen.soon() }
    Shell.EdgeColour { id: seen; window: edge.joined ? edge.window : ""; secret: edge.secret; span: Window.width || 1920; onSettledChanged: g.begin() }

    // a new edge fades in over the old one; one that comes meanwhile waits for the end
    onWantChanged: Qt.callLater(set)
    function set() {
        if (blend.running) return
        const now = JSON.stringify(want.map(p => [p.from, p.to, String(p.colour)]))
        if (now === top.key) return
        if (share === 0) { under.show(want, now); top.show(want, now); return }
        under.show(top.parts, top.key); top.opacity = 0; top.show(want, now); blend.start()
    }
    NumberAnimation { id: blend; target: top; property: "opacity"; from: 0; to: 1; duration: Style.slow; easing.type: Easing.InOutQuad; onStopped: g.set() }
    component Sheet: Item {
        id: s
        property var parts: [{ from: 0, to: 1, colour: g.plain }]
        property string key
        function show(p, k) { parts = p; key = k }
        anchors.fill: parent
        // as sharp as in the window: a soft seam reads as a stain below the sharp one
        Repeater { model: s.parts; Rectangle { required property var modelData; x: Math.round(modelData.from * s.width); width: Math.round(modelData.to * s.width) - x; height: s.height; color: modelData.colour } }
    }
    Item {
        x: -g.over; width: g.width + 2 * g.over; height: g.height
        opacity: g.share; visible: opacity > 0; layer.enabled: g.share > 0 && g.share < 1
        Sheet { id: under } Sheet { id: top }
    }
}
