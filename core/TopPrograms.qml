import QtQuick
import org.kde.ksysguard.process as Process
import "i18n.js" as Lang
// Programs using most memory and processor. The model reads /proc inside the process every 2 s, and only while enabled.
Item {
    id: t
    property bool wanted: false
    property int threads: 1
    property var topMemory: []
    property var topCpu: []

    onWantedChanged: if (!wanted) { topMemory = []; topCpu = [] }

    // the model keeps reading /proc even when it is not enabled, so it exists only while wanted
    Loader {
        id: source
        active: t.wanted
        sourceComponent: Process.ApplicationDataModel { enabledAttributes: ["appName", "iconName", "menuId", "memory", "usage"] }
    }
    Timer { interval: 2000; repeat: true; running: t.wanted; onTriggered: t.refresh() }
    Timer { interval: 600; running: t.wanted; onTriggered: t.refresh() }   // first list soon after the panel opens

    // without a desktop file the model gives an id such as "com.example.Player"
    function readable(name) {
        if (/^[\w-]+(\.[\w-]+){2,}$/.test(name)) name = name.replace(/\.desktop$/, "").split(".").pop()
        return name.charAt(0).toUpperCase() + name.slice(1)
    }
    function refresh() {
        const model = source.item
        if (!model) return
        const role = Process.ProcessDataModel.Value, attrs = model.enabledAttributes, col = {}
        for (let i = 0; i < attrs.length; ++i) col[attrs[i]] = i
        const sum = {}
        for (let r = 0; r < model.rowCount(); ++r) {
            const get = name => model.data(model.index(r, col[name]), role)
            const name = readable(String(get("appName") || ""))
            if (!name) continue
            const e = sum[name] || (sum[name] = { name: name, icon: "", memory: 0, cpu: 0 })
            e.icon = e.icon || String(get("iconName") || "")
            e.memory += (Number(get("memory")) || 0) * 1024
            e.cpu += (Number(get("usage")) || 0) / threads
        }
        const all = Object.values(sum)
        const top = (key, min, text) => all.filter(e => e[key] >= min).sort((a, b) => b[key] - a[key]).slice(0, 6)
            .map(e => ({ name: e.name, icon: e.icon || "application-x-executable", value: text(e[key]), amount: e[key] }))
        topMemory = top("memory", 1048576, Lang.size)
        topCpu = top("cpu", 0.05, v => Lang.percent(v, v < 1 ? 1 : 0))
    }
}
