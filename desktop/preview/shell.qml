import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

FloatingWindow {
    id: win
    title: "Aurelius · Preview"
    implicitWidth: 1280
    implicitHeight: 800
    color: "#10121b"

    property var saved: null
    property var draft: null
    property string revision
    property string error
    property bool editing
    property bool dirty: JSON.stringify(saved) !== JSON.stringify(draft)
    property bool saving
    property bool pending

    function reset() {
        draft = JSON.parse(JSON.stringify(saved))
    }
    function change(section, key, value) {
        const next = JSON.parse(JSON.stringify(draft))
        next[section][key] = value
        draft = next
    }
    function request(save) {
        if (writer.running) { if (!save) pending = true; return }
        saving = save
        writer.command = [Quickshell.env("AURELIUS_PYTHON"), "-I", Quickshell.env("AURELIUS_WRITER")]
            .concat(save ? ["save", revision, JSON.stringify(draft)] : ["state"])
        writer.running = true
    }
    Component.onCompleted: request(false)
    FileView {
        path: Quickshell.env("XDG_CONFIG_HOME") + "/aurelius/config.json"
        watchChanges: true
        onFileChanged: debounce.restart()
    }
    Timer { id: debounce; interval: 180; onTriggered: win.request(false) }
    Process {
        id: writer
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim()) return
                const state = JSON.parse(text)
                const keepDraft = win.dirty && !win.saving
                const conflict = keepDraft && state.revision !== win.revision
                win.saved = state.config
                if (!keepDraft) win.revision = state.revision
                win.error = conflict ? "Changed elsewhere. Cancel to see the saved version." : ""
                if (!keepDraft) win.reset()
                if (win.saving) win.editing = false
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim()) win.error = text.trim()
        }
        onExited: if (win.pending) { win.pending = false; debounce.restart() }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property int workspace: Hyprland.focusedWorkspace?.id ?? 0
    readonly property bool night: draft?.wallpaper.source === "night"
    readonly property bool automatic: draft?.palette.mode !== "neutral"
    readonly property var scene: night ? moon : sun
    readonly property bool dark: automatic && scene.sky.hslLightness < .5
    readonly property color ink: dark ? "#f4fbff" : "#241c29"
    readonly property color glass: Qt.alpha(automatic
        ? Qt.tint(scene.sky, Qt.alpha(dark ? scene.ink : scene.mist,.78)) : "#edeef2",.94)
    readonly property color edge: Qt.alpha(automatic ? scene.ridge : ink,.42)
    readonly property color derived: automatic ? (dark ? scene.mist : Qt.darker(scene.ridge,1.35)) : "#505674"
    readonly property string locked: draft?.palette.locks.accent ?? ""
    readonly property color accent: locked || derived
    function onColour(col) {
        function linear(x) { return x < .04045 ? x/12.92 : Math.pow((x+.055)/1.055,2.4) }
        return .2126*linear(col.r)+.7152*linear(col.g)+.0722*linear(col.b) > .179 ? "black" : "white"
    }
    function cancel() {
        reset()
        editing = false
        request(false)
    }
    Shortcut { sequence: "Escape"; enabled: win.editing; onActivated: win.cancel() }
    Shortcut { sequence: "Ctrl+,"; enabled: !!win.draft; onActivated: win.editing = true }
    Shortcut { sequence: "Ctrl+Return"; enabled: apply.enabled && win.editing; onActivated: apply.clicked() }

    Item {
        id: stage
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height * 1.6)
        height: width / 1.6
        Landscape { id: sun; night: false; anchors.fill: parent }
        Landscape {
            id: moon
            night: true
            anchors.fill: parent
            opacity: win.night ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }
        component LabelText: Text {
            color: win.ink
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        component Action: Chip { ink: win.ink; tint: win.derived }
        component Divider: Rectangle { width: 1; height: 15; color: win.edge; anchors.verticalCenter: parent.verticalCenter }

        Rectangle {
            id: bar
            visible: !!win.draft
            readonly property bool floating: win.draft?.bar.layout !== "full"
            readonly property bool compact: width < 850
            x: floating ? 16 : 0
            y: floating ? 9 : 0
            width: parent.width - 2*x
            height: win.draft?.bar.height ?? 34
            radius: floating ? height/2 : 0
            color: win.glass
            border.color: win.edge
            Row {
                x: 14
                height: parent.height
                spacing: bar.compact ? 5 : 10
                LabelText {
                    text: "Λ"
                    font { pixelSize: 20; bold: true }
                    height: parent.height
                    color: win.derived
                    MouseArea { anchors.fill: parent; onClicked: win.editing = true }
                }
                Divider {}
                Repeater {
                    model: bar.compact ? [win.workspace] : [1,2,3,4,5].concat(win.workspace > 5 ? [win.workspace] : [])
                    Rectangle {
                        required property int modelData
                        readonly property bool active: modelData === win.workspace && modelData > 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: Math.min(24,bar.height-4)
                        radius: 6
                        color: active ? win.accent : "transparent"
                        LabelText {
                            anchors.centerIn: parent
                            text: parent.modelData || "–"
                            color: parent.active ? win.onColour(win.accent) : win.ink
                            font.bold: parent.active
                        }
                    }
                }
                Divider { visible: !bar.compact }
                LabelText {
                    height: parent.height
                    visible: !bar.compact
                    width: Math.max(0, bar.width/2 - x - 115)
                    text: bar.width > 1050 ? "✳  Claude  –     ›_  Codex  –" : "✳  –    ›_  –"
                }
            }
            LabelText {
                anchors.centerIn: parent
                text: Qt.formatDateTime(clock.date, bar.width < 590 ? "HH:mm" : "HH:mm    ddd  d MMM")
                font { bold: true; pixelSize: 14 }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 13
                height: parent.height
                spacing: 12
                LabelText {
                    visible: bar.width > 740
                    width: Math.max(0, Math.min(implicitWidth, bar.width/2 - 260))
                    height: parent.height
                    text: (win.night ? "Moonrise" : "Daybreak") + "   /   Gradient fixture"
                }
                Divider { visible: bar.width > 740 }
                LabelText { visible: bar.width > 415; height: parent.height; text: "Power  –" }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20; height: 10; radius: 3
                    color: "transparent"; border.color: win.ink
                    Rectangle { x: 21; y: 3; width: 2; height: 4; color: win.ink }
                }
                LabelText {
                    height: parent.height
                    text: "⚙"
                    font.pixelSize: 19
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -5
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.editing ? win.cancel() : win.editing = true
                    }
                }
            }
        }
        Rectangle {
            visible: win.editing
            anchors.right: bar.right
            anchors.top: bar.bottom
            anchors.topMargin: 10
            width: Math.min(336,bar.width)
            height: Math.min(form.implicitHeight+40,stage.height-y-8)
            radius: 22
            color: win.glass
            border.color: win.edge
            Flickable {
                anchors.fill: parent; anchors.margins: 16
                clip: true
                contentHeight: form.implicitHeight
                Column {
                    id: form
                    x: 4
                    spacing: 13
                    width: parent.width-8
                    LabelText { text: "Appearance"; font { pixelSize: 23; bold: true } }
                    LabelText { text: win.dirty ? "Preview   ·   Saved height " + win.saved.bar.height + " px" : "Saved   ·   Local preview" }
                    Row {
                        spacing: 6
                        Action { text: "Daybreak"; chosen: !win.night; onClicked: win.change("wallpaper","source","dawn") }
                        Action { text: "Moonrise"; chosen: win.night; onClicked: win.change("wallpaper","source","night") }
                    }
                    LabelText { text: "Bar height    " + bar.height + " px" }
                    Slider {
                        height: 24
                        width: parent.width
                        from: 24; to: 64; stepSize: 1; value: bar.height
                        onMoved: win.change("bar","height",Math.round(value))
                        background: Rectangle {
                            x: parent.leftPadding; y: parent.height/2-2
                            height: 4; width: parent.availableWidth
                            color: win.edge; radius: 2
                            Rectangle { width: parent.width*parent.parent.position; height: 4; color: win.derived }
                        }
                        handle: Rectangle {
                            x: parent.leftPadding + parent.visualPosition*(parent.availableWidth-width)
                            y: parent.height/2-8; width: 16; height: 16; radius: 8
                            color: win.accent; border.color: win.ink
                        }
                    }
                    Row {
                        spacing: 6
                        Action { text: "Floating"; chosen: bar.floating; onClicked: win.change("bar","layout","floating") }
                        Action { text: "Full width"; chosen: !bar.floating; onClicked: win.change("bar","layout","full") }
                    }
                    Action {
                        text: "Automatic colours    " + (win.automatic ? "On" : "Off")
                        chosen: win.automatic
                        onClicked: win.change("palette","mode",win.automatic ? "neutral" : "wallpaper")
                    }
                    LabelText { text: win.locked ? "Accent locked    " + win.locked : "Pick a colour to lock the accent" }
                    Row {
                        spacing: 9
                        Repeater {
                            model: ["#FF4545","#ffa632","#90f2c0","#538cff","#c998ff"]
                            Action {
                                required property string modelData
                                width: 31; height: 31
                                background: Rectangle {
                                    radius: 16; color: parent.modelData
                                    border.width: win.locked === parent.modelData || parent.visualFocus ? 3 : 0
                                    border.color: win.ink
                                }
                                onClicked: win.change("palette","locks",{accent:modelData})
                            }
                        }
                        Action { text: "Unlock"; onClicked: win.change("palette","locks",{}) }
                    }
                    Rectangle { width: parent.width; height: 1; color: win.edge }
                    Row {
                        spacing: 8
                        Action { text: "Cancel"; onClicked: win.cancel() }
                        Action {
                            id: apply
                            text: "Save"; chosen: true
                            enabled: !writer.running && !win.error
                            opacity: enabled ? 1 : .5
                            onClicked: win.request(true)
                        }
                    }
                }
            }
        }
        Rectangle {
            visible: !!win.error
            x: 12; y: bar.y + bar.height + 12
            width: Math.min(350,stage.width-24); height: warning.implicitHeight+24
            color: win.glass; radius: 12
            LabelText {
                id: warning
                x: 12; y: 12; width: parent.width-24
                wrapMode: Text.Wrap
                text: win.error + "\nRepair config.json or cancel unsaved edits."
            }
        }
    }
}
