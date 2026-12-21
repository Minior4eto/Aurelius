// Each sample represents one bucket of the downscaled photo.
// Vote in overlapping hue bands so reds across the hue boundary stay together.
function analyse(colors) {
    const votes = Array(24).fill(0)
    let brightness = 0
    let weight = 0
    for (const c of colors) {
        brightness += .2126*c.r + .7152*c.g + .0722*c.b
        const chroma = Math.max(c.r,c.g,c.b) - Math.min(c.r,c.g,c.b)
        if (chroma < .08 || c.hslHue < 0) continue
        weight += chroma
        for (let i=0; i<votes.length; ++i) {
            const distance = Math.abs(i/votes.length - c.hslHue)
            votes[i] += chroma * Math.max(0, 1 - 8*Math.min(distance,1-distance))
        }
    }
    const best = votes.indexOf(Math.max(...votes))
    return {
        hue: best/votes.length,
        strength: Math.min(1, weight/Math.max(1,colors.length)*3),
        dark: !colors.length || brightness/colors.length < .55
    }
}

function foreground(c) {
    function linear(x) { return x <= .04045 ? x/12.92 : Math.pow((x+.055)/1.055,2.4) }
    const y = .2126*linear(c.r)+.7152*linear(c.g)+.0722*linear(c.b)
    return y > Math.sqrt(.0525)-.05 ? "black" : "white"
}
