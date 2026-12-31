import QtQuick
import org.kde.kirigami as Kirigami
// Album art with round corners; without art a warm disc of its own.
Item {
    id: c
    property url source
    property real radius: 14
    Rectangle {
        anchors.fill: parent; radius: c.radius
        gradient: Gradient { orientation: Gradient.Vertical
            GradientStop { position: 0; color: "#5a4326" }
            GradientStop { position: 1; color: "#33271a" } }
        Glyph { anchors.centerIn: parent; anchors.horizontalCenterOffset: -parent.width * 0.02; width: parent.width * 0.46; height: width; name: "note"; color: Style.accent }
    }
    Kirigami.ShadowedImage { anchors.fill: parent; radius: c.radius; source: c.source; visible: status === Image.Ready; fillMode: Image.PreserveAspectCrop; sourceSize.width: 240; color: "transparent" }
}
