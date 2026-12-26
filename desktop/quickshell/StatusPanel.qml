import QtQuick
import "Style.js" as Style
import Quickshell.Io
import Quickshell.Services.UPower
import "Network.js" as Network

Column {
    id: panel
    required property var bar
    readonly property var shell: bar.shell
    readonly property var route: bar.route
    readonly property var battery: bar.battery
    readonly property string device: route?.device ?? ""
    property var previous: null
    property var speed: null
    property var history: []
    spacing: 12

    function reset() {
        previous = null
        speed = null
        history = []
        if (visible && device) stats.reload()
    }
    onDeviceChanged: reset()
    onVisibleChanged: reset()
    FileView {
        id: stats
        path: "/proc/net/dev"
        onLoaded: {
            if (!panel.visible || !panel.device) return
            const next = Network.counters(text(),panel.device,Date.now())
            panel.speed = Network.rates(panel.previous,next)
            panel.previous = next
            panel.history = panel.speed ? panel.history.slice(-29).concat([panel.speed]) : []
        }
        onLoadFailed: { panel.previous = null; panel.speed = null; panel.history = [] }
    }
    Timer {
        interval: 1000; repeat: true
        running: panel.visible && !!panel.device
        onTriggered: stats.reload()
    }

    component Label: Text {
        font.family: Style.family
        color: panel.shell.ink
        font.pixelSize: Style.caption
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component Card: Rectangle {
        width: panel.width
        radius: 16
        color: Qt.alpha(panel.shell.ink,.055)
        border.color: Qt.alpha(panel.shell.ink,.09)
    }
    component Toggle: Chip {
        id: toggle
        required property string key
        ink: panel.shell.ink; tint: panel.shell.derived
        chosen: panel.bar.prefs?.[key] === "on"
        text: chosen ? "On bar" : "Hidden"
        Accessible.name: panel.bar.names[key]+" on bar"
        onClicked: panel.shell.change("bar",key,chosen ? "off" : "on")
    }

    Card {
        height: 254
        Label {
            x: 16; y: 17; text: "Network"; font { pixelSize: 18; bold: true }
        }
        Toggle { key: "network"; anchors.right: parent.right; anchors.rightMargin: 14; y: 12 }
        Label {
            x: 16; y: 54; width: parent.width-32
            color: panel.shell.derived
            text: !panel.route ? "Route information unavailable"
                : !panel.device ? "No active default route" : panel.route.label+"   ·   "+panel.device
        }
        Rectangle {
            x: 16; y: 86; width: parent.width-32; height: 76
            radius: 10; color: Qt.alpha(panel.shell.ink,.055)
            Canvas {
                id: graph
                anchors.fill: parent; anchors.margins: 9
                readonly property var samples: panel.history
                onSamplesChanged: if (visible) requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    let high = 1024
                    for (const sample of samples) high = Math.max(high,sample.rx,sample.tx)
                    for (const key of ["rx","tx"]) {
                        c.beginPath()
                        c.lineWidth = 2
                        c.strokeStyle = key === "rx" ? panel.shell.derived : panel.shell.ink
                        for (let i=0;i<samples.length;i++) {
                            const x = width*(30-samples.length+i)/29
                            const y = height/2+(key === "rx" ? -1 : 1)*(2+(height/2-4)*samples[i][key]/high)
                            if (i === 0) c.moveTo(x,y)
                            else c.lineTo(x,y)
                        }
                        c.stroke()
                    }
                }
            }
            Label {
                anchors.centerIn: parent
                visible: !panel.speed
                text: !panel.device ? "No route data" : "Waiting for traffic counters…"
                opacity: .73
            }
        }
        Row {
            x: 16; y: 174
            Repeater {
                model: ["rx","tx"]
                Column {
                    required property string modelData
                    spacing: 3
                    width: (panel.width-32)/2
                    Label {
                        text: parent.modelData === "rx" ? "↓  Download" : "↑  Upload"
                        color: parent.modelData === "rx" ? panel.shell.derived : panel.shell.ink
                    }
                    Label {
                        text: Network.format(panel.speed?.[parent.modelData])
                        font { pixelSize: 17; bold: true }
                    }
                }
            }
        }
        Label { x: 16; y: 228; text: "Local interface   ·   Last 30 seconds"; opacity: .7; font.pixelSize: 12 }
    }
    Card {
        height: panel.bar.hasBattery ? 151 : 101
        Label { x: 16; y: 17; text: "Battery"; font { pixelSize: 18; bold: true } }
        Toggle { key: "power"; anchors.right: parent.right; anchors.rightMargin: 14; y: 12 }
        Label {
            x: 16; y: 55; width: parent.width-32
            text: panel.bar.hasBattery ? Math.round(panel.battery.percentage*100)+"%   ·   "+
                UPowerDeviceState.toString(panel.battery.state) : "No laptop battery detected"
        }
        Rectangle {
            visible: panel.bar.hasBattery
            x: 16; y: 87; width: parent.width-32; height: 8; radius: 4
            color: Qt.alpha(panel.shell.ink,.12)
            Rectangle {
                height: parent.height; radius: 4; color: panel.shell.derived
                width: parent.width*Math.max(0,Math.min(1,panel.battery?.percentage ?? 0))
            }
        }
        Label {
            visible: panel.bar.hasBattery
            x: 16; y: 111
            text: UPower.onBattery ? "Running on battery" : "External power"
        }
    }
    Label {
        width: parent.width; wrapMode: Text.Wrap
        text: "Bar switches change visibility only. Battery status appears when a battery is present."
        opacity: .8
    }
}
