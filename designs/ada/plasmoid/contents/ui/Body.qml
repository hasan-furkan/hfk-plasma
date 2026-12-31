import QtQuick
import QtQuick.Layouts
// Content of a panel above its strip.
FocusScope {
    id: b
    focus: true
    property var d
    property var dock
    property real foot: 14
    default property alias content: col.data
    property alias spacing: col.spacing
    implicitHeight: col.implicitHeight + 22 + foot
    ColumnLayout { id: col; x: Style.pad; y: 22; width: b.width - 2 * Style.pad; spacing: 16 }
}
