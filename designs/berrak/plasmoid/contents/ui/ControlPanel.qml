import QtQuick
// A component of core/ui under Berrak's title. Its rows reach into the margin, so that their icons and texts stand under the title.
PanelBody {
    id: p
    property Component control
    spacing: 0; tail: 16
    Item {
        width: p.inner; height: loader.height - 8
        Loader { id: loader; x: -16; y: -8; width: p.inner + 32; focus: true; sourceComponent: p.control }
    }
}
