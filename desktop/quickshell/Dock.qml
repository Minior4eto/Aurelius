import QtQuick
import "Style.js" as Style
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
    width: icons.width + 44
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
    Glass {
        theme: dock.shell.theme
        width: parent.width-16; x: 8; height: dock.extent+22
        y: dock.revealed ? 8 : dock.height
        opacity: dock.revealed ? 1 : 0
        Behavior on y { Motion { duration: Style.glide } }
        Behavior on opacity { NumberAnimation { duration: Style.quick } }
        Row {
            id: icons
            anchors.centerIn: parent
            spacing: Style.gap+4
            Repeater {
                model: dock.shell.draft?.dock.pins ?? []
                Rectangle {
                    id: icon
                    required property int index
                    readonly property int action: dock.shell.actions.indexOf(modelData)
                    required property string modelData
                    width: dock.extent; height: width; radius: Math.min(dock.shell.theme.corner*.6,width*.36)
                    readonly property var theme: dock.shell.theme
                    color: [dock.shell.accent,theme.text,theme.contrast,theme.secondary][action]
                    border.color: Qt.alpha("white",.35)
                    scale: pointer.pressed ? .95 : pointer.containsMouse ? 1.09 : 1
                    transform: Translate {
                        y: pointer.containsMouse ? -4 : 0
                        Behavior on y { Motion { duration: Style.glide } }
                    }
                    Behavior on scale { Motion {} }
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 1
                        radius: Math.max(0,icon.radius-1)
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.alpha("white",.20*icon.theme.shine) }
                            GradientStop { position: 1; color: Qt.alpha("black",.09*icon.theme.shine) }
                        }
                    }
                    Symbol {
                        anchors.centerIn: parent
                        color: dock.shell.onColour(icon.color)
                        extent: Math.round(icon.width*(icon.action === 2 ? .77 : .58))
                        glyph: ["mark","terminal","calendar",dock.shell.night ? "sun" : "moon"][icon.action]
                    }
                    Text {
                        visible: icon.action === 2
                        anchors.centerIn: parent; anchors.verticalCenterOffset: icon.width*.115
                        color: dock.shell.onColour(icon.color)
                        font { family: Style.family; bold: true; pixelSize: Math.round(icon.width*.27) }
                        text: Qt.formatDate(dock.now,"dd")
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
