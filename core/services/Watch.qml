import QtQuick
import Qt.labs.folderlistmodel
// Tells when choices.conf of the folder has been written.
Item {
    id: w
    property alias folder: files.folder
    signal changed()
    FolderListModel { id: files; nameFilters: ["choices.conf"]; showDirs: false; showHidden: true
        onDataChanged: w.changed()
        onStatusChanged: if (status === FolderListModel.Ready) w.changed()
        onCountChanged: w.changed() }
}
