import QtQuick
import org.kde.plasma.plasma5support as P5
import org.kde.taskmanager as TM
Item {
    readonly property int count: Math.max(1, info.numberOfDesktops)
    readonly property int current: Math.max(0, info.desktopIds.indexOf(info.currentDesktop))
    TM.VirtualDesktopInfo { id: info }
    P5.DataSource { id: run; engine: "executable"; onNewData: (source, data) => disconnectSource(source) }
    // the info object is read-only in QML; KWin takes the number (from 1) over D-Bus
    function go(i) { if (i >= 0 && i < count) run.connectSource("gdbus call --session -d org.kde.KWin -o /KWin -m org.kde.KWin.setCurrentDesktop " + (Math.floor(i) + 1)) }
}
