import QtQuick
// A component of core/ui inside a Body: its rows reach into the margin, so that their icons and texts stand under the title.
Item {
    property alias control: loader.sourceComponent
    width: parent.width; height: loader.height - 10
    Loader { id: loader; focus: true; x: -12; y: -6; width: parent.width + 24 }
}
