import QtQuick
import "../ui" as Ui
// Content of the panel a TrayIcon opens: the program's own menu. Closes when the program ends.
Ui.TrayMenu {
    id: m
    required property var data_                 // the Data
    required property string key                // id in data.tray.items
    readonly property var it: (data_.tray?.items ?? []).find(e => e.id === key) ?? null
    title: it?.title ?? ""
    Component.onCompleted: { menu = it?.menu ?? null; menu?.open() }      // kept: the list of items is made anew whenever one of them changes
    Component.onDestruction: if (it) menu?.close()
    onItChanged: if (!it) done()
}
