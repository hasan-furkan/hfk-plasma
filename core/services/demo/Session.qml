import QtQuick
import "../../i18n.js" as Lang
// Made-up values of core/services/Session.qml: nothing is ever locked or shut down.
QtObject {
    property string told: ""
    readonly property var actions: [{ id: "lock", title: Lang.t("Lock"), icon: "system-lock-screen-symbolic" }, { id: "sleep", title: Lang.t("Sleep"), icon: "system-suspend-symbolic" },
        { id: "logout", title: Lang.t("Log out"), icon: "application-exit-symbolic" }, { id: "restart", title: Lang.t("Restart"), icon: "system-reboot-symbolic" }, { id: "off", title: Lang.t("Shut down"), icon: "system-shutdown-symbolic" }]
    function run(id) { told = id }
}
