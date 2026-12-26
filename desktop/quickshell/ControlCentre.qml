import QtQuick
import "Style.js" as Style
import QtQuick.Controls

Column {
    id: centre
    required property var bar
    readonly property var shell: bar.shell
    readonly property var audio: shell.layered ? bar.audio : null
    required property bool compact
    spacing: compact ? 8 : 12

    component Heading: Text {
        font.family: Style.family
        color: centre.shell.ink
        font { pixelSize: Style.body; weight: Font.DemiBold }
    }
    component Tile: Button {
        id: tile
        required property string detail
        required property bool active
        required property string glyph
        width: (centre.width-10)/2
        height: centre.compact ? 60 : 74
        hoverEnabled: true
        background: Rectangle {
            radius: 16
            color: tile.active ? Qt.alpha(centre.shell.derived, tile.hovered ? .26 : .16)
                               : Qt.alpha(centre.shell.ink, tile.hovered ? .12 : .055)
            border.color: tile.visualFocus ? centre.shell.ink : tile.active ? centre.shell.rim : "transparent"
            Behavior on color { ColorAnimation { duration: 140 } }
        }
        contentItem: Item {
            Rectangle {
                x: 5; anchors.verticalCenter: parent.verticalCenter
                width: 34; height: 34; radius: 17
                color: tile.active ? centre.shell.accent : Qt.alpha(centre.shell.ink,.09)
                Symbol {
                    anchors.centerIn: parent
                    glyph: tile.glyph
                    extent: 19
                    color: tile.active ? centre.shell.onColour(centre.shell.accent) : centre.shell.ink
                }
            }
            Column {
                x: 49; width: parent.width-51
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Heading { width: parent.width; text: tile.text; elide: Text.ElideRight }
                Heading {
                    width: parent.width; text: tile.detail; opacity: .78
                    font { pixelSize: 12; weight: Font.Normal }
                    elide: Text.ElideRight
                }
            }
        }
    }

    Row {
        width: parent.width
        Heading { width: parent.width-local.width; height: 32; verticalAlignment: Text.AlignVCenter; text: "Wallpaper" }
        Chip {
            id: local
            height: 32
            ink: centre.shell.ink; tint: centre.shell.derived
            text: "Choose image…"
            chosen: !!centre.shell.imagePath
            onClicked: centre.shell.pickImage()
        }
    }
    Row {
        spacing: 10
        Repeater {
            model: ["dawn","night"]
            Button {
                id: sceneButton
                required property string modelData
                readonly property bool selected: centre.shell.draft?.wallpaper.source === modelData
                width: (centre.width-10)/2; height: centre.compact ? 92 : 124
                padding: 5
                text: modelData === "night" ? "Moonrise" : "Daybreak"
                hoverEnabled: true
                background: Rectangle {
                    radius: 13
                    color: Qt.alpha(centre.shell.ink,sceneButton.hovered ? .14 : .06)
                    border.width: 2
                    border.color: sceneButton.visualFocus ? centre.shell.ink :
                                  sceneButton.selected ? centre.shell.derived : "transparent"
                }
                contentItem: Item {
                    Landscape {
                        width: parent.width; height: parent.height-30
                        night: sceneButton.modelData === "night"
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                    }
                    Heading {
                        x: 8; anchors.bottom: parent.bottom; anchors.bottomMargin: 5
                        text: sceneButton.text
                        font.pixelSize: Style.caption
                    }
                    Heading {
                        visible: sceneButton.selected
                        anchors.right: parent.right; anchors.rightMargin: 8
                        anchors.bottom: parent.bottom; anchors.bottomMargin: 5
                        text: "✓"; color: centre.shell.derived
                    }
                }
                onClicked: centre.shell.change("wallpaper","source",modelData)
            }
        }
    }
    Row {
        visible: !!centre.shell.imagePath
        width: parent.width; spacing: 6
        Heading {
            width: parent.width-104; height: 20; elide: Text.ElideMiddle
            verticalAlignment: Text.AlignVCenter
            text: centre.shell.imageStatus
            font.pixelSize: 12
        }
        Repeater {
            model: centre.shell.imageReady ? [centre.shell.glass, centre.shell.ink,
                centre.shell.derived, centre.shell.accent] : []
            Rectangle {
                required property color modelData
                width: 20; height: 20; radius: 10
                color: modelData; border.color: centre.shell.rim
            }
        }
    }
    Grid {
        columns: 2; spacing: 10
        Tile {
            text: "Colours"; glyph: "colours"
            active: centre.shell.automatic
            detail: active ? "Automatic" : "Neutral"
            onClicked: centre.shell.change("palette","mode",active ? "neutral" : "wallpaper")
        }
        Tile {
            text: "Dock"; glyph: "dock"
            readonly property string mode: centre.shell.draft?.dock.visibility ?? "off"
            active: mode !== "off"
            detail: ({intelligent:"Smart",always:"Always",auto:"Auto",off:"Off"})[mode]
            onClicked: {
                const modes = ["intelligent","always","auto","off"]
                centre.shell.change("dock","visibility",modes[(modes.indexOf(mode)+1)%4])
            }
        }
        Tile {
            text: "Date"; glyph: "clock"
            active: centre.bar.prefs?.date === "on"
            detail: active ? "With clock" : "Hidden"
            onClicked: centre.shell.change("bar","date",active ? "off" : "on")
        }
        Tile {
            text: "Agents"; glyph: "terminal"
            active: centre.bar.prefs?.agents === "on"
            detail: active ? "On" : "Off"
            onClicked: centre.shell.change("bar","agents",active ? "off" : "on")
        }
    }
    Rectangle {
        width: parent.width; height: 86; radius: 16
        color: Qt.alpha(centre.shell.ink,.055)
        visible: centre.shell.layered
        enabled: !!centre.audio
        Heading {
            x: 16; y: 13
            text: !centre.audio ? "Audio unavailable" : "Volume   ·   " + Math.round(centre.audio.volume*100) + "%"
        }
        Heading {
            x: 16; y: 36; font { pixelSize: 12; weight: Font.Normal }
            opacity: .76; text: "Changes immediately"
            visible: !!centre.audio
        }
        Chip {
            anchors.right: parent.right; anchors.rightMargin: 12; y: 11
            ink: centre.shell.ink; tint: centre.shell.derived
            chosen: centre.audio?.muted ?? false
            text: chosen ? "Unmute" : "Mute"
            onClicked: centre.audio.muted = !centre.audio.muted
        }
        Slider {
            id: volume
            x: 12; y: 51; width: parent.width-24; height: 28
            from: 0; to: 1; stepSize: .01
            value: centre.audio?.volume ?? 0
            Accessible.name: "Output volume"
            onMoved: if (centre.audio) centre.audio.volume = value
            background: Rectangle {
                x: volume.leftPadding; y: 11; width: volume.availableWidth; height: 6; radius: 3
                color: Qt.alpha(centre.shell.ink,.15)
                Rectangle { width: parent.width*volume.position; height: 6; radius: 3; color: centre.shell.derived }
            }
            handle: Rectangle {
                x: volume.leftPadding+volume.visualPosition*(volume.availableWidth-width)
                y: 6; width: 16; height: 16; radius: 8
                color: centre.shell.derived; border.color: centre.shell.ink
            }
        }
    }
}
