// A route describes a local forwarding decision, not internet reachability.
function route(text) {
    let rows
    try { rows = JSON.parse(text) } catch (_) { return null }
    if (!Array.isArray(rows)) return null
    const usable = rows.filter(r => r && r.dst === "default" && typeof r.dev === "string"
        && r.dev && r.dev !== "lo" && [undefined,254,"main"].includes(r.table)
        && (!r.type || r.type === "unicast")
        && (r.flags === undefined || Array.isArray(r.flags))
        && !(r.flags || []).some(flag => flag === "linkdown" || flag === "dead"))
    usable.sort((a,b) => (a.metric || 0) - (b.metric || 0))
    const device = usable[0]?.dev ?? ""
    const label = !device ? "No route" : /^wl/.test(device) ? "Wi-Fi"
        : /^(en|eth)/.test(device) ? "Wired" : "Routed"
    return {device, label}
}

function counters(text, device, now) {
    for (const line of text.split("\n")) {
        const colon = line.lastIndexOf(":")
        if (colon < 0 || line.slice(0,colon).trim() !== device) continue
        const fields = line.slice(colon+1).trim().split(/\s+/)
        if (fields.length < 16 || ![fields[0],fields[8]].every(x => /^[0-9]+$/.test(x))) return null
        const rx = Number(fields[0]), tx = Number(fields[8])
        if (Number.isFinite(rx) && Number.isFinite(tx)) return {device,rx,tx,now}
    }
    return null
}

function rates(old, current) {
    if (!old || !current || old.device !== current.device || current.now <= old.now
        || current.rx < old.rx || current.tx < old.tx) return null
    const scale = 1000/(current.now-old.now)
    return {rx:(current.rx-old.rx)*scale, tx:(current.tx-old.tx)*scale}
}

function format(n) {
    if (n === undefined) return "–"
    if (n < 1000) return Math.round(n)+" B/s"
    if (n < 1000000) return (n/1000).toFixed(1)+" kB/s"
    return (n/1000000).toFixed(1)+" MB/s"
}
