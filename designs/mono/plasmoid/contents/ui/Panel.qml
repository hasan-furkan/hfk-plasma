import QtQuick
import "core/shell" as Shell
// The window of one panel. Ground and shadow come from the desktop theme.
Shell.Popup {
    id: w
    property Component body
    gap: 4
    ground: Rectangle { radius: 28; color: "transparent"; border.width: 1; border.color: "#26292b" }
    content: FocusScope {
        focus: true
        implicitWidth: loader.implicitWidth; implicitHeight: loader.implicitHeight
        Loader {
            id: loader
            focus: true; sourceComponent: w.body
            opacity: 0; y: 6
            Component.onCompleted: { opacity = 1; y = 0 }
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: Style.slow; easing.type: Easing.OutCubic } }
        }
    }
}
