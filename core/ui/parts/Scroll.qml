import QtQuick
import QtQuick as QQ
// A column that scrolls once it is higher than maxHeight (0 = never). Children are the rows; the one the keyboard is on stays in view.
Flickable {
    id: f
    required property var look
    property int maxHeight: 0
    property int spacing: 2
    default property alias rows: column.data
    implicitWidth: 320; implicitHeight: maxHeight > 0 ? Math.min(maxHeight, column.implicitHeight) : column.implicitHeight
    contentWidth: width; contentHeight: column.implicitHeight
    boundsBehavior: Flickable.StopAtBounds; clip: contentHeight > height; interactive: contentHeight > height
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
        for (let p = focused; p; p = p.parent) if (p === column) {
            const y = focused.mapToItem(column, 0, 0).y
            if (y < contentY) contentY = Math.max(0, y - 4)
            else if (y + focused.height > contentY + height) contentY = Math.min(contentHeight - height, y + focused.height + 4 - height)
            return
        }
    }
    QQ.Column { id: column; width: f.width - (f.interactive ? f.look.scrollWidth + 4 : 0); spacing: f.spacing }
    Rectangle {
        parent: f; visible: f.interactive; anchors.right: parent.right; width: f.look.scrollWidth; radius: width / 2; color: f.look.press
        height: Math.max(24, f.height * f.visibleArea.heightRatio); y: f.visibleArea.yPosition * f.height
    }
}
