import QtQuick
import QtQuick.Window
import org.kde.kwindowsystem as KW
import org.kde.taskmanager as TM
// Does a window stand on the dock over its whole width? `joined` is true while one on this screen, desktop and activity is maximised, or reaches from edge to edge and down to the dock. Draws nothing.
//   Item { id: bar; Joined { id: edge; depth: bar.height } … opacity: edge.joined ? 1 : 0 }
// Listens to the window list and works only when something in it changes that matters here; titles, for example, do not.
Item {
    id: j
    property real depth: 0                      // height of the dock
    property bool joined: false
    property string window: ""                  // id of the uppermost window that stands on the dock, for EdgeColour.qml; empty while none may be looked at
    property bool secret: false                 // that window is excluded from capture
    signal retitled()                           // it has another title: often another page
    readonly property rect screen: Qt.rect(Screen.virtualX, Screen.virtualY, Screen.width, Screen.height)
    readonly property bool bare: KW.KWindowSystem.showingDesktop        // "show desktop": the windows are hidden, but not minimised
    onScreenChanged: soon.restart()
    onDepthChanged: soon.restart()
    onBareChanged: soon.restart()

    function get(row, role) { return windows.data(windows.index(row, 0), role) }
    // no function inside the loop: see edge.js
    function look() {
        const R = TM.AbstractTasksModel
        let found = false, top = -1, height = -1
        for (let i = 0; i < windows.count; ++i) {
            if (!get(i, R.IsWindow)) continue
            if (get(i, R.IsFullScreen)) {
                if (get(i, R.IsActive)) { window = ""; return joined }     // it covers the dock: nothing changes behind it, so nothing moves when it ends
                found = true
                continue
            }
            if (!get(i, R.IsMaximized) && !reaches(get(i, R.Geometry))) continue
            found = true
            if (get(i, R.StackingOrder) > height) { height = get(i, R.StackingOrder); top = i }
        }
        secret = top >= 0 && !!get(top, R.IsExcludedFromCapture)
        window = top >= 0 && !bare && !secret ? String(get(top, R.WinIdList)[0] ?? "") : ""
        return found && !bare
    }
    function reaches(g) { return !!g && g.x <= screen.x + 1 && g.x + g.width >= screen.x + screen.width - 1 && Math.abs(g.y + g.height - (screen.y + screen.height - depth)) <= 1 }
    function settle() {
        const now = look()
        if (now === joined) leaving.stop()
        else if (now) { leaving.stop(); joined = true }
        else if (!leaving.running) leaving.start()
    }
    // One change arrives as several messages. Leaving waits a little longer: one maximised window may be taking the place of another.
    Timer { id: soon; interval: 25; running: true; onTriggered: j.settle() }
    Timer { id: leaving; interval: 90; onTriggered: j.joined = j.look() }

    TM.VirtualDesktopInfo { id: desktops }
    TM.ActivityInfo { id: activities }
    TM.TasksModel {
        id: windows
        groupMode: TM.TasksModel.GroupDisabled; sortMode: TM.TasksModel.SortDisabled
        filterByVirtualDesktop: true; virtualDesktop: desktops.currentDesktop
        filterByActivity: true; activity: activities.currentActivity
        filterByScreen: true; screenGeometry: j.screen
        filterMinimized: true
        readonly property var matters: { const R = TM.AbstractTasksModel; return [R.IsMaximized, R.IsFullScreen, R.IsActive, R.Geometry, R.ScreenGeometry, R.StackingOrder, R.IsExcludedFromCapture] }
        onDataChanged: (from, to, roles) => {
            if (roles?.includes(Qt.DisplayRole) && j.window && String(windows.data(from, TM.AbstractTasksModel.WinIdList)?.[0] ?? "") === j.window) j.retitled()
            if (!roles?.length || roles.some(r => matters.includes(r))) soon.restart()
        }
        onCountChanged: soon.restart()
        onRowsInserted: soon.restart()
        onRowsRemoved: soon.restart()
        onModelReset: soon.restart()
    }
}
