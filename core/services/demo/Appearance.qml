import QtQuick
// Made-up themes; a change takes two seconds and does nothing.
Item {
    id: a
    property bool wanted: false
    property bool window: false
    property var themes: [["ada", "Ada"], ["berrak", "Berrak"], ["duman", "Duman"], ["mono", "Mono"], ["safak", "Şafak"]].map(t => ({ id: t[0], name: t[1], picture: "" }))
    property string current: "duman"
    property bool canReturn: true
    property bool known: true
    property bool broken: false
    property string target: ""
    property string state: ""
    property string step: ""
    property var failed: []
    readonly property bool busy: state === "running"
    function put(id) { if (busy) return; target = id; step = "colours"; state = "running"; end.start() }
    function forget() { state = "" }
    function refresh() {}
    Timer { id: end; interval: 2000; onTriggered: { a.current = a.target === "restore" ? "" : a.target; a.canReturn = a.current !== ""; a.state = "done" } }
}
