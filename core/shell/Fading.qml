import QtQuick
// Changes the words of a label with a short fade. The label itself never changes its place or width.
QtObject {
    id: f
    property Item target
    property string text
    onTextChanged: if (target.text !== text) change.restart()
    Component.onCompleted: { change.stop(); target.text = text; target.opacity = 1 }
    readonly property SequentialAnimation change: SequentialAnimation {
        NumberAnimation { target: f.target; property: "opacity"; to: 0; duration: 110 }
        ScriptAction { script: f.target.text = f.text }
        NumberAnimation { target: f.target; property: "opacity"; to: 1; duration: 170 }
    }
}
