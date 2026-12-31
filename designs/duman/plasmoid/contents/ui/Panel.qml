import QtQuick
import "core/shell" as Shell
// The popup of one module. The frame and shadow come from the desktop theme; the tint and rim are drawn here, the content fades in.
Shell.Popup {
    id: w
    property color tint: "white"
    gap: 6
    ground: Rectangle {
        radius: 22
        gradient: Gradient {
            GradientStop { position: 0; color: Style.alpha(w.tint, 0.115) }
            GradientStop { position: 0.6; color: Style.alpha(w.tint, 0.035) }
            GradientStop { position: 1; color: Style.alpha(w.tint, 0.02) }
        }
        border.width: 1; border.color: Qt.tint(Qt.rgba(1, 1, 1, 0.13), Style.alpha(w.tint, 0.10))
    }
}
