import QtQuick
import org.kde.kirigami as Kirigami
// The program's own icon; without one, a night-blue tile with its first letter.
Item {
    id: a
    property var source
    property string name
    readonly property bool missing: !source || i.status === Kirigami.Icon.Error || String(source) === "application-x-executable"
    Kirigami.Icon { id: i; anchors.fill: parent; source: a.source; fallback: ""; visible: !a.missing }
    Rectangle {
        visible: a.missing
        anchors.fill: parent; anchors.margins: Math.round(a.width / 16); radius: width * 0.27
        gradient: Gradient { GradientStop { position: 0; color: "#48587a" } GradientStop { position: 1; color: "#2c3852" } }
        Label { anchors.centerIn: parent; text: (a.name || "?").charAt(0).toUpperCase(); font.pixelSize: Math.round(parent.width * 0.54); font.weight: Font.Medium; color: "#e9e6ea" }
    }
}
