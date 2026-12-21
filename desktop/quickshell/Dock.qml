import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

MouseArea {
    id: dock
    hoverEnabled: true
    acceptedButtons: Qt.NoButton
    required property var shell
    required property date now
    readonly property int extent: ({small:34, medium:42, large:52})[shell.draft?.dock.size] ?? 42
    readonly property string mode: shell.draft?.dock.visibility ?? "off"
    readonly property var windows: Hyprland.focusedWorkspace?.toplevels.values ?? []
    readonly property int terminals: windows.filter(w => w.wayland?.appId === "foot" || w.lastIpcObject?.class === "foot").length
    readonly property bool revealed: mode === "always" || (mode === "intelligent" && windows.length <= (shell.layered ? 0 : 1))
                                     || containsMouse || showTimer.running
    readonly property Item hitArea: revealed ? dock : handle
    visible: mode !== "off" && (shell.layered || !shell.editing || parent.width >= 1000)
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: icons.width + 26
    height: extent + 42
    MouseArea {
        id: handle
        anchors.bottom: parent.bottom
        width: parent.width; height: 18
        onEntered: showTimer.restart()
        hoverEnabled: true
        onClicked: showTimer.restart()
    }
    Timer { id: showTimer; interval: 3000 }
    Shortcut { sequence: "Ctrl+D"; enabled: dock.visible; onActivated: showTimer.restart() }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 7
        width: 68; height: 5; radius: 3
        color: dock.shell.ink
        visible: !dock.revealed
    }
    Rectangle {
        width: parent.width; height: dock.extent+20; radius: height*.35
        y: dock.revealed ? 8 : 90
        opacity: dock.revealed ? 1 : 0
        Behavior on y { NumberAnimation { duration: 165; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 140 } }
        color: dock.shell.surface
        border.color: dock.shell.rim
        Rectangle {
            anchors.fill: parent; anchors.margins: 1
            radius: Math.max(0,parent.radius-1)
            gradient: Gradient {
                GradientStop { position: 0; color: dock.shell.sheen }
                GradientStop { position: 1; color: "transparent" }
            }
        }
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
                    width: dock.extent; height: width; radius: width*.31
                    color: [dock.shell.accent, dock.shell.scene.ink, dock.shell.scene.mist, dock.shell.scene.ridge][action]
                    border.color: Qt.alpha("white",.24)
                    scale: pointer.containsMouse ? 1.09 : 1
                    transform: Translate {
                        y: pointer.containsMouse ? -4 : 0
                        Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    }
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
                        y: icon.height+3; spacing: 2
                        Repeater {
                            model: icon.action === 1 ? Math.min(4,dock.terminals) : 0
                            Rectangle { width: 3; height: 3; radius: 2; color: dock.shell.ink }
                        }
                    }
                    ToolTip.visible: pointer.containsMouse
                    ToolTip.text: dock.shell.names[action]
                    MouseArea {
                        id: pointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                dock.shell.editing = true
                                return
                            }
                            if (dock.shell.editing) return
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
