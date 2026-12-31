import QtQuick
import "core/i18n.js" as Lang
FocusScope {
    focus: true
    id: p
    property var d
    property Component control           // devices and programs, from core/ui
    readonly property real v: Style.known(d.volume) ? Math.max(0, Math.min(100, d.volume)) : 0
    implicitWidth: 384; implicitHeight: hero.height + 6 + rest.height + 12
    Hero {   // the whole sky is the slider: press or drag anywhere
        id: hero
        width: parent.width; height: 176; title: Lang.t("Sound")
        figure: p.d.muted ? Lang.t("Muted") : Style.pct(p.v)
        value: p.v; strength: p.d.muted ? 0.25 : 1
        Item {
            id: slider
            anchors.fill: parent; focus: true
            activeFocusOnTab: true
            Accessible.role: Accessible.Slider; Accessible.name: Lang.t("Volume")
            Keys.onLeftPressed: p.d.setVolume(p.v - 5)
            Keys.onRightPressed: p.d.setVolume(p.v + 5)
            Keys.onSpacePressed: p.d.toggleMute()
            MouseArea {
                id: m
                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onPressed: e => p.d.setVolume(e.x / width * 100)
                onPositionChanged: e => { if (pressed) p.d.setVolume(e.x / width * 100) }
                onWheel: w => p.d.setVolume(p.v + (w.angleDelta.y > 0 ? 5 : -5))
            }
            Rectangle {   // the grip on the edge of the light
                x: Math.round(Math.max(8, Math.min(parent.width - 12, parent.width * p.v / 100 - 2))); width: 4; radius: 2
                height: m.pressed ? 52 : m.containsMouse ? 46 : 40; anchors.bottom: parent.bottom; anchors.bottomMargin: 12
                color: p.d.muted ? Style.faint : "#fff0e2"
                Behavior on height { NumberAnimation { duration: Style.fast } }
            }
        }
        IconButton { anchors.right: parent.right; anchors.rightMargin: 16; y: 12; name: p.d.muted ? "mute" : p.v < 40 ? "low" : "volume"; label: p.d.muted ? Lang.t("Unmute") : Lang.t("Mute"); onClicked: p.d.toggleMute() }
    }
    Loader { id: rest; x: 12; y: hero.height + 6; width: parent.width - 24; sourceComponent: p.control }
}
