import QtQuick
import org.kde.kirigami as Kirigami
// The program's own icon; a quiet tile with its first letter when the icon theme has none.
Item {
    id: a
    property var source
    property string name
    readonly property bool missing: i.status === Kirigami.Icon.Error || !source || String(source) === "application-x-executable"
    Kirigami.Icon { id: i; anchors.fill: parent; source: a.source; fallback: ""; opacity: a.missing ? 0 : 1 }
    Rectangle {
        visible: a.missing
        anchors.fill: parent; anchors.margins: Math.round(parent.width * 0.05); radius: width * 0.26
        gradient: Gradient { GradientStop { position: 0; color: "#5b6167" } GradientStop { position: 1; color: "#3c4146" } }
        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.12)
        Label { anchors.centerIn: parent; text: (a.name || "?").charAt(0).toUpperCase(); font.pixelSize: parent.width * 0.52; font.weight: Font.DemiBold; color: "#e4e2dc" }
    }
}
