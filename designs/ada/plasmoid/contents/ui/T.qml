import QtQuick
Text {
    color: Style.text
    font.family: Style.sans; font.pixelSize: 15; font.weight: Font.Medium
    elide: Text.ElideRight
    textFormat: Text.PlainText
    renderType: font.pixelSize > 30 ? Text.CurveRendering : Text.QtRendering
}
