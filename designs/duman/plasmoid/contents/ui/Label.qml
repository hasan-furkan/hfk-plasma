import QtQuick
Text {
    color: Style.text
    font.family: Style.sans
    font.pixelSize: 15              // not 14: Plex Sans is hinted narrow at that size
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
