import QtQuick
import "core/shell" as Shell
// The window of one panel. Body and shadow come from the desktop theme; the content fades in under a fine cold rim.
Shell.Popup {
    id: w
    property Component body
    gap: 6
    content: FocusScope {
        focus: true
        implicitWidth: loader.implicitWidth; implicitHeight: loader.implicitHeight
        Loader {
            id: loader
            focus: true; sourceComponent: w.body
            opacity: 0
            Component.onCompleted: opacity = 1
            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }
        Rectangle { anchors.fill: parent; radius: 24; color: "transparent"; border.width: 1; border.color: Qt.rgba(0.78, 0.86, 1, 0.13) }
    }
}
