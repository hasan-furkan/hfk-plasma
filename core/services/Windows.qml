import QtQuick
import org.kde.taskmanager as TM
// Brings a program's window forward: programs asked over D-Bus may not raise themselves on Wayland. Lives only for a few seconds after such a click.
Item {
    id: w
    property int pid: 0                 // look for the window of this process …
    property string app: ""             // … or of this desktop entry
    signal done()
    property bool grace: true           // first look: a window that is there but hidden behind others gets a moment to raise itself
    function look() {
        const R = TM.AbstractTasksModel
        let best = null, top = -1, exact = false       // other instances of the program have the same desktop entry: they count only when the process has no window
        if (pid) for (let i = 0; i < windows.count && !exact; ++i) exact = !!windows.data(windows.index(i, 0), R.IsWindow) && windows.data(windows.index(i, 0), R.AppPid) === pid
        for (let i = 0; i < windows.count; ++i) {
            const at = windows.index(i, 0), get = r => windows.data(at, r)
            if (!get(R.IsWindow) || !(exact ? get(R.AppPid) === pid : app && String(get(R.AppId)).replace(/\.desktop$/, "") === app)) continue
            if (get(R.IsActive)) { done(); return }
            const order = get(R.StackingOrder) + (get(R.IsDemandingAttention) ? 1e6 : 0)
            if (order > top) { top = order; best = at }
        }
        if (best && !grace) { windows.requestActivate(best); done() }
    }
    TM.TasksModel { id: windows; groupMode: TM.TasksModel.GroupDisabled; sortMode: TM.TasksModel.SortDisabled; filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false; filterHidden: false; onCountChanged: soon.restart() }
    Timer { id: soon; interval: 120; running: true; onTriggered: w.look() }
    Timer { interval: 350; running: true; onTriggered: { w.grace = false; w.look() } }
    Timer { interval: 4000; running: true; onTriggered: w.done() }
}
