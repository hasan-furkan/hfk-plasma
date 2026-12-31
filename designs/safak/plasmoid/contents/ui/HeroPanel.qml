import QtQuick
// A component of core/ui below a piece of sky: network, Bluetooth.
FocusScope {
    focus: true
    id: p
    property alias title: hero.title
    property alias note: hero.note
    property alias figure: hero.figure
    property alias unit: hero.unit
    property alias size: hero.size
    property alias value: hero.value
    property Component control
    implicitWidth: 384; implicitHeight: hero.height + 8 + loader.height + 12
    Hero { id: hero; width: parent.width; height: 148 }
    Loader { id: loader; focus: true; x: 12; y: hero.height + 8; width: parent.width - 24; sourceComponent: p.control }
}
