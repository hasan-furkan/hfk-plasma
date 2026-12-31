import QtQuick
import "../i18n.js" as Lang
// Over the cover: a click brings the window of the player forward, whatever program it is.
MouseArea {
    id: b
    property var d
    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
    onClicked: d.showPlayer()
    Accessible.role: Accessible.Button; Accessible.name: Lang.t("Bring the player to the front")
    Accessible.onPressAction: d.showPlayer()
}
