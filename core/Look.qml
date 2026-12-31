import QtQuick
// Everything a theme decides. A theme makes one Look and hands it to every component of core/ui; components take no colour, font or size from anywhere else.
QtObject {
    property string font: "IBM Plex Sans"
    property string titleFont: font
    property int weight: Font.Normal     // of plain text
    property var features: ({})          // font features of all text, e.g. { "ss03": 1 }
    property color text: "#eeebe4"
    property color soft: "#b4b5b4"      // secondary text
    property color faint: "#8b8e91"     // captions, units
    property color accent: "#e2a45c"
    property color ink: "#1b1712"       // on the accent
    property color alarm: "#e07a62"
    property color well: Qt.rgba(1, 1, 1, 0.055)    // recessed field, track
    property color hover: Qt.rgba(1, 1, 1, 0.08)
    property color press: Qt.rgba(1, 1, 1, 0.13)
    property color chosen: "transparent"  // ground of the row that is in use
    property color line: Qt.rgba(1, 1, 1, 0.09)
    property color popup: "#15171a"     // ground of windows the core opens itself (notification popups, menus)
    property color knob: "#f4f1ea"      // slider and toggle handle
    property color groove: Qt.rgba(1, 1, 1, 0.13)   // empty part of a slider, toggle that is off
    property color focus: Qt.alpha(accent, 0.75)    // ring of the control the keyboard is on
    property real dim: 0.42             // opacity of what cannot be used now
    property int radius: 10             // rows, fields, buttons
    property int popupRadius: 20
    property int row: 44                // height of a list row
    property int gap: 8
    property int pad: 12                // inside rows, fields and buttons, left and right
    property int control: 34            // height of buttons and fields
    property int controlRadius: 9
    property int grooveSize: 6             // thickness of a slider's track
    property int knobSize: 18
    property int scrollWidth: 4
    property int titleSize: 20
    property int textSize: 15
    property int smallSize: 13
    property int iconSize: 22
    property int fast: 130              // ms, hover and press
    property int slow: 200              // ms, open and close
    // notification popups and tray menus
    property string toastEdge: "top"    // "top" or "bottom", always at the right
    property int toastWidth: 400
    property int toastMargin: 18        // from the edges of the free screen
    property int toastGap: 10
    property int toastPad: 16
    property int pictureSize: 48        // picture of a message
    property color shadow: Qt.rgba(0, 0, 0, 0.42)
    property int shadowSize: 22
    property int menuWidth: 260
    property int menuRow: 34
}
