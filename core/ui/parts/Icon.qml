import QtQuick
import org.kde.kirigami as Kirigami
// Small one-colour icon beside a text.
Kirigami.Icon {
    required property var look
    implicitWidth: Math.round(look.iconSize * 0.73); implicitHeight: implicitWidth
    color: look.soft; isMask: true
}
