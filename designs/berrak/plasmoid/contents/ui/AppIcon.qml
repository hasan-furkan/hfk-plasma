import QtQuick
import org.kde.kirigami as Kirigami
// The program's own icon; its first letter on a clear tile when the icon theme has none.
Item {
    id: a
    property var source
    property string name
    readonly property bool missing: i.status === Kirigami.Icon.Error || !source || String(source) === "application-x-executable"
    Kirigami.Icon { id: i; anchors.fill: parent; source: a.source; fallback: ""; opacity: a.missing ? 0 : 1 }
    Rectangle {
        visible: a.missing
        anchors.fill: parent; anchors.margins: Math.round(parent.width * 0.06); radius: width * 0.3
        color: Qt.rgba(1, 1, 1, 0.16); border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.26)
        Label { anchors.centerIn: parent; text: (a.name || "?").charAt(0).toUpperCase(); font.pixelSize: Math.round(parent.width * 0.54); font.weight: Font.Medium }
    }
}
