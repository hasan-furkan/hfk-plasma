import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
// Processor and graphics card.
PanelBody {
    id: p
    property real value
    property real temp
    property var history: []
    property color tint
    property var entries: null
    property string listTitle: Lang.t("Highest CPU use")
    property int hot: 90                 // °C
    property real memUsed: 0             // memory of the graphics card, 0 = unknown
    property real memTotal: 0
    readonly property real memShare: memTotal > 0 ? memUsed / memTotal * 100 : NaN
    readonly property var clean: (history || []).filter(v => Style.known(v))
    readonly property real peak: clean.length ? Math.max(...clean) : NaN
    readonly property real mean: clean.length ? clean.reduce((a, b) => a + b, 0) / clean.length : NaN
    readonly property int ceiling: !(peak > 18) ? 20 : peak <= 45 ? 50 : 100
    RowLayout {
        Layout.fillWidth: true; Layout.topMargin: -4
        spacing: 10
        Label { text: Style.pct(p.value); font.pixelSize: 46; font.weight: Font.Light; font.letterSpacing: -1; Layout.preferredHeight: 50 }
        Label { text: Lang.t("in use"); color: Style.soft; font.pixelSize: 15; Layout.alignment: Qt.AlignBottom; Layout.bottomMargin: 8; Layout.fillWidth: true }
        ColumnLayout {
            visible: Style.known(p.temp); spacing: 0; Layout.alignment: Qt.AlignBottom; Layout.bottomMargin: 6
            Label { text: Style.known(p.temp) ? Style.deg(p.temp) + "C" : "–"; font.pixelSize: 18; font.weight: Font.Medium; color: p.temp >= p.hot ? Style.alarm : Style.text; Layout.alignment: Qt.AlignRight }
            Label { text: Lang.t("temperature"); font.pixelSize: 13; color: Style.faint; Layout.alignment: Qt.AlignRight }
        }
    }
    Item {
        Layout.fillWidth: true; Layout.preferredHeight: 112
        Repeater {
            model: 3
            Item {
                required property int index
                width: parent.width; y: index * 48 + 6
                Rectangle { width: parent.width - 42; height: 1; color: Qt.rgba(1, 1, 1, parent.index === 2 ? 0.16 : 0.07) }
                Label { anchors.right: parent.right; y: -9; font.pixelSize: 12; color: Style.faint; text: Style.pct(p.ceiling * (2 - parent.index) / 2) }
            }
        }
        Graph { x: 0; y: 6; width: parent.width - 42; height: 97; values: p.history; color: p.tint; ceiling: p.ceiling; stroke: 2; dot: true }
    }
    Label { text: Lang.t("Average {percent}", { percent: Style.pct(p.mean) }) + "   ·   " + Lang.t("Highest {percent}", { percent: Style.pct(p.peak) }); font.pixelSize: 13; color: Style.soft; Layout.topMargin: -8 }
    Rectangle { visible: p.entries !== null || p.memTotal > 0; Layout.fillWidth: true; height: 1; color: Style.line }
    ColumnLayout {
        visible: p.memTotal > 0; Layout.fillWidth: true; spacing: 7
        RowLayout {
            Label { text: Lang.t("GPU memory"); color: Style.soft; Layout.fillWidth: true }
            Label { text: Style.size(p.memUsed) + " / " + Style.size(p.memTotal); font.weight: Font.Medium; color: p.memShare > 90 ? Style.alarm : Style.text }
        }
        Meter { Layout.fillWidth: true; value: p.memShare; tint: p.memShare > 90 ? Style.alarm : p.tint }
    }
    ProcessList { visible: p.entries !== null; Layout.fillWidth: true; title: p.listTitle; entries: p.entries || [] }
}
