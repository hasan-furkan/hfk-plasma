import QtQuick
Text {
    required property var look
    property bool small: false
    color: small ? look.soft : look.text
    font.family: look.font; font.weight: look.weight; font.features: look.features; font.pixelSize: small ? look.smallSize : look.textSize
    elide: Text.ElideRight; textFormat: Text.PlainText; verticalAlignment: Text.AlignVCenter
}
