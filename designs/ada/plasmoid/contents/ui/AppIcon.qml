import QtQuick
import org.kde.kirigami as Kirigami
// The program's icon; a plain disc with its first letter when the theme has none.
Item {
    id: a
    property var source
    property string name
    readonly property bool missing: !source || String(source) === "application-x-executable" || icon.status === Kirigami.Icon.Error || !icon.valid
    Kirigami.Icon { id: icon; anchors.fill: parent; source: a.source; fallback: ""; opacity: a.missing ? 0 : 1 }
    Rectangle {
        visible: a.missing
        anchors.fill: parent; anchors.margins: Math.round(a.width * 0.04); radius: width / 2
        color: "#45464b"
        T { anchors.centerIn: parent; text: (a.name || "?").charAt(0).toUpperCase(); font.family: Style.figure; font.pixelSize: Math.round(parent.width * 0.5); font.weight: Font.Medium }
    }
}
