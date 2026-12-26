import QtQuick

// One instance per desktop. Hue comes from the wallpaper or the user's accent.
QtObject {
    required property var shell
    readonly property bool dark: shell.dark
    readonly property color pigment: shell.locked || (shell.automatic ? shell.scene.ridge : "gray")
    readonly property real hue: Math.max(0, pigment.hslHue)
    readonly property real chroma: Math.min(.76,pigment.hslSaturation*1.25)
    readonly property color text: Qt.hsla(hue,chroma*.36,dark ? .97 : .115,1)
    readonly property color muted: Qt.alpha(text,.78)
    readonly property color base: Qt.hsla(hue,chroma*.63,dark ? .115 : .955,1)
    readonly property color primary: Qt.hsla(hue,chroma,dark ? .81 : .30,1)
    readonly property color secondary: Qt.hsla((hue+.09)%1,chroma,.77,1)
    readonly property color contrast: Qt.hsla((hue+.48)%1,chroma,.76,1)
    readonly property color outline: Qt.alpha(text,dark ? .22 : .17)
    readonly property color shadow: Qt.hsla(hue,chroma*.5,.04,.065)
    readonly property int corner: shell.draft?.style.radius ?? 22
    readonly property string material: shell.draft?.style.material ?? "glass"
    readonly property real shine: material === "solid" ? 0 : material === "satin" ? .42 : 1
    readonly property real alpha: material === "solid" ? 1 : (shell.draft?.bar.opacity ?? 94)/100
}
