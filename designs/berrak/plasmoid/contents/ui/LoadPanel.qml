import QtQuick
import "core/i18n.js" as Lang
// Processor and graphics card in the system panel: the figure stands in front of its own history, which runs from edge to edge.
PanelBody {
    id: p
    property real value: NaN
    property real temp: NaN
    property var history: []
    property int tall: 148
    property var entries: null        // null: nothing to list, the panel ends with the graph
    note: Style.deg(temp)
    tail: entries === null ? 0 : 22
    Item {
        width: p.inner; height: p.tall
        Graph { x: 1 - p.side; width: p.implicitWidth - 2; y: 52; height: p.tall - 52; floor: 24; values: p.history
            ceiling: Math.max(20, ...(p.history || []).filter(v => Style.known(v))) * 1.05 }
        Hero { value: Style.num(p.value); unit: "%"; unitFirst: Lang.percentFirst() }
    }
    ProgramList { visible: p.entries !== null; width: p.inner; heading: Lang.t("Highest CPU use"); entries: p.entries || [] }
}
