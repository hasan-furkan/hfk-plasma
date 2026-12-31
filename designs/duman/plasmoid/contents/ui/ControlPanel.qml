import QtQuick
import "core" as Core
// A component of core/ui in Duman's panel: its rows reach into the margin, so that their icons and texts stand under the title.
PanelBody {
    id: p
    property var d
    property Component control
    readonly property int reach: look.pad
    spacing: 0
    readonly property Core.Look look: Theme {}
    Item {
        implicitWidth: 1; implicitHeight: loader.height - 8
        Loader { id: loader; x: -p.reach; y: -6; width: p.contentWidth + 2 * p.reach; focus: true; sourceComponent: p.control }
    }
}
