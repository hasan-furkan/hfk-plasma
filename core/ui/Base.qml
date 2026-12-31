import QtQuick
import org.kde.kirigami as Kirigami
// Root of a component that takes `look` (the Look) and `data` (the Data): an Item's children go to its own property named data, here they go to `inside`.
Item {
    id: b
    default property alias inside: holder.data
    // icons that take the colour of the text follow the theme's Look, not the desktop's colour scheme
    Kirigami.Theme.inherit: false
    Kirigami.Theme.textColor: b["look"]?.text ?? "white"
    Item { id: holder; anchors.fill: parent }
}
