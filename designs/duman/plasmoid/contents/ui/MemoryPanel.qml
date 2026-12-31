import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
PanelBody {
    id: p
    property var d
    title: Lang.t("Memory")
    note: Style.size(d.memUsed) + " / " + Style.size(d.memTotal)
    Rectangle {
        Layout.fillWidth: true; Layout.preferredHeight: 92; radius: 16; color: Style.well
        Ring { id: ring; animated: true; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 60; height: 60; thickness: 6; value: p.d.mem; color: Style.memory }
        Column {
            anchors.verticalCenter: parent.verticalCenter; x: 94
            Label { text: Style.pct(p.d.mem); font.pixelSize: 28; font.weight: Font.Medium; height: 34 }
            Label { text: Lang.t("in use"); font.pixelSize: 13; color: Style.soft }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter; anchors.right: parent.right; anchors.rightMargin: 18
            Label { anchors.right: parent.right; text: Style.size(p.d.memTotal - p.d.memUsed); font.pixelSize: 18; font.weight: Font.Medium; height: 34; verticalAlignment: Text.AlignBottom; bottomPadding: 3 }
            Label { anchors.right: parent.right; text: Lang.t("free"); font.pixelSize: 13; color: Style.soft }
        }
    }
    ProcessList { Layout.fillWidth: true; title: Lang.t("Highest memory use"); entries: p.d.topMemory }
}
