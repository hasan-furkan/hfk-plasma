import QtQuick
import org.kde.plasma.private.sessions as Sessions
import "../i18n.js" as Lang
// Locking, sleep, logging out, restarting and shutting down, through Plasma. Whether it asks before the last three is the person's own setting (System Settings > Desktop Session).
Item {
    id: s
    // [{id, title, icon}]: only what this computer can do and this person may
    readonly property var actions: [
        { id: "lock", title: Lang.t("Lock"), icon: "system-lock-screen-symbolic", can: m.canLock },
        { id: "sleep", title: Lang.t("Sleep"), icon: "system-suspend-symbolic", can: m.canSuspend },
        { id: "logout", title: Lang.t("Log out"), icon: "application-exit-symbolic", can: m.canLogout },
        { id: "restart", title: Lang.t("Restart"), icon: "system-reboot-symbolic", can: m.canReboot },
        { id: "off", title: Lang.t("Shut down"), icon: "system-shutdown-symbolic", can: m.canShutdown }].filter(a => a.can)
    function run(id) {
        if (id === "lock") m.lock()
        else if (id === "sleep") m.suspend()
        else if (id === "logout") m.requestLogout()
        else if (id === "restart") m.requestReboot()
        else if (id === "off") m.requestShutdown()
    }
    Sessions.SessionManagement { id: m }
}
