import QtQuick
// Made-up values of core/services/Notifications.qml. Lists are arrays; a row's roles are then in modelData.
QtObject {
    id: s
    readonly property date start: new Date()
    property bool valid: true
    property string otherServer: ""
    property bool showPopups: false      // a design may set it to look at the popups
    function make(id, app, icon, title, body, more) {
        return Object.assign({ notificationId: id, type: 1, applicationName: app, applicationIconName: icon, desktopEntry: "", originName: "", summary: title, body: body, iconName: "", image: null, urls: [], created: new Date(start.getTime() - id * 340000), updated: NaN,
            urgency: 2, timeout: 0, actionNames: [], actionLabels: [], hasDefaultAction: false, hasReplyAction: false, replyActionLabel: "", replyPlaceholderText: "", replySubmitButtonText: "", resident: false, transient: false,
            jobState: 0, jobError: 0, percentage: 0, jobDetails: null, suspendable: false, killable: false, isGroup: false, isInGroup: false, isGroupExpanded: false, groupChildrenCount: 0, expandedGroupChildrenCount: 0 }, more)
    }
    property var all: [
        make(0, "Files", "system-file-manager", "Copying", "", { type: 2, jobState: 1, percentage: 38, suspendable: true, killable: true, jobDetails: { processedFiles: 5, totalFiles: 12, processedBytes: 1.6e9, totalBytes: 4.3e9, speed: 2.1e8, destUrl: "file:///media/USB" } }),
        make(1, "Chat", "dialog-messages", "Emma", "When do we start tonight?", { hasReplyAction: true, actionNames: ["read"], actionLabels: ["Mark as read"] }),
        make(14, "Calendar", "office-calendar", "Meeting in 15 minutes", "Design review, 14:00")]
    property var normal: showPopups ? all : []
    property var critical: []
    readonly property var history: all
    readonly property int count: all.length
    property int unread: 2
    readonly property int jobs: 1
    readonly property int jobsPercentage: 38
    readonly property int popupTime: 5000
    function drop(row) { all = all.filter((e, i) => i !== row) }
    function markRead() { unread = 0 }
    function clear() { all = [] }
    property bool quiet: false
    property date until
    readonly property bool byProgram: false
    readonly property string byProgramName: ""
    property bool quietOpenEnded: false
    function setQuiet(minutes) { quiet = minutes !== 0; quietOpenEnded = minutes < 0; until = new Date(Date.now() + minutes * 60000) }
    function setQuietUntilMorning() { const d = new Date(); d.setDate(d.getDate() + 1); d.setHours(8, 0, 0, 0); setQuiet((d - Date.now()) / 60000) }
    property bool soundOn: true
    property int soundVolume: 35
    function testSound() {}
    function close(m, row) { drop(row) }
    function closeGroup(m, row) { drop(row) }
    function expire(m, row, keep) { drop(row) }
    function dismiss(m, row) { drop(row) }
    function dismissOrClose(m, row, n) { drop(row) }
    function holdTime(m, row) {}
    function giveTimeBack(m, id) {}
    function act(m, row, name, resident) { drop(row) }
    function open(m, row, n) { drop(row) }
    function reply(m, row, text, resident) { drop(row) }
    function pause(m, row) {}
    function resume(m, row) {}
    function cancel(m, row) { drop(row) }
    function expand(m, row, yes) {}
    function openUrl(url) {}
}
