import QtQuick
// Repeater for a list a service writes anew on every change ([{id, …}]). Rows stay the same objects while their id stays, so a slider keeps its drag, a field its text and the keyboard its place.
// Delegate: `required property string key` and `readonly property var it: list.of(key)`; `it` is null for a moment when the row goes.
Repeater {
    id: r
    property var items: []
    property var map: ({})
    function of(key) { return map[key] ?? null }
    model: ListModel { id: keys }
    onItemsChanged: {
        const list = items ?? [], next = {}
        for (const e of list) next[e.id] = e
        for (let i = keys.count - 1; i >= 0; --i) if (!next[keys.get(i).key]) keys.remove(i)
        map = next
        const ids = Object.keys(next).length === list.length ? list.map(e => e.id) : [...new Set(list.map(e => e.id))]
        for (let i = 0; i < ids.length; ++i) {
            let at = i
            while (at < keys.count && keys.get(at).key !== ids[i]) ++at
            if (at >= keys.count) keys.insert(i, { key: ids[i] })
            else if (at !== i) keys.move(at, i, 1)
        }
    }
}
