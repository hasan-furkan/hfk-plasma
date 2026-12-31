import QtQuick
// Made-up values for what an isolated preview session cannot have.
QtObject {
    property real volume: 65
    property bool muted: false
    property bool playing: true
    property int currentDesktop: 0
    readonly property var tasks: [{id:"files",name:"Files",icon:"system-file-manager",running:true,active:false,windows:1},{id:"term",name:"Terminal",icon:"utilities-terminal",running:true,active:true,windows:2},{id:"web",name:"Browser",icon:"internet-web-browser",running:true,active:false,windows:1},{id:"draw",name:"Drawing",icon:"applications-graphics",running:false,active:false,windows:0},{id:"film",name:"Editing",icon:"applications-multimedia",running:false,active:false,windows:0},{id:"mail",name:"Mail",icon:"internet-mail",running:true,active:false,windows:1},{id:"music",name:"Music",icon:"multimedia-volume-control",running:true,active:false,windows:1}]
}
