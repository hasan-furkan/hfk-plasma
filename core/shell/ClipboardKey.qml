import QtQuick
import org.kde.plasma.workspace.dbus as DBus
// Meta+V for our clipboard panel: ClipboardKey { onPressed: panels.toggle("clipboard") }
// The key belongs to Klipper's entry "show-on-mouse-pos", which sleeps as long as no stock clipboard applet runs. It is woken with the keys the user has set
// (flag 2 = present, keep the stored keys), so no setting changes and the stock applet finds it as it was. While that applet runs too, both answer.
Item {
    id: k
    signal pressed()
    readonly property string action: "show-on-mouse-pos"
    function wake() {
        DBus.SessionBus.asyncCall({ service: "org.kde.kglobalaccel", path: "/kglobalaccel", iface: "org.kde.KGlobalAccel", member: "setShortcut",
            arguments: [["plasmashell", action, "plasmashell", "Show Clipboard Items at Mouse Position"], [new DBus.int32(0x10000056)], new DBus.uint32(2)], signature: "(asaiu)" }, () => {}, () => {})
    }
    Timer { interval: 1500; running: true; onTriggered: k.wake() }      // after the applets of the shell have settled
    DBus.SignalWatcher {
        service: "org.kde.kglobalaccel"; path: "/component/plasmashell"; iface: "org.kde.kglobalaccel.Component"
        function dbusglobalShortcutPressed(component, name, time) { if (String(name) === k.action) k.pressed() }     // the bus hands over an object, not a plain string
        function dbusglobalShortcutReleased(component, name, time) {}
        function dbusglobalShortcutRepeated(component, name, time) {}
    }
}
