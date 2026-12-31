import QtQuick
import QtQuick.Layouts
import "programs.js" as Programs
import "core/i18n.js" as Lang
// All of the system in one panel of fixed size: a column each for processor, graphics card and memory, the disk below. The part the hand rests on in the dock is lit.
PanelBody {
    id: p
    property var d
    property var watch
    property string part
    readonly property bool card: (d.gpuMemTotal ?? 0) > 0
    contentWidth: d.hasGpu ? 768 : 509
    title: Lang.t("System")
    note: watch.text; noteColor: "#f0a08c"
    spacing: 10
    component Card: Rectangle {
        property string part
        property color tint
        readonly property bool lit: p.part === part
        radius: 16
        color: lit ? Style.alpha(tint, 0.12) : Style.well
        border.width: 1; border.color: lit ? Style.alpha(tint, 0.42) : "transparent"
        Behavior on color { ColorAnimation { duration: Style.fast } }
        Behavior on border.color { ColorAnimation { duration: Style.fast } }
    }
    component Column3: Card {
        id: k
        property string name
        property string glyph
        property string figure
        property string side
        property string sideNote
        property bool sideAlarm: false
        property bool figureAlarm: false
        property string caption
        default property alias middle: slot.data
        property string listTitle
        property var entries: []
        property int rows: 6
        property real fill: NaN              // a level above the list, with its own line of text
        property string fillNote
        property bool fillAlarm: false
        property bool hasFill: false
        property bool lists: true
        property string empty: Lang.t("Loading programs")
        Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: 464
        ColumnLayout {
            x: 16; y: 14; width: parent.width - 32; spacing: 0
            RowLayout {
                spacing: 8; Layout.preferredHeight: 22
                Glyph { name: k.glyph; color: k.tint; Layout.preferredWidth: 18; Layout.preferredHeight: 18 }
                Label { text: k.name; font.weight: Font.DemiBold; Layout.fillWidth: true }
            }
            RowLayout {
                Layout.fillWidth: true; Layout.preferredHeight: 50; Layout.topMargin: 4
                Label { text: k.figure; font.pixelSize: 38; font.weight: Font.Light; font.letterSpacing: -1; color: k.figureAlarm ? Style.alarm : Style.text; Layout.fillWidth: true }
                Column {
                    Label { anchors.right: parent.right; text: k.side; font.pixelSize: 17; font.weight: Font.Medium; color: k.sideAlarm ? Style.alarm : Style.text }
                    Label { anchors.right: parent.right; text: k.sideNote; font.pixelSize: 13; color: Style.faint }
                }
            }
            Item { id: slot; Layout.fillWidth: true; Layout.preferredHeight: 84; Layout.topMargin: 8 }
            Label { text: k.caption; font.pixelSize: 13; color: Style.soft; Layout.topMargin: 6; Layout.preferredHeight: 20 }
            Rectangle { visible: k.lists || k.hasFill; Layout.fillWidth: true; Layout.preferredHeight: 1; Layout.topMargin: 10; Layout.bottomMargin: 10; color: Style.line }
            RowLayout {
                visible: k.hasFill; Layout.fillWidth: true; Layout.preferredHeight: 18
                Label { text: Lang.t("GPU memory"); font.pixelSize: 13; color: Style.soft; Layout.fillWidth: true }
                Label { text: k.fillNote; font.pixelSize: 13; font.weight: Font.Medium; color: k.fillAlarm ? Style.alarm : Style.text }
            }
            Meter { visible: k.hasFill; Layout.fillWidth: true; Layout.topMargin: 5; Layout.bottomMargin: 9; Layout.preferredHeight: 6; value: k.fill; tint: k.fillAlarm ? Style.alarm : k.tint }
            ProcessList { visible: k.lists; Layout.fillWidth: true; title: k.listTitle; entries: k.entries; most: k.rows; row: 32; sign: 20; empty: k.empty }
        }
    }
    component Trace: Item {
        id: t
        property var values
        property color tint
        readonly property var clean: (values || []).filter(v => Style.known(v))
        readonly property real peak: clean.length ? Math.max(...clean) : NaN
        readonly property real mean: clean.length ? clean.reduce((a, b) => a + b, 0) / clean.length : NaN
        readonly property int ceiling: !(peak > 18) ? 20 : peak <= 45 ? 50 : 100
        readonly property string caption: Lang.t("Average {percent}", { percent: Style.pct(mean) }) + "   ·   " + Lang.t("Highest {percent}", { percent: Style.pct(peak) })
        anchors.fill: parent
        Repeater { model: 3
            Item { required property int index; width: parent.width; y: 6 + index * 36
                Rectangle { width: parent.width - 36; height: 1; color: Qt.rgba(1, 1, 1, parent.index === 2 ? 0.16 : 0.07) }
                Label { anchors.right: parent.right; y: -9; font.pixelSize: 12; color: Style.faint; text: Style.pct(t.ceiling * (2 - parent.index) / 2) } } }
        Graph { y: 6; width: parent.width - 36; height: 73; values: t.values; color: t.tint; ceiling: t.ceiling; stroke: 1.8; dot: true }
    }
    RowLayout {
        Layout.fillWidth: true; spacing: 10
        Column3 { part: "cpu"; tint: Style.cpu; name: Lang.t("CPU"); glyph: "cpu"; figure: Style.pct(p.d.cpu)
            side: Style.known(p.d.cpuTemp) ? Style.deg(p.d.cpuTemp) + "C" : ""; sideNote: side ? Lang.t("temperature") : ""; sideAlarm: p.watch.cpuHot
            caption: ct.caption; listTitle: Lang.t("Highest CPU use"); entries: Programs.tidy(p.d.topCpu)
            Trace { id: ct; values: p.d.cpuHistory; tint: Style.cpu } }
        Column3 { visible: p.d.hasGpu; lists: p.d.gpuLists; part: "gpu"; tint: Style.gpu; name: Lang.t("GPU"); glyph: "gpu"; figure: Style.pct(p.d.gpu)
            side: Style.known(p.d.gpuTemp) ? Style.deg(p.d.gpuTemp) + "C" : ""; sideNote: side ? Lang.t("temperature") : ""; sideAlarm: p.watch.gpuHot
            caption: gt.caption; listTitle: Lang.t("Using GPU memory"); entries: Programs.readable(p.d.gpuPrograms, p.d.tasks, Style.size); rows: 5
            hasFill: p.card; fill: p.d.gpuMem ?? NaN; fillAlarm: p.watch.gpuFull; fillNote: Style.size(p.d.gpuMemUsed) + " / " + Style.size(p.d.gpuMemTotal)
            Trace { id: gt; values: p.d.gpuHistory; tint: Style.gpu } }
        Column3 { part: "memory"; tint: Style.memory; name: Lang.t("Memory"); glyph: "memory"; figure: p.d.memTotal > 0 ? Style.pct(p.d.mem) : "–"; figureAlarm: p.watch.memFull
            side: p.d.memTotal > 0 ? Style.size(p.d.memTotal - p.d.memUsed) : "–"; sideNote: Lang.t("free")
            caption: Lang.t("{size} total", { size: p.d.memTotal > 0 ? Style.size(p.d.memTotal) : "–" }); listTitle: Lang.t("Highest memory use"); entries: Programs.tidy(p.d.topMemory)
            Ring { animated: true; x: 2; y: 6; width: 72; height: 72; thickness: 7; value: p.d.memTotal > 0 ? p.d.mem : NaN; color: p.watch.memFull ? Style.alarm : Style.memory }
            Column { x: 92; y: 20
                Label { text: p.d.memTotal > 0 ? Style.size(p.d.memUsed) : "–"; font.pixelSize: 17; font.weight: Font.Medium }
                Label { text: Lang.t("in use"); font.pixelSize: 13; color: Style.faint } } }
    }
    Card {
        part: "disk"; tint: Style.disk
        Layout.fillWidth: true; Layout.preferredHeight: 48
        RowLayout {
            anchors { fill: parent; leftMargin: 16; rightMargin: 16 } spacing: 8
            Glyph { name: "disk"; color: Style.disk; Layout.preferredWidth: 18; Layout.preferredHeight: 18 }
            Label { text: Lang.t("Disk"); font.weight: Font.DemiBold }
            Label { text: Lang.t("{size} free", { size: p.d.diskTotal > 0 ? Style.size(p.d.diskFree) : "–" }); font.weight: Font.Medium; color: p.watch.diskFull ? Style.alarm : Style.text; Layout.leftMargin: 10 }
            Meter { Layout.fillWidth: true; Layout.leftMargin: 10; Layout.rightMargin: 10; value: p.watch.diskUsed; tint: p.watch.diskFull ? Style.alarm : Style.disk }
            Label { text: Lang.t("{percent} full", { percent: Style.pct(p.watch.diskUsed) }); font.pixelSize: 13; color: Style.soft }
            Label { visible: p.d.hasGpu; text: Lang.t("{size} total", { size: p.d.diskTotal > 0 ? Style.size(p.d.diskTotal) : "–" }); font.pixelSize: 13; color: Style.faint; Layout.leftMargin: 6 }
        }
    }
}
