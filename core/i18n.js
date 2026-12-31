.pragma library
.import "languages/tr.js" as Tr
// Words and formats, for core/ and the themes: import "…/i18n.js" as Lang
// The texts stand in English in the code: Lang.t("Until {time}", { time: … }). Other languages: one file each in languages/, entered in `tables` below; what it lacks is said in English.
// Test: designs/coretest/language-test.py. It reads the code, so every text is written out in the call, never put together or handed over in a variable.
// Two things of the system that can differ (System Settings > Region & Language): the language, for all words, months and weekdays too, and the formats: clock, order of a date, decimal sign, first day of the week.

const tables = { tr: Tr }

// "en", or the first of the person's languages there is a table for. Qt reads them as KDE does: LANGUAGE, then LC_ALL, LC_MESSAGES, LANG
let chosen = ""
function pick(wanted) {
    for (const name of wanted)
        for (let n = String(name).replace(/_/g, "-"); n; n = n.includes("-") ? n.slice(0, n.lastIndexOf("-")) : "") {
            if (tables[n]) return n
            if (n === "en") return n
        }
    return "en"
}
function language() { return chosen || (chosen = pick(Qt.locale().uiLanguages)) }

function fill(text, values) { return values ? text.replace(/\{(\w+)\}/g, (all, name) => values[name] ?? "") : text }
function t(text, values) { return fill(tables[language()]?.texts[text] ?? text, values) }
// the same English word for two things: `about` says which. In the table: "about|text"
function c(about, text, values) { return fill(tables[language()]?.texts[about + "|" + text] ?? text, values) }
// with a number, {n}. In the table under the text for many: one text, or a list of as many as the language has forms; form(n) says which. An entry under the text for one, if there is one, is for exactly 1
function n(count, one, many, values) {
    const table = tables[language()], own = count === 1 && table?.texts[one] ? table.texts[one] : table?.texts[many]
    return fill(own === undefined ? (count === 1 ? one : many) : Array.isArray(own) ? own[table.form(count)] : own, Object.assign({ n: count }, values))
}

// ---- numbers
let formats_ = null
function formats() { return formats_ ?? (formats_ = Qt.locale()) }
function known(v) { return typeof v === "number" && isFinite(v) }
function number(v, digits) { return known(v) ? v.toLocaleString(formats(), "f", digits ?? 0) : "–" }
function percent(v, digits) { return known(v) ? t("{n}%", { n: number(v, digits) }) : "–" }
function percentFirst() { return t("{n}%").startsWith("%") }        // where the sign is drawn apart from its number
const GB = 1073741824, MB = 1048576
function size(bytes) { return !known(bytes) ? "–" : bytes >= GB ? number(bytes / GB, 1) + " GB" : number(bytes / MB) + " MB" }
function speed(bytes) { return !known(bytes) ? "–" : bytes >= MB ? number(bytes / MB, 1) + " " + t("MB/s") : Math.round(bytes / 1024) + " " + t("KB/s") }

// ---- clock and calendar
function clockFormat() { return formats().timeFormat(1).replace(/[:.]ss/, "") }          // 1 = short; "HH:mm" or "h:mm AP"
function time(date) { return Qt.formatTime(date, clockFormat()) }
// [figures, "" or the half of the day], where only the figures are large
function clock(date) { const s = time(date), m = s.match(/\d+\D\d+/); return m ? [m[0], s.replace(m[0], "").trim()] : [s, ""] }
let dayFirst_
function dayFirst() { if (dayFirst_ === undefined) { const f = formats().dateFormat(0).replace(/d{3,}/g, ""); dayFirst_ = f.indexOf("d") < f.indexOf("M") } return dayFirst_ }        // 0 = long
function written(date, dayFirstText, monthFirstText) { return date.toLocaleDateString(Qt.locale(language()), dayFirst() ? dayFirstText : monthFirstText) }
function dayMonth(date) { return written(date, t("d MMMM"), t("MMMM d")) }               // 31 December
function dayMonthShort(date) { return written(date, t("d MMM"), t("MMM d")) }            // 31 Dec
function dayShort(date) { return written(date, t("ddd d MMM"), t("ddd, MMM d")) }        // Thu 31 Dec
function dayLong(date) { return written(date, t("dddd, d MMMM"), t("dddd, MMMM d")) }    // Thursday, 31 December
function weekday(date) { return Qt.locale(language()).standaloneDayName(date.getDay(), 0) }
function weekdayShort(date) { return Qt.locale(language()).standaloneDayName(date.getDay(), 1) }
function month(date) { return Qt.locale(language()).standaloneMonthName(date.getMonth(), 0) }
// the head of a calendar, and how many places before the first of the month stay empty
function fromFirst(names) { const at = formats().firstDayOfWeek % 7; return names.slice(at).concat(names.slice(0, at)) }
function weekdays() { return fromFirst(t("Sun Mon Tue Wed Thu Fri Sat").split(" ")) }
function weekdaysNarrow() { return fromFirst(t("Su Mo Tu We Th Fr Sa").split(" ")) }
function lead(first) { return (first.getDay() - formats().firstDayOfWeek % 7 + 7) % 7 }

// ---- letters
// for a search that forgives: no case, no accents, one kind of i
function fold(s) { return String(s).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/\u0131/g, "i").trim() }
function capital(s) { return s.charAt(0).toUpperCase() + s.slice(1) }
