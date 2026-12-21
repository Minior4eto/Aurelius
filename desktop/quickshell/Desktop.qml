import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

Scope {
    id: win
    required property bool layered
    readonly property bool visible: layered || preview.visible
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
    readonly property var command: layered ? ["aurelius-settings"] :
        [Quickshell.env("AURELIUS_PYTHON"), "-I", Quickshell.env("AURELIUS_WRITER")]

    FloatingWindow {
        id: preview
        visible: !win.layered
        title: "Aurelius · Preview"
        implicitWidth: 1280
        implicitHeight: 800
        color: "#10121b"
    }
    PanelWindow {
        id: wallpaper
        visible: win.layered && (!!win.draft || !!win.error)
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "aurelius-wallpaper"
        mask: Region {}
        color: "#10121b"
    }
    PanelWindow {
        id: strip
        visible: win.layered && !!win.draft
        anchors { top: true; left: true; right: true }
        implicitHeight: bar.height + bar.y
        exclusiveZone: implicitHeight
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "aurelius-bar"
        mask: Region { item: bar }
        color: "transparent"
    }
    PanelWindow {
        id: shelf
        visible: win.layered && !!win.draft && dock.mode !== "off"
        anchors.bottom: true
        implicitWidth: Math.max(1,dock.width)
        implicitHeight: dock.height
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "aurelius-dock"
        mask: Region { item: dock.hitArea }
        color: "transparent"
    }
    PanelWindow {
        id: popover
        visible: win.layered && (win.editing || win.calendarOpen || !!win.error)
        anchors.top: true
        anchors.right: win.editing || !!win.error
        margins.top: strip.implicitHeight + 10
        margins.right: anchors.right ? 16 : 0
        implicitWidth: picker.visible ? 1 : win.error ? 350 : win.editing ? 336 : 278
        implicitHeight: picker.visible ? 1 : Math.max(1, win.error ? notice.height : win.editing ? editor.height : calendar.height)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "aurelius-sheet"
        WlrLayershell.keyboardFocus: win.editing || win.calendarOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        color: "transparent"
    }

    property var saved: null
    property var draft: null
    property string revision
    property string error
    readonly property var actions: ["appearance","terminal","calendar","scene"]
    readonly property var names: ["Appearance","Terminal","Calendar","Switch scene"]
    property bool modulesOpen
    function editModules() {
        editing = true
        modulesOpen = true
        scroll.contentY = 0
    }
    property bool pinsOpen
    property bool calendarOpen
    onCalendarOpenChanged: if (calendarOpen && editing) calendarOpen = false
    onEditingChanged: {
        if (editing) calendarOpen = false
        else { pinsOpen = false; modulesOpen = false }
    }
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
        writer.command = win.command
            .concat(save ? ["save", revision, JSON.stringify(draft)] : ["state"])
        writer.running = true
    }
    Component.onCompleted: request(false)
    FileView {
        path: win.configHome + "/aurelius/config.json"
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
    readonly property string imagePath: draft?.wallpaper.source.startsWith("/") ? draft.wallpaper.source : ""
    readonly property bool imageReady: photo.status === Image.Ready
    readonly property bool night: draft?.wallpaper.source === "night"
    readonly property bool automatic: draft?.palette.mode !== "neutral"
    readonly property var scene: night ? moon : sun
    readonly property bool dark: automatic && scene.sky.hslLightness < .5
    readonly property color ink: dark ? "#f4fbff" : "#241c29"
    readonly property color glass: Qt.alpha(automatic
        ? Qt.tint(scene.sky, Qt.alpha(dark ? scene.ink : scene.mist,.78)) : "#edeef2",.94)
    readonly property color surface: Qt.alpha(glass, (draft?.bar.opacity ?? 94)/100)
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
    Item {
        parent: win.layered ? popover.contentItem : preview.contentItem
        Shortcut {
            sequence: "Escape"
            enabled: win.editing || win.calendarOpen
            onActivated: { if (win.editing) win.cancel(); else win.calendarOpen = false }
        }
        Shortcut { sequence: "Ctrl+K"; onActivated: win.calendarOpen = !win.calendarOpen }
        Shortcut { sequence: "Ctrl+,"; enabled: !!win.draft; onActivated: win.editing = true }
        Shortcut { sequence: "Ctrl+Return"; enabled: apply.enabled && win.editing; onActivated: apply.clicked() }
    }

    Item {
        id: stage
        parent: win.layered ? wallpaper.contentItem : preview.contentItem
        anchors.centerIn: parent
        width: win.layered ? parent.width : Math.min(parent.width, parent.height * 1.6)
        height: win.layered ? parent.height : width / 1.6
        Landscape { id: sun; night: false; anchors.fill: parent }
        Landscape {
            id: moon
            night: true
            anchors.fill: parent
            opacity: win.night ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }
        Image {
            id: photo
            anchors.fill: parent
            source: win.imagePath ? "file://" + win.imagePath.split("/").map(part => encodeURIComponent(part)).join("/") : ""
            asynchronous: true
            cache: false
            sourceSize: Qt.size(Math.ceil(width), Math.ceil(height))
            fillMode: Image.PreserveAspectCrop
            autoTransform: true
            clip: true
            visible: win.imageReady
        }
        component LabelText: Text {
            color: win.ink
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        component Action: Chip { ink: win.ink; tint: win.derived }
        component Measure: Column {
            id: measure
            required property string key
            required property string label
            required property int low
            required property int high
            property string unit: " px"
            width: parent.width
            LabelText { text: measure.label + "    " + Math.round(slider.value) + measure.unit }
            Slider {
                id: slider
                height: 24
                width: parent.width
                from: measure.low; to: measure.high; stepSize: 1
                value: win.draft?.bar[measure.key] ?? from
                onMoved: win.change("bar",measure.key,Math.round(value))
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
        }
        Bar {
            id: bar
            parent: win.layered ? strip.contentItem : stage
            shell: win
            now: clock.date
        }
        Dock {
            id: dock
            parent: win.layered ? shelf.contentItem : stage
            shell: win
            now: clock.date
        }
        Rectangle {
            id: calendar
            parent: win.layered ? popover.contentItem : stage
            visible: win.calendarOpen && !win.error
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.layered ? 0 : bar.y + bar.height + 10
            width: 278; height: 264; radius: 20
            color: win.glass; border.color: win.edge
            LabelText {
                x: 22; y: 16
                text: Qt.formatDate(clock.date, "MMMM yyyy")
                font { bold: true; pixelSize: 18 }
            }
            DayOfWeekRow {
                id: weekdays
                x: 14; y: 50; width: 250; height: 24
                delegate: LabelText { required property var model; text: model.shortName; horizontalAlignment: Text.AlignHCenter }
            }
            MonthGrid {
                x: 14; y: 80; width: 250; height: 165
                month: clock.date.getMonth()
                year: clock.date.getFullYear()
                delegate: Rectangle {
                    required property var model
                    radius: 8
                    color: model.today ? win.accent : "transparent"
                    opacity: model.month === clock.date.getMonth() ? 1 : .4
                    LabelText {
                        anchors.centerIn: parent
                        text: parent.model.day
                        color: parent.model.today ? win.onColour(win.accent) : win.ink
                    }
                }
            }
        }
        Rectangle {
            id: editor
            parent: win.layered ? popover.contentItem : stage
            visible: win.editing && !picker.visible && (!win.layered || !win.error)
            anchors.right: parent.right
            anchors.rightMargin: win.layered ? 0 : bar.x
            y: win.layered ? 0 : bar.y + bar.height + 10
            width: Math.min(336,bar.width)
            height: Math.min(form.implicitHeight+92,stage.height-bar.height-bar.y-18)
            radius: 22
            color: win.glass
            border.color: win.edge
            Flickable {
                id: scroll
                anchors.fill: parent; anchors.margins: 16
                anchors.bottomMargin: 70
                clip: true
                ScrollBar.vertical: ScrollBar {}
                contentHeight: form.implicitHeight
                Column {
                    id: form
                    x: 4
                    spacing: 9
                    width: parent.width-8
                    Row {
                        spacing: 8
                        Action { text: "Appearance"; chosen: !win.modulesOpen; onClicked: win.modulesOpen = false }
                        Action { text: "Modules"; chosen: win.modulesOpen; onClicked: win.editModules() }
                    }
                    LabelText { text: win.dirty ? "Preview   ·   Saved height " + win.saved.bar.height + " px" : win.layered ? "Saved   ·   Desktop" : "Saved   ·   Local preview" }
                    Modules { bar: bar; width: parent.width; visible: win.modulesOpen }
                    Column {
                        visible: !win.modulesOpen
                        width: parent.width
                        spacing: 9
                        Row {
                            spacing: 6
                            Action { text: "Daybreak"; chosen: !win.night && !win.imagePath; onClicked: win.change("wallpaper","source","dawn") }
                            Action { text: "Moonrise"; chosen: win.night; onClicked: win.change("wallpaper","source","night") }
                        }
                        FileDialog {
                            id: picker
                            title: "Choose a local wallpaper"
                            nameFilters: ["Images (*.jpg *.jpeg *.png *.JPG *.JPEG *.PNG)"]
                            onAccepted: {
                                const url = selectedFile.toString()
                                if (url.startsWith("file:///"))
                                    win.change("wallpaper", "source", decodeURIComponent(url.slice(7)))
                            }
                        }
                        Row {
                            spacing: 6
                            width: parent.width
                            Action {
                                id: browse
                                text: "Choose image…"
                                chosen: win.imageReady
                                onClicked: picker.open()
                            }
                            LabelText {
                                width: parent.width - browse.width - parent.spacing
                                height: browse.height
                                text: !win.imagePath ? "Local PNG or JPEG"
                                    : win.imageReady ? win.imagePath.split("/").pop()
                                    : photo.status === Image.Error ? "Unavailable · Daybreak" : "Loading…"
                            }
                        }
                        Measure { key: "height"; label: "Bar height"; low: 24; high: 64 }
                        Measure { key: "opacity"; label: "Glass opacity"; low: 75; high: 100; unit: "%" }
                        Measure { key: "radius"; label: "Bar corners"; low: 0; high: 32 }
                        LabelText { text: "Bar layout" }
                        Flow {
                            width: parent.width; spacing: 5
                            Repeater {
                                model: ["floating","full","islands","split","minimal"]
                                Action {
                                    required property string modelData
                                    text: modelData[0].toUpperCase()+modelData.slice(1)
                                    chosen: bar.layout === modelData
                                    onClicked: win.change("bar","layout",modelData)
                                }
                            }
                        }
                        Row {
                            spacing: 14
                            LabelText { height: 28; text: "Dock" }
                            Action {
                                height: 28
                                text: win.pinsOpen ? "Done arranging" : "Arrange pins"
                                onClicked: win.pinsOpen = !win.pinsOpen
                            }
                        }
                        Column {
                            visible: win.pinsOpen
                            spacing: 4
                            Repeater {
                                model: {
                                    const pins = win.draft?.dock.pins ?? []
                                    return pins.concat(win.actions.filter(key => !pins.includes(key)))
                                }
                                Row {
                                    id: pin
                                    required property int index
                                    required property string modelData
                                    readonly property var pins: win.draft?.dock.pins ?? []
                                    readonly property bool pinned: index < pins.length
                                    function move(offset) {
                                        const next = pins.slice()
                                        next.splice(index,1)
                                        next.splice(index+offset,0,modelData)
                                        win.change("dock","pins",next)
                                    }
                                    spacing: 4
                                    LabelText { width: 110; height: 32; text: win.names[win.actions.indexOf(pin.modelData)] }
                                    Action {
                                        text: pin.pinned ? "Unpin" : "Pin"
                                        enabled: !pin.pinned || pin.pins.length > 1
                                        opacity: enabled ? 1 : .4
                                        onClicked: win.change("dock","pins",pin.pinned ?
                                            pin.pins.filter(key => key !== pin.modelData) : pin.pins.concat(pin.modelData))
                                    }
                                    Action {
                                        width: 40; text: "↑"
                                        visible: pin.pinned
                                        enabled: pin.index > 0
                                        opacity: enabled ? 1 : .4
                                        onClicked: pin.move(-1)
                                    }
                                    Action {
                                        width: 40; text: "↓"
                                        visible: pin.pinned
                                        enabled: pin.index < pin.pins.length-1
                                        opacity: enabled ? 1 : .4
                                        onClicked: pin.move(1)
                                    }
                                }
                            }
                        }
                        Flow {
                            width: parent.width; spacing: 4
                            Repeater {
                                model: ["intelligent","always","auto","off"]
                                Action {
                                    required property string modelData
                                    required property int index
                                    text: ["Smart","Always","Auto","Off"][index]
                                    chosen: win.draft?.dock.visibility === modelData
                                    onClicked: win.change("dock","visibility",modelData)
                                }
                            }
                        }
                        LabelText { text: "Dock icon size" }
                        Row {
                            spacing: 6
                            Repeater {

                                model: ["small","medium","large"]
                                Action {
                                    required property string modelData
                                    text: modelData[0].toUpperCase()+modelData.slice(1)
                                    chosen: win.draft?.dock.size === modelData
                                    onClicked: win.change("dock","size",modelData)
                                }
                            }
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
                    }
                }
            }
            Rectangle {
                x: 20; y: parent.height-60
                width: parent.width-40; height: 1; color: win.edge
            }
            Row {
                x: 20; y: parent.height-50; spacing: 8
                Action { text: "Cancel"; onClicked: win.cancel() }
                Action {
                    id: apply
                    text: "Save"; chosen: true
                    enabled: !writer.running && !win.error && (!win.imagePath || win.imageReady
                        || win.imagePath === win.saved?.wallpaper.source)
                    opacity: enabled ? 1 : .5
                    onClicked: win.request(true)
                }
            }
        }
        Rectangle {
            id: notice
            parent: win.layered ? popover.contentItem : stage
            visible: !!win.error
            x: win.layered ? 0 : 12
            y: win.layered ? 0 : bar.y + bar.height + 12
            TapHandler { enabled: !!win.saved; onTapped: win.cancel() }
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
