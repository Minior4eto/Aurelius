import QtQuick
import "Style.js" as Style
import "Network.js" as Network
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Item {
    id: bar
    required property var shell
    required property date now
    readonly property var prefs: shell.draft?.bar
    readonly property string layout: prefs?.layout ?? "floating"
    readonly property bool minimal: layout === "minimal"
    readonly property bool split: layout === "split" && width >= 600
    readonly property bool islands: minimal || layout === "islands" || layout === "split"
    readonly property bool compact: minimal || width < 900
    readonly property var names: ({ram:"Memory", disk:"Storage", volume:"Audio", power:"Battery",
                                   scene:"Scene", agents:"Agents", network:"Network"})
    readonly property var order: prefs?.order ?? []
    readonly property int divider: order.indexOf("clock")
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: bar.sink ? [bar.sink] : [] }
    readonly property var audio: sink?.audio
    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: !!(battery?.isPresent && battery.isLaptopBattery)
    function enabledReading(key) {
        return prefs?.[key] === "on" && (key !== "power" || hasBattery)
    }
    property var route: null
    readonly property bool watchNetwork: shell.visible && ((!minimal && prefs?.network === "on")
        || (shell.editing && (shell.modulesOpen || shell.page === 3)))
    onWatchNetworkChanged: if (watchNetwork) refresh.restart()
    Timer {
        id: refresh
        interval: 180
        onTriggered: {
            if (!bar.watchNetwork) return
            if (snapshot.running) restart()
            else snapshot.running = true
        }
    }
    Process {
        id: snapshot
        command: ["ip","-j","route","show","table","all"]
        stdout: StdioCollector { onStreamFinished: bar.route = Network.route(text) }
        onExited: code => { if (code !== 0) bar.route = null }
    }
    // One passive netlink subscription. Ignore event contents and coalesce bursts.
    Process {
        id: changes
        command: ["ip","monitor","link","route"]
        running: bar.watchNetwork
        stdout: SplitParser { onRead: refresh.restart() }
    }
    Timer {
        interval: 30000; repeat: true
        running: bar.watchNetwork && !changes.running
        onTriggered: refresh.restart()
    }
    property string memory: "–"
    property string disk: "–"
    readonly property var values: ({
        network: route?.label ?? "Net –",
        ram: "RAM " + memory,
        disk: "Disk " + disk,
        volume: !audio ? "Audio –" : audio.muted ? "Muted" : "Vol " + Math.round(audio.volume*100) + "%",
        power: hasBattery ? "Bat " + Math.round(battery.percentage*100) + "%" : "Bat –",
        agents: "Claude –   Codex –",
        scene: shell.imageReady ? "Photo" : shell.night ? "Moonrise" : "Daybreak"
    })
    readonly property var symbols: ({
        network: route?.label === "Wi-Fi" ? "wifi" : "network",
        scene: shell.imageReady ? "photo" : shell.night ? "moon" : "sun",
        agents: "terminal", volume: audio?.muted ? "mute" : "volume"
    })
    function caption(key) {
        return values[key].replace(/^(RAM|Disk|Vol|Bat) /,"")
    }
    readonly property bool inspecting: shell.editing && shell.modulesOpen
    function wanted(key) {
        return shell.visible && (inspecting || leftKeys.includes(key) || rightKeys.includes(key))
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const data = text()
            const total = data.match(/MemTotal:\s+(\d+)/)
            const free = data.match(/MemAvailable:\s+(\d+)/)
            bar.memory = total && free ? Math.round((total[1]-free[1])*1024/1000000) + " MB" : "–"
        }
        onLoadFailed: bar.memory = "–"
    }
    Timer {
        interval: 10000; repeat: true; triggeredOnStart: true
        running: bar.wanted("ram")
        onTriggered: mem.reload()
    }
    Process {
        id: usage
        command: ["df","-P","/"]
        stdout: StdioCollector {
            onStreamFinished: bar.disk = text.match(/\d+%/)?.[0] ?? "–"
        }
        onExited: code => { if (code !== 0) bar.disk = "–" }
    }
    Timer {
        interval: 60000; repeat: true; triggeredOnStart: true
        running: bar.wanted("disk")
        onTriggered: usage.running = true
    }

    // Allocate each side independently. Keep the clock and controls reachable.
    function group(first, space) {
        if (minimal) return []
        const keys = first ? order.slice(0,divider) : order.slice(divider+1)
        let result = []
        for (const key of keys) {
            if (!enabledReading(key)) continue
            const length = Math.ceil(metrics.advanceWidth(caption(key))) + 36
            if (length <= space) {
                result.push(key)
                space -= length
            }
        }
        return result
    }
    FontMetrics { id: metrics; font.family: Style.family; font.pixelSize: Style.body }
    readonly property real side: (width-time.width)/2 - 44
    readonly property var leftKeys: group(true, compact ? 0 : side-(shell.workspace > 5 ? 244 : 212))
    readonly property var rightKeys: group(false, side-80)
    readonly property bool overflow: !minimal && order.some(key => enabledReading(key)
        && !leftKeys.includes(key) && !rightKeys.includes(key))
    component Reading: Row {
        id: reading
        required property string modelData
        height: bar.height
        spacing: 5
        Symbol {
            anchors.verticalCenter: parent.verticalCenter
            glyph: bar.symbols[reading.modelData] ?? reading.modelData
            color: bar.shell.derived
        }
        Caption { text: bar.caption(reading.modelData) }
        opacity: hoverReading.hovered ? 1 : modelData === "agents" ? .72 : .91
        scale: hoverReading.hovered ? 1.035 : 1
        Behavior on scale { Motion {} }
        Behavior on opacity { NumberAnimation { duration: Style.quick } }
        HoverHandler { id: hoverReading; cursorShape: Qt.PointingHandCursor }
        ToolTip.visible: hoverReading.hovered
        ToolTip.delay: 350
        readonly property bool statusReading: modelData === "network" || modelData === "power"
        ToolTip.text: bar.names[modelData] + (statusReading ? "  ·  Status" : "  ·  Edit modules")
        TapHandler { onTapped: statusReading ? bar.shell.openStatus() : bar.shell.editModules() }
    }
    visible: !!prefs
    x: layout === "full" ? 0 : 16
    y: x ? 9 : 0
    width: parent.width - 2*x
    height: prefs?.height ?? 34

    component Surface: Glass {
        theme: bar.shell.theme
        elevated: !!bar.x
        height: bar.height
        radius: bar.x ? Math.min(height/2,bar.prefs?.radius ?? 16) : 0
    }
    component BarButton: Symbol {
        anchors.verticalCenter: parent.verticalCenter
        extent: 19
        color: hover.hovered ? bar.shell.ink : bar.shell.derived
        scale: hover.hovered ? 1.12 : 1
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        Behavior on scale { Motion {} }
    }
    component Caption: Text {
        height: bar.height
        verticalAlignment: Text.AlignVCenter
        color: bar.shell.ink
        font { family: Style.family; pixelSize: Style.body }
        elide: Text.ElideRight
    }
    component Rule: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1; height: 13; color: bar.shell.edge
    }
    Surface { visible: !bar.islands; width: parent.width }
    Surface { visible: bar.islands; width: leftGroup.width + 28 }
    Surface {
        visible: bar.islands && !bar.split
        anchors.horizontalCenter: parent.horizontalCenter
        width: time.width + 30
    }
    Surface {
        visible: bar.islands
        anchors.right: parent.right
        width: rightGroup.width + 28 + (bar.split ? time.width + 22 : 0)
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: bar.shell.editing = true
    }
    Row {
        id: leftGroup
        x: Style.inset-2
        height: parent.height
        spacing: bar.compact ? 5 : Style.gap
        BarButton {
            glyph: "mark"
            Accessible.name: "Appearance"
            TapHandler { onTapped: bar.shell.editing = true }
        }
        Rule {}
        Repeater {
            model: bar.compact ? [bar.shell.workspace] :
                [1,2,3,4,5].concat(bar.shell.workspace > 5 ? [bar.shell.workspace] : [])
            Rectangle {
                id: tile
                required property int modelData
                readonly property bool active: modelData === bar.shell.workspace && modelData > 0
                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: Math.min(22,bar.height-4)
                radius: Math.min(height/2,bar.prefs?.radius ?? 16)
                Behavior on color { ColorAnimation { duration: Style.quick; easing.type: Easing.OutCubic } }
                color: active ? bar.shell.accent : hover.hovered ? Qt.alpha(bar.shell.ink,.14) : "transparent"
                Caption {
                    anchors.centerIn: parent
                    text: tile.modelData || "–"
                    color: tile.active ? bar.shell.onColour(bar.shell.accent) : bar.shell.ink
                    font.bold: tile.active
                }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                ToolTip.visible: hover.hovered
                ToolTip.delay: 450
                ToolTip.text: "Switch to workspace " + modelData
                TapHandler {
                    enabled: tile.modelData > 0
                    onTapped: Quickshell.execDetached(["hyprctl","dispatch","hl.dsp.focus({workspace=" + tile.modelData + "})"])
                }
            }
        }
        Rule { visible: bar.leftKeys.length > 0 }
        Repeater { model: bar.leftKeys; Reading {} }
    }
    Caption {
        id: time
        x: bar.split ? rightGroup.x-width-22 : (bar.width-width)/2
        text: Qt.formatDateTime(bar.now, bar.width < 630 || bar.minimal || bar.prefs?.date !== "on"
                                ? "HH:mm" : "HH:mm    ddd  d MMM")
        font { weight: Font.DemiBold; pixelSize: 14; letterSpacing: .45 }
        color: bar.shell.derived
        TapHandler { onTapped: bar.shell.calendarOpen = !bar.shell.calendarOpen }
    }
    Row {
        id: rightGroup
        anchors.right: parent.right
        anchors.rightMargin: Style.inset-2
        height: parent.height
        spacing: Style.gap+6
        Repeater { model: bar.rightKeys; Reading {} }
        Caption {
            visible: bar.overflow && bar.width > 330
            text: "•••"
            TapHandler { onTapped: bar.shell.editModules() }
        }
        Rule { visible: bar.rightKeys.length > 0 }
        BarButton {
            glyph: "controls"
            Accessible.name: "Control centre"
            MouseArea {
                anchors.fill: parent; anchors.margins: -5
                cursorShape: Qt.PointingHandCursor
                onClicked: bar.shell.editing ? bar.shell.cancel() : bar.shell.openControls()
            }
        }
    }
}
