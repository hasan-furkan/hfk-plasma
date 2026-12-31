import QtQuick
import org.kde.kirigami as Kirigami
// The program's icon; without one, a plain tile with its first letter.
Item {
    id: a
    property var source
    property string name
    readonly property bool missing: !source || String(source) === "application-x-executable" || i.status === Kirigami.Icon.Error
    Kirigami.Icon { id: i; anchors.fill: parent; source: a.source; fallback: ""; visible: !a.missing }
    Rectangle {
        visible: a.missing
        anchors.fill: parent; anchors.margins: Math.round(a.width * 0.06); radius: width * 0.28; color: "#3a3e41"
        Txt { anchors.centerIn: parent; text: (a.name || "?").charAt(0).toUpperCase(); font.pixelSize: Math.round(a.width * 0.5) }
    }
}
