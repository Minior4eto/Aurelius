import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

Item {
    id: dock
    required property var shell
    required property date now
    readonly property string mode: shell.draft?.dock.visibility ?? "off"
    readonly property var windows: Hyprland.focusedWorkspace?.toplevels.values ?? []
    readonly property int terminals: windows.filter(w => w.wayland?.appId === "foot" || w.lastIpcObject?.class === "foot").length
    readonly property bool revealed: mode === "always" || (mode === "intelligent" && windows.length <= 1)
                                     || proximity.hovered || showTimer.running
    visible: mode !== "off" && (!shell.editing || parent.width >= 1000)
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: icons.width + 26
    height: revealed ? 84 : 18
    HoverHandler { id: proximity }
    Timer { id: showTimer; interval: 3000 }
    Shortcut { sequence: "Ctrl+D"; enabled: dock.visible; onActivated: showTimer.restart() }
    Rectangle {
        anchors.centerIn: parent
        width: 68; height: 5; radius: 3
        color: dock.shell.ink
        visible: !dock.revealed
    }
    Rectangle {
        width: parent.width; height: 62; radius: 22
        y: dock.revealed ? 8 : 90
        opacity: dock.revealed ? 1 : 0
        Behavior on y { NumberAnimation { duration: 165; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 140 } }
        color: dock.shell.glass
        border.color: dock.shell.edge
        Row {
            id: icons
            anchors.centerIn: parent
            spacing: 10
            Repeater {
                model: dock.shell.draft?.dock.pins ?? []
                Rectangle {
                    id: icon
                    required property int index
                    readonly property int action: dock.shell.actions.indexOf(modelData)
                    required property string modelData
                    width: 42; height: 42; radius: 13
                    color: [dock.shell.accent, dock.shell.scene.ink, dock.shell.scene.mist, dock.shell.scene.ridge][action]
                    scale: pointer.hovered ? 1.12 : 1
                    Behavior on scale { NumberAnimation { duration: 120 } }
                    Text {
                        anchors.centerIn: parent
                        color: dock.shell.onColour(icon.color)
                        font.pixelSize: icon.action === 1 ? 17 : 22
                        font.bold: true
                        text: ["Λ","›_",Qt.formatDate(dock.now,"dd"),dock.shell.night ? "☀" : "☾"][icon.action]
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 45; spacing: 2
                        Repeater {
                            model: icon.action === 1 ? Math.min(4,dock.terminals) : 0
                            Rectangle { width: 3; height: 3; radius: 2; color: dock.shell.ink }
                        }
                    }
                    HoverHandler { id: pointer; cursorShape: Qt.PointingHandCursor }
                    ToolTip.visible: pointer.hovered
                    ToolTip.text: dock.shell.names[action]
                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: dock.shell.editing = true
                    }
                    TapHandler {
                        enabled: !dock.shell.editing
                        onTapped: {
                            if (icon.action === 0) dock.shell.editing = true
                            if (icon.action === 1) Quickshell.execDetached(["foot"])
                            if (icon.action === 2) dock.shell.calendarOpen = !dock.shell.calendarOpen
                            if (icon.action === 3) {
                                dock.shell.change("wallpaper","source",dock.shell.night ? "dawn" : "night")
                                dock.shell.editing = true
                            }
                        }
                    }
                }
            }
        }
    }
}
