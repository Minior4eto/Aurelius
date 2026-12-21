import QtQuick

// Local gradient fixtures. The shell reads the same sky and ridge pigments.
Canvas {
    id: art
    required property bool night
    readonly property color sky: night ? "#101b48" : "#ffad92"
    readonly property color mist: night ? "#80d9ef" : "#fff3c5"
    readonly property color ridge: night ? "#254982" : "#b65457"
    readonly property color ink: night ? "#060f2a" : "#341e39"

    // The clock uses the same two upper ridges, including the seeded detail.
    property var skyline: []
    readonly property real focalX: night ? 422 : 788
    readonly property real zoom: Math.max(width/1280, height/800)
    readonly property real offsetX: (width-1280*zoom)*focalX/1280
    readonly property real offsetY: (height-800*zoom)*.42
    onPaint: {
        const c = getContext("2d")
        c.reset()
        // Fill without stretching. Keep the sun or moon at the same relative position.
        const xSun = focalX
        c.translate(offsetX,offsetY)
        c.scale(zoom,zoom)
        let seed = night ? 214 : 8723
        function rand() { seed = seed * 16807 % 2147483647; return seed / 2147483647 }
        function wash(y, end, a, b) {
            let g = c.createLinearGradient(0,y,0,end)
            g.addColorStop(0,a); g.addColorStop(1,b)
            c.fillStyle = g; c.fillRect(0,y,1280,end-y)
        }
        function disc(x,y,r,fill) {
            c.fillStyle = fill; c.beginPath(); c.arc(x,y,r,0,2*Math.PI); c.fill()
        }
        wash(0,525,sky,mist)
        if (night) {
            for(let i=0;i<500;i++)
                disc(rand()*1280,rand()*385,rand()*1.25,"#b2e5fcff")
        }
        let glow = c.createRadialGradient(xSun,292,60,xSun,292,320)
        glow.addColorStop(0,night ? "#6699dfff" : "#afffffca")
        glow.addColorStop(1,"transparent")
        disc(xSun,292,320,glow)
        disc(xSun,292,74,night ? "#e5faff" : "#fffdec")
        // Jagged silhouettes, mirrored into the lake.
        const outlines = []
        function mountain(points, fill, rough) {
            let path = []
            function split(x,y,u,v) {
                if(u-x < 3) { path.push([x,y]); return }
                let m=(x+u)/2, h=(y+v)/2+(rand()-.5)*Math.pow(u-x,.68)*rough
                split(x,y,m,h); split(m,h,u,v)
            }
            for(let i=2;i<points.length;i+=2)
                split(points[i-2],points[i-1],points[i],points[i+1])
            if (outlines.length < 2) outlines.push(path)
            c.fillStyle=fill
            for(let sign of [1,-1]) {
                c.beginPath(); c.moveTo(0,525)
                for(let p of path) c.lineTo(p[0],525+sign*(p[1]-525))
                c.lineTo(1280,525); c.fill()
            }
        }
        wash(525,800,mist,ridge)
        mountain([0,240,240,380,404,302,550,386,710,339,797,390,1050,238,1285,305],
                 Qt.tint(mist,Qt.alpha(ridge,.32)),1.6)
        mountain([0,335,198,278,400,431,635,359,822,458,1123,312,1285,360],
                 Qt.tint(mist,Qt.alpha(ridge,.6)),1.3)
        mountain([0,317,352,463,503,447,685,500,982,419,1285,239],ridge,1.3)
        mountain([0,405,383,488,608,518,760,526,1035,466,1285,360],
                 Qt.tint(ridge,Qt.alpha(ink,.55)),.85)
        art.skyline = outlines
        c.globalAlpha=.46
        wash(525,800,mist,ink)
        for(let i=0;i<2400;i++){
            let y=rand()*275, x=rand()*1280
            c.fillStyle=Math.abs(x-xSun)<rand()*(40+y*.34) ? "#fcffff" : Qt.alpha(mist,rand()*.45)
            c.fillRect(x,y+525,rand()*(8+y*.13),rand()*1.7)
        }
        c.globalAlpha=1
        function pine(x,y,h) {
            c.fillStyle=ink
            c.fillRect(x-h*.012,y-h,h*.024,h)
            for(let j=1;j<=16;j++){
                let top=y-h+j*h*.046
                c.beginPath()
                for(let d of [-1,1]){
                    c.moveTo(x,top-h*.10)
                    c.lineTo(x+d*h*j*(.006+rand()*.005),top+h*.12)
                    c.lineTo(x,top+h*.08)
                }
                c.fill()
            }
        }
        for(let side of [0,1]){
            c.save()
            if(side) {c.translate(1280,54);c.scale(-1,1)}
            for(let i=0;i<590;i++){
                let y=578+i*.43+12*Math.sin(i/50)
                c.fillStyle=ink; c.fillRect(i,y,2,320)
                if(rand()<.38) pine(i,y+8,(590-i)*(.05+rand()*.31))
            }
            pine(65,645,330); pine(132,658,240); pine(238,703,175)
            c.restore()
        }
    }
}
