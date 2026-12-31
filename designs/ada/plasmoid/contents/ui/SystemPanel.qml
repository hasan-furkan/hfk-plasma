import QtQuick
// The panel over the four dials: the chosen one tells its details, the others stay in sight below. Its size never changes.
FocusScope {
    id: p
    focus: true
    property var d
    property var dock
    implicitHeight: 262
    Loader {
        anchors.fill: parent; focus: true
        sourceComponent: ({ cpu: cpu, gpu: gpu, memory: memory, disk: disk })[p.dock.group.part]
        Component { id: cpu; CpuPanel { d: p.d } }
        Component { id: gpu; GpuPanel { d: p.d } }
        Component { id: memory; MemoryPanel { d: p.d } }
        Component { id: disk; DiskPanel { d: p.d } }
    }
}
