import QtQuick
import org.kde.plasma.plasma5support as P5
// Processor, graphics card, memory, disk and network speed, read from the kernel by one short shell run per sample (about 0.6 ms).
// Not ksystemstats: it refreshes twice a second for as long as anything is subscribed and takes about 5 % of a core for that, whatever is read.
Item {
    id: s
    property bool fast: false           // a panel with these numbers is open: every second instead of every 3 s
    property bool gpuOpen: false        // nvidia-smi costs 20 ms a run: every second only for its own panel, otherwise every 10 s
    property bool diskOpen: false
    property int threads: 1
    property real cpu: 0
    property real cpuTemp: NaN
    property real gpu: 0
    property real gpuTemp: NaN
    property real gpuMemUsed: 0         // memory of the graphics card, bytes
    property real gpuMemTotal: 0
    property var gpuPrograms: []        // [{name, bytes}], largest first, from 50 MB; only while gpuOpen
    property bool hasGpu: false          // a graphics card that is awake tells its load; false = nothing to show
    property bool gpuLists: false        // it also tells which programs hold its memory
    property bool settled: false         // the first answer about the graphics card is there, whatever it was
    property real battery: NaN           // 0..100, NaN = no battery
    property bool charging: false        // on the mains, also when it is full
    property real memUsed: 0
    property real memTotal: 0
    property real diskFree: 0
    property real diskTotal: 0
    property real netDown: 0            // bytes per second
    property real netUp: 0
    property var cpuHistory: []         // one value per sample, the last 60
    property var gpuHistory: []
    signal sampled()

    property string tempFile: ""
    property var links: []
    property var batteries: []
    property var cards: []              // [{kind, dev, rests, hwmon}], the one to show first
    property var last: null             // counters of the sample before
    property real gpuAt: 0
    property string gpuFrom: ""         // the card the values come from
    property var gpuIdle: null          // Intel: counter of the sample before
    property int gpuMissed: 0
    property int samples: 0

    // What the computer has. Nothing here wakes a sleeping card: names, power state and the size of the memory are kept by the kernel.
    //   temp <file>                                     processor: AMD, Intel, then ARM and others through the thermal zones
    //   card <kind> <device> <power/control> <screens in use> <hwmon folder or -> <counter file or ->
    //        kinds: nvidia; amd (its own memory); amdshared (part of the processor: only these have the sensor "vddnb"); intel
    readonly property string slowCommand: "r=/; case $(stat -f -c %T /) in overlay*|erofs|squashfs|tmpfs|composefs) r=$HOME;; esac; stat -f -c 'disk %a %S %b' \"$r\"; echo threads $(nproc --all); "
        + "t=; for w in k10temp zenpower coretemp 'cpu*thermal' 'soc*thermal' scpi_sensors; do for f in /sys/class/hwmon/hwmon*; do n=; read -r n <$f/name; case $n in $w) for i in $f/temp1_input $f/temp2_input; do [ -r $i ] && { t=$i; break 3; }; done;; esac; done; done 2>/dev/null; "
        + "[ -z \"$t\" ] && for f in /sys/class/thermal/thermal_zone*; do read -r n <$f/type && case $n in x86_pkg_temp|cpu*|soc*) [ -r $f/temp ] && { t=$f/temp; break; };; esac; done 2>/dev/null; echo temp $t; "
        + "for d in /sys/class/net/*/device; do echo link ${d%/device}; done; "
        + "for d in /sys/class/power_supply/*; do k=; o=; [ -r $d/type ] && read -r k <$d/type; [ -r $d/scope ] && read -r o <$d/scope; [ \"$k\" = Battery ] && [ \"$o\" != Device ] && [ -r $d/capacity ] && echo battery $d; done; "
        + "card() { c=on; read -r c <$2/power/control; s=0; for e in $2/drm/card*/card*-*/enabled; do v=; [ -r $e ] && read -r v <$e; [ \"$v\" = enabled ] && s=1; done; h=-; for e in $2/hwmon/hwmon*; do [ -d $e ] && h=$e && break; done; echo card $1 $2 $c $s $h ${3:--}; } 2>/dev/null; "
        + "command -v nvidia-smi >/dev/null && for d in /sys/bus/pci/drivers/nvidia/*:*; do [ -e $d ] && card nvidia $(readlink -f $d); done; "
        + "for d in /sys/class/drm/card*; do case $d in *-*) continue;; esac; v=; [ -r $d/device/vendor ] && read -r v <$d/device/vendor; p=$(readlink -f $d/device); case $v in "
        + "0x1002) [ -e $p/gpu_busy_percent ] && { k=amd; for e in $p/hwmon/hwmon*/in1_label; do [ -e $e ] && k=amdshared; done; card $k $p; };; "
        + "0x8086) for e in $d/gt/gt0/rc6_residency_ms $d/power/rc6_residency_ms $p/tile0/gt0/gtidle/idle_residency_ms; do [ -r $e ] && { card intel $p $e; break; }; done;; esac; done"
    readonly property string plainCommand: "read -r l </proc/stat; echo $l; while read -r k v u; do case $k in MemTotal:) echo total $v;; MemAvailable:) echo free $v; break;; esac; done </proc/meminfo; "
        + links.map(l => "read -r a <" + l + "/statistics/rx_bytes; read -r b <" + l + "/statistics/tx_bytes; echo net $a $b; ").join("")
        + (tempFile ? "read -r t <" + tempFile + "; echo temp $t; " : "")
    readonly property string fastCommand: plainCommand + batteries.map(b => "c=; f=; u=; read -r c <" + b + "/capacity; read -r u <" + b + "/status; for i in energy_full charge_full; do [ -r " + b + "/$i ] && read -r f <" + b + "/$i && break; done; echo battery ${c:--} ${f:--} $u; ").join("")
    // The first card that is awake and tells its load. A sleeping one (runtime_status) is passed over and not touched: every other question would wake it.
    readonly property string gpuCommand: "z=; " + cards.map((c, i) => "s=; read -r s <" + c.dev + "/power/runtime_status; case $s in suspend*|resuming) z=1;; *) " + ask(c, i) + " esac; ").join("") + "[ -n \"$z\" ] && echo asleep || echo none"
    function ask(c, i) {
        const take = (name, file) => name + "=; [ -r " + file + " ] && read -r " + name + " <" + file + "; "
        if (c.kind === "nvidia") return "a=$(nvidia-smi -i " + address(c) + " --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits) && { echo \"" + i + ",$a\"; exit; };;"
        const heat = c.hwmon === "-" ? "t=; " : take("t", c.hwmon + "/temp1_input") + "[ -z \"$t\" ] && { " + take("t", c.hwmon + "/temp2_input") + "}; "
        if (c.kind === "intel") return take("a", c.counter) + heat + "[ -n \"$a\" ] && { echo \"" + i + ",$a,$t\"; exit; };;"
        // gpu_busy_percent is the state of one moment: drawing one picture shows as 99. The middle one of three moments counts
        const busy = c.dev + "/gpu_busy_percent", middle = "a=$(for n in 1 2 3; do [ $n = 1 ] || sleep .1; cat " + busy + "; done 2>/dev/null | sort -n | sed -n 2p); "
        return middle + heat + (c.kind === "amd" ? take("u", c.dev + "/mem_info_vram_used") + take("m", c.dev + "/mem_info_vram_total") : "u=; m=; ") + "[ -n \"$a\" ] && { echo \"" + i + ",$a,$t,$u,$m\"; exit; };;"
    }
    function address(c) { return c.dev.slice(c.dev.lastIndexOf("/") + 1) }
    // name of the program and MB for each process; the name comes from the kernel, because pmon shows an argument for some; one that started itself through /proc/self/exe is called "exe" there
    readonly property string gpuProgramsCommand: "nvidia-smi pmon -c 1 -s m" + (gpuFrom ? " -i " + gpuFrom : "") + " | while read -r i p t m r; do [ \"$m\" -gt 0 ] 2>/dev/null && read -r n </proc/$p/comm && { [ \"$n\" != exe ] || { n=$(readlink /proc/$p/exe); n=${n##*/}; }; echo \"$m $n\"; }; done"

    P5.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            const text = String(data["stdout"] || "")
            if (source === s.slowCommand) s.readSlow(text)
            else if (source.endsWith("echo none")) { if (source === s.gpuCommand) s.readGpu(text) }        // an answer about the cards as they were before says nothing
            else if (source.startsWith("nvidia-smi pmon")) { if (source === s.gpuProgramsCommand && s.gpuLists) s.readGpuPrograms(text) }
            else s.readFast(text)
        }
    }
    Timer { interval: s.fast ? 1000 : 3000; running: true; repeat: true; onTriggered: s.sample() }
    Timer { interval: s.diskOpen ? 5000 : 60000; running: true; repeat: true; onTriggered: shell.connectSource(s.slowCommand) }
    Timer { id: soon; interval: 500; onTriggered: s.sample() }   // the load needs two samples; do not wait 3 s for the first number
    Component.onCompleted: shell.connectSource(slowCommand)
    onFastChanged: if (fast) sample()
    onGpuOpenChanged: if (gpuOpen) askGpu(); else gpuPrograms = []
    Timer { interval: 3000; running: s.gpuOpen && s.gpuLists; repeat: true; triggeredOnStart: true; onTriggered: shell.connectSource(s.gpuProgramsCommand) }
    onDiskOpenChanged: if (diskOpen) shell.connectSource(slowCommand)

    function sample() {
        // a battery changes slowly, and asking it costs more than all the rest
        shell.connectSource(batteries.length && samples++ % 5 === 0 ? fastCommand : plainCommand)
        if (gpuOpen || Date.now() - gpuAt > gpuPause) askGpu()
        sampled()
    }
    // A laptop's second card falls asleep only when nobody asks it anything. While it does nothing and lights no screen it is left alone for a minute at a time;
    // when it sleeps, only its power state is read. The same pause after a card that gave no answer twice.
    readonly property int gpuPause: gpuMissed > 1 || cards.some(c => c.rests && address(c) === gpuFrom) && gpu < 1 ? 59000 : 9500
    function askGpu() { gpuAt = Date.now(); if (cards.length) shell.connectSource(gpuCommand); else noGpu() }
    function noGpu() { if (settled && !hasGpu) return; settled = true; hasGpu = gpuLists = false; gpu = gpuMemUsed = gpuMemTotal = 0; gpuTemp = NaN; gpuFrom = ""; gpuIdle = null; gpuHistory = []; gpuPrograms = [] }
    function readSlow(text) {
        const first = memTotal === 0, found = [], power = [], seen = []
        let heat = ""
        for (const line of text.split("\n")) {
            const w = line.trim().split(" ")
            if (w[0] === "disk") { diskFree = w[1] * w[2]; diskTotal = w[3] * w[2] }
            else if (w[0] === "threads") threads = Math.max(1, Number(w[1]) || 1)
            else if (w[0] === "temp") heat = w[1] ?? ""
            else if (w[0] === "battery") power.push(w[1])
            else if (w[0] === "card") seen.push({ kind: w[1], dev: w[2], rests: w[3] === "auto" && w[4] === "0", hwmon: w[5], counter: w[6] })
            else if (w[0] === "link" && w[1].indexOf("*") < 0) found.push(w[1])
        }
        tempFile = heat
        if (found.join() !== links.join()) links = found
        if (power.join() !== batteries.join()) { batteries = power; samples = 0 }
        if (!power.length) { battery = NaN; charging = false }
        const order = ["nvidia", "amd", "intel", "amdshared"]
        seen.sort((a, b) => order.indexOf(a.kind) - order.indexOf(b.kind))
        if (JSON.stringify(seen) !== JSON.stringify(cards)) { cards = seen; gpuAt = 0 }
        if (first) { sample(); soon.start() }
    }
    function readFast(text) {
        const now = { at: Date.now(), busy: 0, all: 0, down: 0, up: 0, links: links.length }
        let free = 0, total = 0, temp = NaN, full = 0, held = 0, shares = [], mains = true
        for (const line of text.split("\n")) {
            const w = line.trim().split(/\s+/)
            if (w[0] === "cpu") {
                const n = w.slice(1, 9).map(Number)
                now.all = n.reduce((a, b) => a + b, 0)
                now.busy = now.all - n[3] - n[4]
            } else if (w[0] === "total") total = w[1] * 1024
            else if (w[0] === "free") free = w[1] * 1024
            else if (w[0] === "net") { now.down += Number(w[1]) || 0; now.up += Number(w[2]) || 0 }
            else if (w[0] === "temp") temp = w[1] / 1000
            else if (w[0] === "battery" && w[1] !== "-") {
                const share = Math.min(100, Number(w[1])), size = Number(w[2]) || 0
                shares.push(share); full += size; held += size * share
                if (w[3] === "Discharging") mains = false
            }
        }
        if (total > 0) { memTotal = total; memUsed = total - free }
        cpuTemp = temp > 0 ? temp : NaN
        // two batteries count by their size, when both tell it
        if (shares.length) { battery = shares.length > 1 && full > 0 ? held / full : shares.reduce((a, b) => a + b, 0) / shares.length; charging = mains }
        if (last && now.all > last.all) {
            cpu = Math.max(0, Math.min(100, (now.busy - last.busy) / (now.all - last.all) * 100))
            cpuHistory = cpuHistory.concat(cpu).slice(-60)
            if (hasGpu) gpuHistory = gpuHistory.concat(gpu).slice(-60)
            const seconds = (now.at - last.at) / 1000
            if (seconds > 0 && now.links === last.links) {
                netDown = Math.max(0, (now.down - last.down) / seconds)
                netUp = Math.max(0, (now.up - last.up) / seconds)
            }
        }
        last = now
    }
    function readGpu(text) {
        const w = text.trim().split("\n")[0].split(",").map(v => parseFloat(v)), card = cards[w[0]]
        // one missed answer is no reason to take the piece away; a sleeping card is
        if (text.startsWith("asleep")) { gpuMissed = 0; noGpu(); return }
        if (!card || isNaN(w[1])) { if (++gpuMissed > 1 || !hasGpu) noGpu(); return }
        gpuMissed = 0
        const from = address(card)
        if (from !== gpuFrom) { gpuFrom = from; gpuIdle = null; gpuHistory = []; gpuPrograms = [] }
        if (card.kind === "intel") {
            // milliseconds the card has rested so far. Two looks give the share of the time it was awake: a little more than its load, and all the kernel tells without root
            const now = { at: Date.now(), rested: w[1] }, was = gpuIdle
            gpuIdle = now
            if (!was || now.at - was.at < 400 || now.at - was.at > 90000) {      // or the computer slept in between
                if (!was) again.start(); return }
            if (now.rested === 0) { noGpu(); return }        // it is not allowed to rest: then the counter says nothing
            gpu = Math.max(0, Math.min(100, 100 - (now.rested - was.rested) / (now.at - was.at) * 100))
        } else gpu = Math.max(0, Math.min(100, w[1]))
        gpuHistory = gpuHistory.slice(0, -1).concat(gpu)        // the newest place of the line is the value that is shown
        gpuTemp = w[2] > 0 ? (card.kind === "nvidia" ? w[2] : w[2] / 1000) : NaN
        const unit = card.kind === "nvidia" ? 1048576 : 1
        gpuMemUsed = w[4] > 0 && w[3] > 0 ? w[3] * unit : 0
        gpuMemTotal = w[4] > 0 ? w[4] * unit : 0
        gpuLists = card.kind === "nvidia"; hasGpu = true; settled = true
    }
    Timer { id: again; interval: 1000; onTriggered: s.askGpu() }
    function readGpuPrograms(text) {
        if (!gpuOpen) return
        const sum = ({})
        for (const line of text.split("\n")) { const m = line.match(/^(\d+) (.+)$/); if (m) sum[m[2]] = (sum[m[2]] ?? 0) + Number(m[1]) }
        gpuPrograms = Object.keys(sum).filter(n => sum[n] >= 50).map(n => ({ name: n, bytes: sum[n] * 1048576 })).sort((a, b) => b.bytes - a.bytes).slice(0, 6)
    }
}
