.pragma library
.import "../i18n.js" as Lang
// Every text of the picker, by a short name; {theme} and {steps} are places for values.
function say(key, values) {
    switch (key) {
    case "title": return Lang.t("Appearance", values)
    case "use": return Lang.t("Use", values)
    case "inUse": return Lang.t("In use", values)
    case "old": return Lang.t("Back to the old desktop", values)
    case "oldInUse": return Lang.t("Your own desktop is in use", values)
    case "question": return Lang.t("Go back to the old desktop?", values)
    case "questionMore": return Lang.t("Panels, colors and icons become what they were before the themes. The present layout is backed up.", values)
    case "videos": return Lang.t("Show videos in the music piece too", values)
    case "videosMore": return Lang.t("When off, only music is shown. Some videos cannot be told apart from music.", values)
    case "cancel": return Lang.t("Cancel", values)
    case "goBack": return Lang.t("Go back", values)
    case "changing": return Lang.t("Changing", values)
    case "goingBack": return Lang.t("Going back to the old desktop", values)
    case "briefly": return Lang.t("The panel may disappear for a moment.", values)
    case "failed": return Lang.t("Could not switch to {theme}", values)
    case "failedMore": return Lang.t("Not done: {steps}. Your previous desktop is still in place.", values)
    case "failedPlain": return Lang.t("Nothing has changed. You can try again.", values)
    case "partly": return Lang.t("Switched to {theme}, but not completely", values)
    case "partlyMore": return Lang.t("Not done: {steps}. The desktop can be used.", values)
    case "partlyPlain": return Lang.t("One of the last steps did not finish. The desktop can be used.", values)
    case "backFailed": return Lang.t("Could not go back to the old desktop completely", values)
    case "backFailedMore": return Lang.t("Not done: {steps}. Your backup is safe.", values)
    case "backFailedPlain": return Lang.t("Your backup is safe. You can try again.", values)
    case "unread": return Lang.t("The state of the change cannot be read", values)
    case "unreadPlain": return Lang.t("It may still be running. Wait a moment and try again.", values)
    case "again": return Lang.t("Try again", values)
    case "close": return Lang.t("Close", values)
    case "none": return Lang.t("No themes installed", values)
    case "broken": return Lang.t("The themes could not be read", values)
    case "brokenMore": return Lang.t("Running the installer again fixes this.", values)
    }
    return ""
}
// the steps of tools/hfk-plasma, by their codes: they stand in a list after "Not done:" and under "Changing"
function step(code) {
    switch (code) {
    case "backup": return Lang.c("step", "backup")
    case "dock": return Lang.c("step", "dock")
    case "wallpaper": return Lang.c("step", "wallpaper")
    case "colours": return Lang.c("step", "colors and fonts")
    case "frame": return Lang.c("step", "window frame")
    case "terminal": return Lang.c("step", "terminal")
    case "dolphin": return Lang.c("step", "Dolphin")
    case "gtk": return Lang.c("step", "GTK programs")
    case "icons": return Lang.c("step", "icons")
    case "lock": return Lang.c("step", "lock screen")
    case "herdr": return Lang.c("step", "Herdr")
    case "restart": return Lang.c("step", "restart of the panel")
    case "windows": return Lang.c("step", "maximized windows")
    case "layout": return Lang.c("step", "panel layout")
    case "settings": return Lang.c("step", "terminal and Dolphin settings")
    case "files": return Lang.c("step", "GTK and Dolphin files")
    case "plasma": return Lang.c("step", "start of the panel")
    case "derived": return Lang.c("step", "GTK settings")
    }
    return code
}
