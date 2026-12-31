import QtQuick
import org.kde.plasma.workspace.dbus as DBus
// The Windows key (or whatever is set for "Activate Application Launcher") for our launcher: MenuKey { onPressed: panels.toggle("launcher") }
// Plasma holds the key itself and only looks for its own start menus in the panels; the dock listens to the key's signal, so no setting changes.
Item {
    id: k
    signal pressed()
    DBus.SignalWatcher {
        service: "org.kde.kglobalaccel"; path: "/component/plasmashell"; iface: "org.kde.kglobalaccel.Component"
        function dbusglobalShortcutPressed(component, name, time) { if (String(name) === "activate application launcher") k.pressed() }
        function dbusglobalShortcutReleased(component, name, time) {}
        function dbusglobalShortcutRepeated(component, name, time) {}
    }
}
