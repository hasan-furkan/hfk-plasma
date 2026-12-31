import QtQuick
import "core/shell" as Shell
import "core/i18n.js" as Lang
// The track in the dock. The line under the title is a horizon: behind the sun it is day, before it night.
Item {
    id: t
    property var d
    property real room: 112             // width of the text: from the room in the dock, never from the title
    width: 38 + 11 + room; height: 56
    Cover { y: 9; width: 38; height: 38; radius: 10; source: t.d.trackArt; Shell.PlayerButton { d: t.d } }
    Item {
        x: 49; width: t.room; height: parent.height
        Label { id: title; y: t.d.trackTimed ? 9 : 18; width: parent.width; font.weight: Font.Medium }
        Shell.Fading { target: title; text: t.d.trackTitle || Lang.t("Music") }
        Item {
            visible: t.d.trackTimed; y: 32; width: parent.width; height: 14
            opacity: t.d.playing ? 1 : 0.5
            Item {
                id: horizon
                readonly property real at: Math.round(width * t.d.trackPosition)
                anchors.verticalCenter: parent.verticalCenter; width: parent.width - time.width - 9; height: 2
                Rectangle { width: parent.width; height: 2; radius: 1; color: Qt.rgba(0.78, 0.86, 1, 0.17) }
                Item { width: horizon.at; height: 2; clip: true       // the colours belong to the places on the line, not to the lit part
                    Rectangle { width: horizon.width; height: 2; radius: 1
                        gradient: Gradient { orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Style.dawn(0.22) } GradientStop { position: 0.5; color: Style.dawn(0.62) } GradientStop { position: 1; color: Style.dawn(1) } } } }
                // the sun: the upper half of a disc on the line
                Item { x: Math.max(0, Math.min(horizon.width - 8, horizon.at - 4)); y: -4; width: 8; height: 5; clip: true
                    Rectangle { width: 8; height: 8; radius: 4; color: Style.dawn(Math.max(0.7, t.d.trackPosition)) } }
            }
            Label { id: time; anchors.right: parent.right; height: 14; verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignRight; width: Math.ceil(widest.advanceWidth) + 1; text: t.d.trackTime; font.pixelSize: 12; font.features: { "tnum": 1 }; color: Style.soft; elide: Text.ElideNone }
            TextMetrics { id: widest; font: time.font; text: t.d.trackTotal }
        }
    }
}
