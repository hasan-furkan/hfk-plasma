.pragma library
// Which of the players a dock shows, and what tells a video from a song. No names of players here: only what every player says about itself.
// Tests: tools/players-test.py

// url: xesam:url. types: SupportedMimeTypes of a program. picture: width / height of the cover, 0 = unknown.
// In doubt it is music, so that no song ever disappears. The title is never looked at.
function isVideo(p) {
    const url = String(p.url || "").toLowerCase(), at = url.match(/^[a-z][a-z0-9+.-]*:\/\/([^\/?#:]*)/), host = at ? at[1] : ""
    if (/^file:/.test(url)) {
        const end = (url.split(/[?#]/)[0].match(/\.([a-z0-9]+)$/) || [])[1] || ""
        if (["mkv", "mp4", "m4v", "avi", "mov", "webm", "mpg", "mpeg", "wmv", "flv", "ogv", "ts", "m2ts", "3gp", "vob"].includes(end)) return true
        if (end) return false
    }
    if (p.album) return false                                       // films and clips have none
    if (/(^|\.)music\./.test(host)) return false                    // the music half of a video site
    if (/(^|\.)(youtube(-nocookie)?\.com|youtu\.be|vimeo\.com|dailymotion\.com|twitch\.tv|netflix\.com|primevideo\.com|disneyplus\.com)$/.test(host)) return true
    if (p.picture >= 1.3) return true                               // a song has a square cover, a video its own still, 16:9 or 4:3
    const types = p.types || []
    if (types.length && types.some(t => /^video\//.test(t)) && !types.some(t => /^audio\//.test(t))) return true
    return false
}

// A file without a title of its own is called by its name, as its player does.
function fileName(url) {
    const m = String(url || "").split(/[?#]/)[0].match(/^file:.*\/([^\/]+)$/)
    if (!m) return ""
    let n = m[1]
    try { n = decodeURIComponent(n) } catch (e) {}
    return n.replace(/(.)\.[A-Za-z0-9]{1,5}$/, "$1")
}

// players: [{playing, titled, video, fresh, since, order, id}]; since = when it last started to play (a rising number, 0 = never while we looked);
// fresh = it was paused less than a minute ago. picked = id of the one chosen by hand, "" = none.
function shows(p, videos) { return (p.playing || p.titled) && (!p.video || videos) }
// Answers its place, -1 = none. The one chosen by hand; then a playing one before a paused one; a video that has long been paused after every song; of several the one that started last.
function choose(players, videos, picked) {
    const hand = picked ? players.findIndex(p => p.id === picked && shows(p, videos)) : -1
    if (hand >= 0) return hand
    let best = -1
    const rank = p => [p.playing ? 2 : p.video && !p.fresh ? 0 : 1, p.since || 0, -(p.order || 0)]
    players.forEach((p, i) => {
        if (!shows(p, videos)) return
        if (best < 0) { best = i; return }
        const a = rank(p), b = rank(players[best]), at = a.findIndex((v, k) => v !== b[k])
        if (at >= 0 && a[at] > b[at]) best = i
    })
    return best
}
