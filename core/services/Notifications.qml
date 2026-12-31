import QtQuick
import QtCore
import org.kde.notificationmanager as NM
// The session's notification server (plasmashell owns org.freedesktop.Notifications as soon as a model exists), popups to show, history, do not disturb, sound.
// Rows are read with row(model, index-less role object) in core/ui/NotificationCard.qml; every action takes the model and the row number.
Item {
    id: s
    readonly property bool valid: NM.Server.valid                       // false: another program is the notification server
    readonly property string otherServer: valid ? "" : NM.Server.currentOwner?.name ?? ""
    readonly property var critical: criticalModel                      // popups that may lie over a full-screen window
    readonly property var normal: normalModel                          // all other popups, jobs too
    readonly property var history: historyModel                        // newest first, rows of one program together: isGroup, isInGroup
    readonly property int count: historyModel.count
    readonly property int unread: historyModel.unreadNotificationsCount
    readonly property int jobs: historyModel.activeJobsCount
    readonly property int jobsPercentage: historyModel.jobsPercentage
    readonly property int popupTime: settings.popupTimeout              // ms
    function markRead() { historyModel.lastRead = undefined }           // = now
    function clear() { historyModel.clear(NM.Notifications.ClearExpired) }

    // ---- do not disturb: a date, or an application that asked for it
    property date now: new Date()
    readonly property date until: settings.notificationsInhibitedUntil
    readonly property bool byProgram: settings.notificationsInhibitedByApplication
    readonly property string byProgramName: settings.notificationInhibitionApplications[0] ?? ""
    readonly property bool quiet: byProgram || (!isNaN(until.getTime()) && until > now)
    readonly property bool quietOpenEnded: quiet && !byProgram && until - now > 100 * 86400000
    onQuietChanged: NM.Server.inhibited = quiet
    function setQuiet(minutes) {        // 0 = off, -1 = until turned off
        now = new Date()
        if (minutes === 0) { settings.notificationsInhibitedUntil = undefined; settings.revokeApplicationInhibitions() }
        else settings.notificationsInhibitedUntil = new Date(now.getTime() + (minutes < 0 ? 365 * 1440 : minutes) * 60000)
        settings.save()
    }
    function setQuietUntilMorning() { const d = new Date(); if (d.getHours() >= 8) d.setDate(d.getDate() + 1); d.setHours(8, 0, 0, 0); setQuiet((d - Date.now()) / 60000) }
    Timer { interval: 20000; repeat: true; running: s.quiet && !s.byProgram; onTriggered: s.now = new Date() }

    // ---- sound
    property alias soundOn: kept.soundOn
    property alias soundVolume: kept.soundVolume      // 0..100
    property real lastSound: 0
    Settings { id: kept; location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/hfk-desktop.ini"; category: "Notifications"; property bool soundOn: true; property int soundVolume: 35 }
    function testSound() { lastSound = 0; play(["message-new-instant"]) }
    function sound(m) {
        const h = m.hints ?? {}, yes = v => v === true || v === 1 || v === "true"
        if (!soundOn || quiet || soundVolume <= 0 || m.type !== NM.Notifications.NotificationType || yes(h["suppress-sound"])) return
        const file = String(h["sound-file"] ?? "").replace(/^file:\/\//, ""), name = String(h["sound-name"] ?? "")
        if (file.startsWith("/")) play([file])
        else if (name) play([name])
        else if (m.notifyRcName) return                                 // sent through KNotification: that program plays its own sound, if it has one
        else if (m.urgency === NM.Notifications.CriticalUrgency) play(["dialog-warning", "message-new-instant"])
        else if (m.urgency !== NM.Notifications.LowUrgency || h.urgency === undefined) play(["message-new-instant"])
    }
    function play(names) {
        if (Date.now() - lastSound < 1000) return
        const out = []
        for (const n of names) {
            if (n.startsWith("/")) { out.push("file://" + encodeURI(n)); continue }
            if (!/^[\w.-]+$/.test(n)) continue
            for (let k = n; k; k = k.includes("-") ? k.slice(0, k.lastIndexOf("-")) : "") for (const theme of ["ocean", "freedesktop"]) out.push("file:///usr/share/sounds/" + theme + "/stereo/" + k + ".oga")   // "a-b-c" may fall back to "a-b"
        }
        if (!out.length) return
        lastSound = Date.now()
        player.active = false; player.list = out; player.active = true
    }
    Loader { id: player; property var list: []; active: false; source: "NotificationSound.qml"      // exists only while it plays
        onLoaded: item.start(list, s.soundVolume / 100)
        Connections { target: player.item; function onDone() { Qt.callLater(() => player.active = false) } } }

    // ---- actions
    function close(m, row) { m.close(m.index(row, 0)) }
    function closeGroup(m, row) { m.close(m.groupIndex(m.index(row, 0))) }
    function expire(m, row, keep) { if (keep) m.setData(m.index(row, 0), true, NM.Notifications.ExpiredRole); else m.expire(m.index(row, 0)) }
    function dismiss(m, row) { m.setData(m.index(row, 0), true, NM.Notifications.DismissedRole) }     // hides a running job's popup, it stays in the history
    function holdTime(m, row) { m.stopTimeout(m.index(row, 0)) }        // the popup counts itself
    function giveTimeBack(m, id) { m.startTimeout(id) }
    function act(m, row, name, resident) { m.invokeAction(m.index(row, 0), name, resident ? NM.Notifications.None : NM.Notifications.Close) }
    function open(m, row, n) {          // click on the notification itself
        if (n.hasDefaultAction) m.invokeDefaultAction(m.index(row, 0), n.resident ? NM.Notifications.None : NM.Notifications.Close)
        if (n.desktopEntry) { front.active = false; front.app = n.desktopEntry; front.active = true }
        if (!n.hasDefaultAction) dismissOrClose(m, row, n)
    }
    function dismissOrClose(m, row, n) { if (n.type === NM.Notifications.JobType && n.jobState !== NM.Notifications.JobStateStopped) dismiss(m, row); else close(m, row) }
    function reply(m, row, text, resident) { m.reply(m.index(row, 0), text, resident ? NM.Notifications.None : NM.Notifications.Close) }
    function pause(m, row) { m.suspendJob(m.index(row, 0)) }
    function resume(m, row) { m.resumeJob(m.index(row, 0)) }
    function cancel(m, row) { m.killJob(m.index(row, 0)) }
    function expand(m, row, yes) { m.setData(m.index(row, 0), yes, NM.Notifications.IsGroupExpandedRole) }
    function openUrl(url) { if (/^(https?|file|mailto):/.test(String(url))) Qt.openUrlExternally(url) }
    Loader { id: front; property string app: ""; active: false; source: "Windows.qml"; onLoaded: item.app = app
        Connections { target: front.item; function onDone() { Qt.callLater(() => front.active = false) } } }

    // ---- the models; the user's choices per program in System Settings keep working
    NM.Settings { id: settings; live: true; onNotificationsInhibitedUntilChanged: s.now = new Date() }
    component Popups: NM.Notifications {
        showExpired: false; showDismissed: false; showAddedDuringInhibition: false
        blacklistedDesktopEntries: settings.popupBlacklistedApplications
        blacklistedNotifyRcNames: settings.popupBlacklistedServices
        whitelistedDesktopEntries: s.quiet ? settings.doNotDisturbPopupWhitelistedApplications : []
        whitelistedNotifyRcNames: s.quiet ? settings.doNotDisturbPopupWhitelistedServices : []
        sortMode: NM.Notifications.SortByDate; sortOrder: Qt.DescendingOrder
        groupMode: NM.Notifications.GroupDisabled
    }
    Popups { id: criticalModel; showJobs: false; urgencies: !s.quiet || settings.criticalPopupsInDoNotDisturbMode ? NM.Notifications.CriticalUrgency : 0 }
    Popups { id: normalModel; showJobs: settings.jobsInNotifications && !s.quiet
        urgencies: s.quiet ? 0 : settings.lowPriorityPopups ? NM.Notifications.NormalUrgency | NM.Notifications.LowUrgency : NM.Notifications.NormalUrgency }
    NM.Notifications {
        id: historyModel
        showExpired: true; showDismissed: true; showJobs: settings.jobsInNotifications
        sortMode: NM.Notifications.SortByDate; sortOrder: Qt.DescendingOrder
        groupMode: NM.Notifications.GroupApplicationsFlat; groupLimit: 2; expandUnread: false
        // KDE's default leaves programs without a desktop file ("@other", scripts for example) out of the history; here nothing is lost
        blacklistedDesktopEntries: Array.from(settings.historyBlacklistedApplications).filter(a => a !== "@other")
        blacklistedNotifyRcNames: settings.historyBlacklistedServices
        // a program that names no urgency counts as low here: leaving low out, as KDE does by default, would lose its messages
        urgencies: NM.Notifications.CriticalUrgency | NM.Notifications.NormalUrgency | NM.Notifications.LowUrgency
    }
    component Ring: Instantiator { delegate: QtObject { required property var model
        Component.onCompleted: { s.sound(model); if (model.desktopEntry && !model.notifyRcName && model.type === NM.Notifications.NotificationType) { settings.registerKnownApplication(model.desktopEntry); settings.save() } } } }
    Ring { model: criticalModel }
    Ring { model: normalModel }
}
