import QtQuick
import QtQuick.Controls
import Quickshell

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
    readonly property bool power: prefs?.power === "on" && !minimal
    visible: !!prefs
    x: layout === "full" ? 0 : 16
    y: x ? 9 : 0
    width: parent.width - 2*x
    height: prefs?.height ?? 34

    component Surface: Rectangle {
        height: bar.height
        radius: bar.x ? height/2 : 0
        color: bar.shell.glass
        border.color: bar.shell.edge
    }
    component Caption: Text {
        height: bar.height
        verticalAlignment: Text.AlignVCenter
        color: bar.shell.ink
        font.pixelSize: 13
        elide: Text.ElideRight
    }
    component Rule: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1; height: 15; color: bar.shell.edge
    }
    Surface { visible: !bar.islands; width: parent.width }
    Surface { visible: bar.islands; width: left.width + 28 }
    Surface {
        visible: bar.islands && !bar.split
        anchors.horizontalCenter: parent.horizontalCenter
        width: time.width + 30
    }
    Surface {
        visible: bar.islands
        anchors.right: parent.right
        width: right.width + 28 + (bar.split ? time.width + 22 : 0)
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: bar.shell.editing = true
    }
    Row {
        id: left
        x: 14
        height: parent.height
        spacing: bar.compact ? 5 : 8
        Caption {
            text: "Λ"
            font { pixelSize: 20; bold: true }
            color: bar.shell.derived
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
                height: Math.min(24,bar.height-4)
                radius: 6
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
        Rule { visible: agents.visible }
        Caption {
            id: agents
            visible: !bar.compact && bar.prefs?.agents === "on"
            text: bar.width > 1050 ? "✳  Claude  –     ›_  Codex  –" : "✳  –    ›_  –"
            width: Math.min(implicitWidth,Math.max(0,bar.width/2 - 370))
        }
    }
    Caption {
        id: time
        x: bar.split ? right.x-width-22 : (bar.width-width)/2
        text: Qt.formatDateTime(bar.now, bar.width < 630 || bar.minimal || bar.prefs?.date !== "on"
                                ? "HH:mm" : "HH:mm    ddd  d MMM")
        font { bold: true; pixelSize: 14 }
        TapHandler { onTapped: bar.shell.calendarOpen = !bar.shell.calendarOpen }
    }
    Row {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 14
        height: parent.height
        spacing: 12
        Caption {
            visible: !bar.compact
            text: bar.shell.night ? "☾   Moonrise" : "☀   Daybreak"
        }
        Rule { visible: !bar.compact }
        Caption { visible: bar.power && bar.width > 480; text: "Power  –" }
        Rectangle {
            visible: bar.power
            anchors.verticalCenter: parent.verticalCenter
            width: 20; height: 10; radius: 3
            color: "transparent"; border.color: bar.shell.ink
            Rectangle { x: 21; y: 3; width: 2; height: 4; color: bar.shell.ink }
        }
        Caption {
            text: "⚙"
            font.pixelSize: 19
            MouseArea {
                anchors.fill: parent; anchors.margins: -5
                cursorShape: Qt.PointingHandCursor
                onClicked: bar.shell.editing ? bar.shell.cancel() : bar.shell.editing = true
            }
        }
    }
}
