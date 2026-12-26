import QtQuick
import "Style.js" as Style
import "Palette.js" as Palette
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
        implicitWidth: picker.visible ? 1 : win.error ? 350 : win.editing ? editor.width : calendar.width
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
    property int page: 1
    readonly property bool modulesOpen: page === 2
    onPageChanged: scroll.contentY = 0
    function openStatus() {
        page = 3
        editing = true
    }
    function openControls() {
        page = 0
        editing = true
    }
    function pickImage() { picker.open() }
    readonly property string imageStatus: !imagePath ? "Local PNG or JPEG"
        : imageReady ? imagePath.split("/").pop()
        : photo.status === Image.Error ? "Unavailable · Daybreak" : "Loading…"
    function editModules() {
        editing = true
        page = 2
        scroll.contentY = 0
    }
    property bool pinsOpen
    property bool calendarOpen
    onCalendarOpenChanged: if (calendarOpen && editing) calendarOpen = false
    onEditingChanged: {
        if (editing) calendarOpen = false
        else { pinsOpen = false; page = 1; scroll.contentY = 0 }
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
                if (!stage.transitionsReady) Qt.callLater(() => stage.transitionsReady = true)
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
    // Give each selection its own sampler so late results cannot recolour another scene.
    Instantiator {
        id: sampler
        model: win.imageReady ? [photo.source.toString()] : []
        delegate: ColorQuantizer {
            required property string modelData
            depth: 4
            rescaleSize: 64
            source: modelData
        }
    }
    QtObject {
        id: tones
        readonly property var sample: Palette.analyse(sampler.object?.colors ?? [])
        readonly property real h: sample.hue
        readonly property real s: sample.strength
        readonly property color sky: Qt.hsla(h,.46*s,sample.dark ? .21 : .79,1)
        readonly property color ink: Qt.hsla(h,.48*s,.095,1)
        readonly property color ridge: Qt.hsla(h,.63*s,sample.dark ? .40 : .30,1)
        readonly property color mist: Qt.hsla(h,.82*s,sample.dark ? .81 : .95,1)
    }
    readonly property var scene: imageReady && automatic ? tones : night ? moon : sun
    readonly property bool dark: automatic && scene.sky.hslLightness < .5
    Theme { id: design; shell: win }
    readonly property alias theme: design
    readonly property color ink: design.text
    readonly property color glass: Qt.alpha(design.base,.97)
    readonly property color rim: design.outline
    readonly property color edge: Qt.alpha(ink,.18)
    readonly property color derived: design.primary
    readonly property string locked: draft?.palette.locks.accent ?? ""
    readonly property color accent: locked || derived
    function onColour(col) { return Palette.foreground(col) }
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
        readonly property alias desktopBar: bar
        parent: win.layered ? wallpaper.contentItem : preview.contentItem
        anchors.centerIn: parent
        width: win.layered ? parent.width : Math.min(parent.width, parent.height * 1.6)
        height: win.layered ? parent.height : width / 1.6
        // The first settings read selects the initial scene without a transition.
        property bool transitionsReady: false
        Landscape { id: sun; night: false; anchors.fill: parent }
        Landscape {
            id: moon
            night: true
            anchors.fill: parent
            opacity: win.night ? 1 : 0
            Behavior on opacity {
                enabled: stage.transitionsReady
                NumberAnimation { duration: 250 }
            }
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
            opacity: win.imageReady ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 230; easing.type: Easing.OutCubic } }
        }
        DepthClock {
            anchors.fill: parent
            // Only reveal the new digits once their matching background dominates.
            opacity: win.imageReady ? photo.opacity :
                Math.max(0, ((win.night ? moon.opacity : 1-moon.opacity) - .75)*4)
            theme: design
            options: win.draft?.style ?? ({})
            landscape: win.night ? moon : sun
            now: clock.date
            mode: win.draft?.wallpaper.depth ?? "auto"
            photo: win.imageReady
            dark: win.imageReady ? tones.sample.dark : win.night
            topInset: bar.y + bar.height
        }
        component LabelText: Text {
            color: win.ink
            font.family: Style.family
            font.pixelSize: Style.body
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        component Action: Chip { ink: win.ink; tint: win.derived }
        component Section: LabelText {
            font { pixelSize: Style.heading; weight: Font.DemiBold }
            height: 28
        }
        component Options: Flow {
            id: choices
            required property string key
            required property string label
            required property var values
            width: parent.width
            spacing: 5
            LabelText {
                text: choices.label
                width: choices.values.length > 3 || choices.width < 345 ? choices.width : 84
                height: width === choices.width ? 22 : 34
                color: design.muted
            }
            Repeater {
                model: choices.values
                Action {
                    required property string modelData
                    text: modelData[0].toUpperCase()+modelData.slice(1)
                    width: choices.values.length > 3 ? Math.max(60,(choices.width-20)/5) : implicitWidth
                    chosen: win.draft?.style[choices.key] === modelData
                    onClicked: win.change("style",choices.key,modelData)
                }
            }
        }
        component Measure: Column {
            id: measure
            required property string key
            required property string label
            property string section: "bar"
            required property int low
            required property int high
            property string unit: " px"
            width: parent.width
            Item {
                width: parent.width; height: 20
                LabelText { text: measure.label }
                LabelText {
                    anchors.right: parent.right
                    text: Math.round(slider.value) + measure.unit
                    color: win.derived; font.bold: true
                }
            }
            Slider {
                id: slider
                height: 24
                width: parent.width
                from: measure.low; to: measure.high; stepSize: 1
                value: win.draft?.[measure.section][measure.key] ?? from
                onMoved: win.change(measure.section,measure.key,Math.round(value))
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
            width: Math.min(524, stage.width-24)
            height: 276
            radius: design.corner
            color: "transparent"
            Glass { anchors.fill: parent; theme: design; dense: true; elevated: false }
            readonly property bool wide: width >= 480
            property int offset: 0
            onVisibleChanged: if (!visible) offset = 0
            readonly property date page: new Date(clock.date.getFullYear(), clock.date.getMonth()+offset, 1)
            readonly property real elapsed: (clock.date.getHours()*60+clock.date.getMinutes())/1440

            Rectangle {
                visible: calendar.wide
                x: 10; y: 10
                width: 194; height: parent.height-20; radius: 15
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.alpha(win.derived,.18) }
                    GradientStop { position: 1; color: Qt.alpha(win.derived,.035) }
                }
                LabelText {
                    x: 18; y: 20
                    text: Qt.formatDate(clock.date, "dddd").toUpperCase()
                    color: win.derived
                    font { pixelSize: 12; bold: true; letterSpacing: 1.8 }
                }
                LabelText {
                    x: 15; y: 43
                    text: Qt.formatTime(clock.date,"HH:mm")
                    font { pixelSize: 51; weight: Font.DemiBold; letterSpacing: -2 }
                }
                LabelText {
                    x: 18; y: 113
                    width: parent.width-32
                    text: Qt.formatDate(clock.date,"d MMMM yyyy")
                    font.pixelSize: 14
                }
                LabelText { x: 18; y: 195; text: "Day"; opacity: .8 }
                LabelText {
                    anchors.right: parent.right; anchors.rightMargin: 18; y: 195
                    text: Math.floor(calendar.elapsed*100) + "%"
                }
                Rectangle {
                    x: 18; y: 222; width: parent.width-36; height: 5; radius: 3
                    color: Qt.alpha(win.ink,.14)
                    Rectangle {
                        width: parent.width*calendar.elapsed; height: parent.height; radius: 3
                        color: win.accent
                    }
                }
            }
            Item {
                x: calendar.wide ? 220 : 16
                width: parent.width-x-16
                height: parent.height
                LabelText {
                    x: 5; y: 18; height: 32; width: parent.width-86
                    text: Qt.formatDate(calendar.page, "MMMM yyyy")
                    font { weight: Font.DemiBold; pixelSize: 16 }
                    TapHandler { onTapped: calendar.offset = 0 }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
                Row {
                    anchors.right: parent.right; y: 18; spacing: 6
                    Repeater {
                        model: [-1,1]
                        Action {
                            required property int modelData
                            width: 32; height: 32
                            text: modelData < 0 ? "❮" : "❯"
                            Accessible.name: modelData < 0 ? "Previous month" : "Next month"
                            onClicked: calendar.offset += modelData
                        }
                    }
                }
                DayOfWeekRow {
                    y: 60; width: parent.width; height: 22
                    delegate: LabelText {
                        required property var model
                        text: model.shortName
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 12
                        opacity: .7
                    }
                }
                MonthGrid {
                    y: 86; width: parent.width; height: 174
                    month: calendar.page.getMonth()
                    year: calendar.page.getFullYear()
                    delegate: Rectangle {
                        required property var model
                        radius: height/2
                        color: model.today ? win.accent : "transparent"
                        opacity: model.month === calendar.page.getMonth() ? 1 : .35
                        LabelText {
                            anchors.centerIn: parent
                            text: parent.model.day
                            font.bold: parent.model.today
                            color: parent.model.today ? win.onColour(win.accent) : win.ink
                        }
                    }
                }
            }
        }
        Rectangle {
            id: editor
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
            parent: win.layered ? popover.contentItem : stage
            visible: win.editing && !picker.visible && (!win.layered || !win.error)
            anchors.right: parent.right
            anchors.rightMargin: win.layered ? 0 : bar.x
            y: win.layered ? 0 : bar.y + bar.height + 10
            width: Math.min(444,bar.width)
            height: Math.min(form.implicitHeight+174,stage.height-bar.height-bar.y-18)
            radius: design.corner
            color: "transparent"
            Glass { anchors.fill: parent; theme: design; dense: true; elevated: false }
            LabelText {
                x: 20; y: 17
                text: "Control centre"
                font { pixelSize: 21; weight: Font.DemiBold }
            }
            LabelText {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 23
                text: win.dirty ? "Unsaved" : win.layered ? "Desktop" : "Preview"
                color: win.derived
            }
            Row {
                x: 20; y: 55; spacing: 6
                Repeater {
                    model: ["Controls",editor.width < 420 ? "Style" : "Appearance","Modules","Status"]
                    Action {
                        required property int index
                        required property string modelData
                        width: (editor.width-58)/4
                        text: modelData; chosen: win.page === index
                        onClicked: win.page = index
                    }
                }
            }
            Flickable {
                id: scroll
                anchors.fill: parent; anchors.margins: 16
                anchors.topMargin: 104; anchors.bottomMargin: 66
                clip: true
                ScrollBar.vertical: ScrollBar {}
                contentHeight: form.implicitHeight
                Column {
                    id: form
                    x: 4
                    spacing: 9
                    width: parent.width-8
                    ControlCentre {
                        width: parent.width
                        bar: stage.desktopBar
                        compact: stage.height < 720
                        visible: win.page === 0
                    }
                    StatusPanel { bar: stage.desktopBar; width: parent.width; visible: win.page === 3 && win.editing }
                    Modules { bar: stage.desktopBar; width: parent.width; visible: win.modulesOpen }
                    Column {
                        visible: win.page === 1
                        width: parent.width
                        spacing: 7
                        Flow {
                            width: parent.width; spacing: 6
                            Section { text: "Desktop clock"; height: 34; width: 114 }
                            Repeater {
                                model: ["auto","plain","off"]
                                Action {
                                    required property string modelData
                                    required property int index
                                    text: ["Depth","Plain","Off"][index]
                                    chosen: (win.draft?.wallpaper.depth ?? "auto") === modelData
                                    onClicked: win.change("wallpaper","depth",modelData)
                                }
                            }
                        }
                        Column {
                            width: parent.width; spacing: Style.gap
                            visible: win.draft?.wallpaper.depth !== "off"
                            Options { key: "typeface"; label: "Typeface"; values: ["serif","sans","mono"] }
                            Options { key: "weight"; label: "Weight"; values: ["regular","bold"] }
                            Measure { section: "style"; key: "size"; label: "Clock size"; low: 70; high: 120; unit: "%" }
                            Options { key: "position"; label: "Position"; values: ["auto","left","center","right","lower"] }
                            LabelText {
                                width: parent.width; wrapMode: Text.Wrap; color: design.muted
                                text: "Depth works with Auto placement on supported landscapes. Other positions use a plain clock."
                                font.pixelSize: Style.caption
                            }
                        }
                        Section { text: "Surfaces" }
                        Options { key: "material"; label: "Finish"; values: ["glass","satin","solid"] }
                        Measure { section: "style"; key: "radius"; label: "Panel and dock corners"; low: 0; high: 32 }
                        Rectangle {
                            width: parent.width; height: measures.implicitHeight+24
                            radius: 16; color: Qt.alpha(win.ink,.055)
                            Column {
                                id: measures
                                x: 16; y: 12; width: parent.width-32; spacing: 9
                                Measure { key: "height"; label: "Bar height"; low: 24; high: 64 }
                                Measure { enabled: design.material !== "solid"; opacity: enabled ? 1 : .5; key: "opacity"; label: "Glass opacity"; low: 75; high: 100; unit: "%" }
                                Measure { key: "radius"; label: "Bar corners"; low: 0; high: 32 }
                            }
                        }
                        Section { text: "Bar layout" }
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
                            Section { text: "Dock" }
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
                        Section { text: "Dock icon size" }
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
                        Row {
                            spacing: 14
                            Section { text: "Accent" }
                            Action {
                                height: 28
                                text: win.automatic ? "Automatic colours" : "Neutral colours"
                                chosen: win.automatic
                                onClicked: win.change("palette","mode",win.automatic ? "neutral" : "wallpaper")
                            }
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
                anchors.right: parent.right; anchors.rightMargin: 20; y: parent.height-48; spacing: 8
                Action { text: "Cancel"; onClicked: win.cancel() }
                Action {
                    id: apply
                    text: "Save"; width: 92; chosen: true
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
