import QtQuick
import "core/i18n.js" as Lang
// An instrument: figure, name, and a level that runs under its name.
Piece {
    id: m
    property string value
    property string unit: "%"
    property bool unitFirst: Lang.percentFirst()
    property string label
    property real level: NaN
    width: 88
    Accessible.name: label + " " + value
    Pair { x: 15; width: m.width - 24; value: m.value; unit: m.value === "–" ? "" : m.unit; unitFirst: m.unitFirst; label: m.label }
    Rectangle {
        x: 15; width: m.width - 30; y: 48; height: 2; radius: 1; color: Qt.rgba(1, 1, 1, 0.16)
        Rectangle { height: 2; radius: 1; color: Style.known(m.level) && m.level >= 90 ? Style.alarm : Style.text
            width: Style.known(m.level) ? Math.round(parent.width * Math.max(0, Math.min(100, m.level)) / 100) : 0 }
    }
}
