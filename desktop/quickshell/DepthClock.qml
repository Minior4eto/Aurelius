import QtQuick
import "Style.js" as Style

// A small transparent drawing surface. The landscape itself stays cached.
Item {
    id: face
    required property var options
    required property var theme
    readonly property string family: Style.faces[options.typeface ?? "serif"]
    readonly property bool heavy: options.weight === "bold"
    readonly property real scaleFactor: (options.size ?? 100)/100
    readonly property string placement: options.position ?? "auto"
    required property var landscape
    required property date now
    required property string mode
    required property bool photo
    required property bool dark
    required property real topInset
    readonly property string time: Qt.formatTime(now,"HH:mm")
    readonly property string dateLine: Qt.formatDate(now,"dddd  ·  d MMMM").toUpperCase()
    readonly property real factor: landscape.zoom
    readonly property bool layered: mode === "auto" && placement === "auto" && !photo && width/height >= 1.34
        && width/height <= 2 && height >= 460 && landscape.skyline.length > 0
        && landscape.offsetY + (272-145*scaleFactor)*factor > topInset+10
    visible: mode !== "off" && height > topInset+180

    Canvas {
        id: digits
        visible: face.layered
        // Centre the clock in the free sky, leaving the focal disc clear.
        readonly property real focal: face.landscape.focalX
        readonly property real centre: focal > 640 ? focal*.51 : focal+(1280-focal)*.435
        readonly property real base: 310
        readonly property var path: face.landscape.skyline
        x: face.landscape.offsetX + (centre-308)*face.factor
        y: face.landscape.offsetY + (base-238)*face.factor
        width: 616*face.factor
        height: 265*face.factor
        onPathChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: face
            function onOptionsChanged() { if (digits.visible) digits.requestPaint() }
            function onNowChanged() { if (digits.visible) digits.requestPaint() }
        }
        onPaint: {
            const c = getContext("2d")
            c.reset()
            if (!visible || !path.length) return
            c.scale(face.factor,face.factor)
            c.translate(308-centre,238-base)
            for (const ridge of path) {
                c.beginPath()
                c.moveTo(0,0)
                for (const point of ridge) c.lineTo(point[0],point[1])
                c.lineTo(1280,0)
                c.closePath()
                c.clip()
            }
            c.textAlign = "center"
            c.textBaseline = "alphabetic"
            c.fillStyle = face.dark ? "white" : face.landscape.ink
            const size = Math.round(158*face.scaleFactor)
            const fontSpec = (face.heavy ? "bold " : "") + size + "px " + face.family
            c.font = fontSpec
            const widthLimit = Math.min(590,2*(Math.abs(centre-focal)-95))
            const span = Math.max(1,c.measureText(face.time).width)
            const fit = Math.min(1,widthLimit/span)
            // Keep the depth effect shallow, including on wide monospaced digits.
            let baseline = base
            for (const ridge of path) {
                for (const point of ridge) {
                    if (Math.abs(point[0]-centre) < span*fit/2)
                        baseline = Math.min(baseline,point[1]+size*fit*.12)
                }
            }
            const labelY = baseline - 142*face.scaleFactor*fit
            c.font = "bold 17px FreeSans"
            const label = face.dateLine.split("").join("\u200a")
            c.fillText(label, centre, labelY)
            c.font = fontSpec
            c.translate(centre,baseline)
            c.scale(fit,fit)
            c.fillText(face.time,0,0)
        }
    }

    Glass {
        theme: face.theme
        dense: true
        visible: !face.layered
        readonly property real margin: Math.min(face.width*.06,80)
        x: face.placement === "left" ? margin : face.placement === "right"
            ? face.width-width-margin : (face.width-width)/2
        y: face.placement === "lower" ? Math.max(face.topInset+10,face.height-height-110)
            : Math.max(face.topInset+14,face.height*.13)
        width: Math.min(face.width-2*margin,Math.max(260,face.width*.28)*face.scaleFactor)
        height: Math.min(148*face.scaleFactor,width*.40,face.height-face.topInset-114)
        Column {
            anchors.centerIn: parent
            width: parent.width-24
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 9
                text: face.dateLine
                font { family: Style.family; pixelSize: Math.min(14,face.width*.028); bold: true; letterSpacing: 1.5 }
                color: face.theme.primary
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 12
                text: face.time
                font { family: face.family; pixelSize: parent.parent.height*.60; bold: face.heavy; letterSpacing: -1 }
                color: face.theme.text
            }
        }
    }
}
