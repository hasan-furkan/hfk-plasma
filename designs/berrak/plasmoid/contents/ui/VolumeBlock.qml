import QtQuick
import "core/i18n.js" as Lang
// The volume as a block of light inside the glass; drag anywhere, the symbol mutes.
Item {
    id: s
    property var d
    height: 56
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: Lang.t("Volume")
    readonly property real v: Style.known(d.volume) ? Math.max(0, Math.min(100, d.volume)) : 0
    Keys.onLeftPressed: d.setVolume(v - 5)
    Keys.onRightPressed: d.setVolume(v + 5)
    Rectangle { anchors.fill: parent; radius: 18; color: Qt.rgba(1, 1, 1, 0.10); border.width: s.activeFocus ? 2 : 1; border.color: s.activeFocus ? Style.accent : Qt.rgba(1, 1, 1, 0.10) }
    Item {
        clip: true; height: parent.height; width: Math.round(56 + (parent.width - 56) * s.v / 100)
        Rectangle { width: Math.max(parent.width, 36); height: 56; radius: 18; color: s.d.muted ? Qt.rgba(1, 1, 1, 0.34) : Style.text; Behavior on color { ColorAnimation { duration: Style.fast } } }
    }
    Label { readonly property bool onLight: s.v > 84 && !s.d.muted
        anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter
        text: s.d.muted ? Lang.c("volume", "Muted") : Style.pct(s.d.volume); font.pixelSize: Style.figure; font.weight: Font.Medium; color: onLight ? Style.ink : Style.text }
    MouseArea {
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        function go(x) { s.d.setVolume((x - 56) / (width - 56) * 100) }
        property bool slides: false         // what the press began on: the volume or the symbol
        onPressed: e => { slides = e.x > 56; if (slides) go(e.x) }
        onClicked: e => { if (!slides && e.x <= 56) s.d.toggleMute() }
        onPositionChanged: e => { if (pressed && slides) go(e.x) }
        onWheel: w => s.d.setVolume(s.v + (w.angleDelta.y > 0 ? 5 : -5))
    }
    Symbol { x: 17; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; color: s.d.muted ? Style.text : Style.ink; name: s.d.muted ? "mute" : s.v < 40 ? "low" : "volume" }
}
