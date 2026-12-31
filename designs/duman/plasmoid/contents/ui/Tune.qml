import QtQuick
import QtQuick.Layouts
import "core/shell" as Shell
import "core/i18n.js" as Lang
// The track in the dock: cover, title, and under it an ember that burns along a thin line, with the time that has passed.
RowLayout {
    id: t
    property var d
    property real room: 112             // width of the text: from the room in the dock, never from the title
    spacing: 10
    Cover { Layout.preferredWidth: 32; Layout.preferredHeight: 32; radius: 16; source: t.d.trackArt; Shell.PlayerButton { d: t.d } }
    Item {
        Layout.preferredWidth: t.room; Layout.preferredHeight: 46
        Label { id: title; width: parent.width; height: 20; y: t.d.trackTimed ? 5 : 13; font.weight: Font.Medium }
        Shell.Fading { target: title; text: t.d.trackTitle || Lang.t("Music") }
        Item {
            visible: t.d.trackTimed; y: 26; width: parent.width; height: 14
            opacity: t.d.playing ? 1 : 0.5
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter; width: parent.width - time.width - 9; height: 2; radius: 1; color: Qt.rgba(1, 1, 1, 0.16)
                Rectangle { id: burnt; width: Math.round(parent.width * t.d.trackPosition); height: 2; radius: 1; color: Style.music }
                Rectangle { x: Math.max(0, Math.min(parent.width - 5, burnt.width - 3)); y: -1.5; width: 5; height: 5; radius: 2.5; color: "#f0c4b6" }
            }
            Label { id: time; anchors.right: parent.right; height: 14; width: Math.ceil(widest.advanceWidth) + 1; horizontalAlignment: Text.AlignRight; text: t.d.trackTime; font.pixelSize: 12; color: Style.soft; elide: Text.ElideNone }
            TextMetrics { id: widest; font: time.font; text: t.d.trackTotal.replace(/\d/g, "8") }
        }
    }
}
