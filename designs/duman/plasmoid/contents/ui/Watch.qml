import QtQuick
import "core/i18n.js" as Lang
// What needs attention, for the system piece and its panel. A value has to fall clearly below its limit before it is calm again, so that nothing flickers at the limit.
QtObject {
    id: w
    required property var d
    readonly property int cpuLimit: 90       // °C
    readonly property int gpuLimit: 83
    readonly property int fullLimit: 90      // %
    readonly property real diskUsed: d.diskTotal > 0 ? (d.diskTotal - d.diskFree) / d.diskTotal * 100 : NaN
    property bool cpuHot: false
    property bool gpuHot: false
    property bool gpuFull: false
    property bool memFull: false
    property bool diskFull: false
    readonly property bool any: cpuHot || gpuHot || gpuFull || memFull || diskFull
    readonly property string text: [cpuHot ? Lang.t("The CPU is too hot") : "", gpuHot ? Lang.t("The GPU is too hot") : "", gpuFull ? Lang.t("GPU memory is almost full") : "", memFull ? Lang.t("Memory is almost full") : "", diskFull ? Lang.t("Disk is almost full") : ""].filter(t => t).join("   ·   ")
    readonly property real cpuTemp: d.cpuTemp
    readonly property real gpuTemp: d.gpuTemp
    readonly property real gpuMem: d.gpuMem ?? 0
    readonly property real mem: d.mem
    onCpuTempChanged: cpuHot = cpuTemp >= cpuLimit - (cpuHot ? 3 : 0)
    onGpuTempChanged: gpuHot = gpuTemp >= gpuLimit - (gpuHot ? 3 : 0)
    onGpuMemChanged: gpuFull = gpuMem > fullLimit - (gpuFull ? 2 : 0)
    onMemChanged: memFull = mem > fullLimit - (memFull ? 2 : 0)
    onDiskUsedChanged: diskFull = diskUsed > fullLimit - (diskFull ? 1 : 0)
}
