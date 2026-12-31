import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kcmutils as KCM
import "../ui" as Ui
import "../i18n.js" as Lang
// Right click on the dock itself, instead of Plasma's own menu. Needs `hoverOpen` in the plasmoid's configuration.
Ui.TrayMenu {
    id: m
    required property var config                // Plasmoid.configuration
    property var editDesktop: null              // function: Plasma's own editing mode
    property var appearance: null               // function: opens the picker of the themes
    title: "Dock"
    function entry(title, more) { return Object.assign({ title: title, icon: "", separator: false, enabled: true, kind: "", checked: false, submenu: null, trigger: () => {}, fill: () => {} }, more) }
    // made once: the rows must not change while a click on one of them is on its way
    Component.onCompleted: menu = { busy: false, failed: false, open: () => {}, close: () => {}, entries: [
        entry(Lang.t("Open panels on hover"), { kind: "checkmark", checked: !!config.hoverOpen, trigger: () => config.hoverOpen = !config.hoverOpen }), entry("", { separator: true }),
        ...(appearance ? [entry(Lang.t("Appearance"), { icon: "preferences-desktop-theme-global-symbolic", trigger: appearance })] : []),
        ...(editDesktop ? [entry(Lang.t("Edit the desktop"), { icon: "document-edit-symbolic", trigger: editDesktop })] : []),
        entry(Lang.t("System settings"), { icon: "configure-symbolic", trigger: () => KCM.KCMLauncher.openSystemSettings("") })] }
}
