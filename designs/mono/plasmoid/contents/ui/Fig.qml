import QtQuick
// A figure whose box is exactly the height of its digits, so that it can be aligned to the pixel. "pre" hangs at the top, "post" stands on the baseline.
Item {
    id: f
    property string value
    property string pre
    property string post
    property real size: 34
    property real small: Math.max(13, Math.round(size * 0.36))
    property color color: Style.text
    property color quiet: Style.soft
    property string widest          // with it the box is always as wide as these digits, and the value stands in its middle
    readonly property TextMetrics most: TextMetrics { font: t.font; text: f.widest }
    readonly property real digits: widest ? Math.ceil(most.advanceWidth) : t.width
    readonly property real tight: widest && t.width > digits ? digits / t.width : 1       // "100" where two digits are at home: smaller, on the same baseline
    readonly property real cap: Math.round(size * 0.7)
    implicitHeight: cap
    implicitWidth: Math.ceil(digits + (pre ? p.width + gap : 0) + (post ? q.width + gap * 2 : 0))
    readonly property real gap: Math.round(size * 0.06) + 1
    Txt { id: p; visible: !!f.pre; text: f.pre; font.pixelSize: f.small; color: f.quiet; x: t.x + (t.width - t.width * f.tight) / 2 - width - f.gap; y: Math.round(f.small * 0.7) - baselineOffset }
    Txt { id: t; x: (f.pre ? p.width + f.gap : 0) + Math.round((f.digits - width) / 2); y: f.cap - baselineOffset; text: f.value; color: f.color
        transform: Scale { origin.x: t.width / 2; origin.y: t.baselineOffset; xScale: f.tight; yScale: f.tight }
        font.pixelSize: f.size; font.letterSpacing: -f.size * 0.035; elide: Text.ElideNone }
    Txt { id: q; visible: !!f.post; x: t.x + t.width + f.gap * 2; y: f.cap - baselineOffset; text: f.post; font.pixelSize: f.small; color: f.quiet }
}
