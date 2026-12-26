import QtQuick
import "Style.js" as Style
import QtQuick.Controls

Column {
    id: editor
    required property var bar
    readonly property var shell: bar.shell
    readonly property var order: bar.prefs?.order ?? []
    readonly property int divider: order.indexOf("clock")
    property int dragging: -1
    property int destination: -1
    spacing: 8

    function move(from, to) {
        if (from === to || to < 0 || to >= order.length) return
        const next = order.slice()
        next.splice(to, 0, next.splice(from,1)[0])
        shell.change("bar","order",next)
    }

    Text {
        font.family: Style.family
        width: parent.width
        text: "Drag a row above the clock for the left side or below it for the right."
        wrapMode: Text.Wrap
        color: editor.shell.ink
        font.pixelSize: Style.caption
    }
    Column {
        id: list
        width: parent.width
        spacing: 4
        Repeater {
            model: editor.order
            Item {
                id: row
                required property int index
                required property string modelData
                readonly property bool clock: modelData === "clock"
                readonly property string key: clock ? "date" : modelData
                width: list.width
                height: 48
                z: editor.dragging === index ? 1 : 0
                Rectangle {
                    anchors.fill: parent
                    radius: 11
                    color: editor.destination === row.index ? Qt.alpha(editor.shell.derived,.4) : "transparent"
                }
                Rectangle {
                    id: face
                    width: parent.width; height: parent.height; radius: 11
                    color: editor.dragging === row.index ? editor.shell.glass :
                           Qt.alpha(editor.shell.ink, row.clock ? .16 : .065)
                    border.color: row.clock ? editor.shell.derived : "transparent"
                    Text {
                        font.family: Style.family
                        x: 10; anchors.verticalCenter: parent.verticalCenter
                        text: row.clock ? "◷" : "⠿"
                        font.pixelSize: 17; color: editor.shell.derived
                    }
                    Column {
                        x: 36; anchors.verticalCenter: parent.verticalCenter
                        Text {
                            font.family: Style.family
                            text: row.clock ? "Clock" : (row.index < editor.divider ? "Left" : "Right") +
                                  "  ·  " + editor.bar.names[row.modelData]
                            font.pixelSize: Style.caption; font.bold: true; color: editor.shell.ink
                        }
                        Text {
                            font.family: Style.family
                            text: row.clock ? "Centre" : editor.bar.values[row.modelData]
                            width: 140; elide: Text.ElideRight
                            font.pixelSize: 12; color: editor.shell.ink
                        }
                    }
                    MouseArea {
                        width: parent.width-84; height: parent.height
                        enabled: !row.clock
                        preventStealing: true
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        property real origin
                        onPressed: mouse => {
                            origin = mouse.y
                            editor.dragging = row.index
                            editor.destination = row.index
                        }
                        onPositionChanged: mouse => {
                            if (!pressed) return
                            const y = mapToItem(list,mouse.x,mouse.y).y - origin
                            face.y = Math.min(list.height-row.height,Math.max(0,y))-row.y
                            editor.destination = Math.round((row.y+face.y)/(row.height+list.spacing))
                        }
                        function finish(commit) {
                            const to = editor.destination
                            face.y = 0
                            editor.dragging = editor.destination = -1
                            if (commit) editor.move(row.index,to)
                        }
                        onReleased: finish(true)
                        onCanceled: finish(false)
                    }
                    Chip {
                        anchors.right: parent.right; anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        ink: editor.shell.ink; tint: editor.shell.derived
                        chosen: editor.bar.prefs?.[row.key] === "on"
                        text: row.clock ? "Date" : chosen ? "On" : "Off"
                        onClicked: editor.shell.change("bar",row.key,chosen ? "off" : "on")
                    }
                }
            }
        }
    }
}
