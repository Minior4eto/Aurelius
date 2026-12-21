import QtQuick

// A small transparent drawing surface. The landscape itself stays cached.
Item {
    id: face
    required property var landscape
    required property date now
    required property string mode
    required property bool photo
    required property bool dark
    required property real topInset
    readonly property string time: Qt.formatTime(now,"HH:mm")
    readonly property string dateLine: Qt.formatDate(now,"dddd  ·  d MMMM").toUpperCase()
    readonly property real factor: landscape.zoom
    readonly property bool layered: mode === "auto" && !photo && width/height >= 1.34
        && width/height <= 2 && height >= 460 && landscape.skyline.length > 0
        && landscape.offsetY + 135*factor > topInset+10
    visible: mode !== "off" && height > topInset+180

    Canvas {
        id: digits
        visible: face.layered
        readonly property real centre: face.landscape.night ? 798 : 404
        readonly property real base: face.landscape.night ? 295 : 296
        readonly property var path: face.landscape.skyline
        x: face.landscape.offsetX + (centre-253)*face.factor
        y: face.landscape.offsetY + (base-196)*face.factor
        width: 506*face.factor
        height: 210*face.factor
        onPathChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: face
            function onNowChanged() { if (digits.visible) digits.requestPaint() }
        }
        onPaint: {
            const c = getContext("2d")
            c.reset()
            if (!visible || !path.length) return
            c.scale(face.factor,face.factor)
            c.translate(253-centre,196-base)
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
            c.fillStyle = face.landscape.night ? "#effbff" : face.landscape.ink
            c.font = "bold 18px DejaVu Sans"
            const label = face.dateLine.split("").join("\u200a")
            c.fillText(label, centre, base-137)
            c.font = "bold 142px DejaVu Sans"
            c.fillText(face.time, centre, base)
        }
    }

    Rectangle {
        visible: !face.layered
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(face.topInset+14, face.height*.13)
        width: Math.min(face.width-32,Math.max(260,face.width*.28))
        height: Math.min(140,width*.38)
        radius: 24
        color: face.dark ? "#cc101724" : "#dcfffaf3"
        Column {
            anchors.centerIn: parent
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.parent.width-16
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 9
                text: face.dateLine
                font { pixelSize: Math.min(15,face.width*.028); bold: true; letterSpacing: 1 }
                color: face.dark ? "#effbff" : "#201829"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: face.time
                font { pixelSize: parent.parent.height*.56; bold: true; letterSpacing: -2 }
                color: face.dark ? "#effbff" : "#201829"
            }
        }
    }
}
