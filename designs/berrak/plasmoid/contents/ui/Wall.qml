import QtQuick
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5
// Which picture lies behind the glass: the setting "wallpaper" of this widget, otherwise the desktop's own setting (read only).
// Read at start and whenever a panel opens; empty = plain dark glass.
Item {
    id: w
    property string source: ""
    property int tries: 0
    readonly property real screenW: Screen.width
    readonly property real screenH: Screen.height
    readonly property string fixed: Plasmoid.configuration.wallpaper || ""
    readonly property string command: "f=$(sed -n 's/^Image=//p' \"${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc\" 2>/dev/null | head -n 1); f=${f#file://}; "
        + "[ -d \"$f\" ] && { d=$f/contents/images_dark; [ -d \"$d\" ] || d=$f/contents/images; f=$d/$(ls -S \"$d\" | head -n 1); }; [ -f \"$f\" ] && printf %s \"$f\""
    P5.DataSource {
        id: run
        engine: "executable"
        onNewData: (name, data) => {
            disconnectSource(name)
            const path = String(data["stdout"] || "").trim()
            if (path) w.source = "file://" + path
        }
    }
    function look() { if (fixed) source = fixed.startsWith("/") ? "file://" + fixed : fixed; else run.connectSource(command) }
    onFixedChanged: look()
    Component.onCompleted: look()
    Timer { interval: 700; repeat: true; running: w.source === "" && w.tries < 8; onTriggered: { w.tries++; w.look() } }
}
