import QtQuick
import "core/i18n.js" as Lang
// Processor, graphics card, memory and disk as four round dials with their values: the face of the piece "system", in the dock and at the foot of its panel.
Row {
    id: s
    property var dock
    readonly property var d: dock.d
    leftPadding: 2; rightPadding: 4
    component Dial: Item {
        id: c
        property string part
        property string name
        property real share: NaN
        property string value
        property bool urgent: share >= 90
        readonly property bool open: s.dock.group.lit(part)
        visible: s.dock.shows(part)
        width: s.dock.dialWidths[part]; height: Style.unit
        Accessible.role: Accessible.Button; Accessible.name: name + " " + value
        Accessible.onPressAction: s.dock.toggle(part)
        Rectangle { anchors { fill: parent; topMargin: 3; bottomMargin: 3 } radius: height / 2; color: c.open ? "#424348" : m.containsMouse ? "#34353a" : "#0034353a"
            Behavior on color { ColorAnimation { duration: Style.quick } } }
        Ring { x: 5; anchors.verticalCenter: parent.verticalCenter; width: 36; height: 36; value: c.share; color: c.urgent ? Style.alarm : Style.accent
            Glyph { anchors.centerIn: parent; width: 18; height: 18; name: c.part } }
        T { x: 47; anchors.verticalCenter: parent.verticalCenter; text: c.value; font.weight: Font.DemiBold; color: c.urgent ? Style.alarm : Style.text; elide: Text.ElideNone; font.features: { "tnum": 1 } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: if (containsMouse) s.dock.group.rest(c.part)
            onClicked: s.dock.toggle(c.part) }
    }
    Dial { part: "cpu"; name: Lang.t("CPU"); share: s.d.cpu; value: Style.pct(s.d.cpu) }
    Dial { part: "gpu"; name: Lang.t("GPU"); readonly property bool full: s.d.gpuMem > 90; share: full ? s.d.gpuMem : s.d.gpu; urgent: full; value: Style.pct(s.d.gpu) }      // the memory can be full while the card is idle
    Dial { part: "memory"; name: Lang.t("Memory"); share: s.d.mem; value: Style.pct(s.d.mem) }
    Dial { part: "disk"; name: Lang.t("Disk"); share: s.d.diskTotal > 0 ? (s.d.diskTotal - s.d.diskFree) / s.d.diskTotal * 100 : NaN; value: s.d.diskTotal > 0 ? Lang.t("{size} free", { size: Style.big(s.d.diskFree).join(" ") }) : "–" }
}
