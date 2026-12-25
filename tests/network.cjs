const assert = require("node:assert/strict")
const fs = require("node:fs")
const vm = require("node:vm")
const net = {}
vm.runInNewContext(fs.readFileSync(__dirname + "/../desktop/quickshell/Network.js", "utf8"), net)
const route = rows => net.route(JSON.stringify(rows))
const wired = {dst:"default", dev:"enp1s0", metric:50}
const wifi = {...wired, dev:"wlan0", metric:10, table:"main"}
assert.equal(net.route("invalid"), null)
assert.equal(route({}), null)
assert.equal(route([wired,wifi]).label, "Wi-Fi")
for (const skip of [{table:100}, {flags:["dead"]}, {flags:["linkdown"]}, {flags:null},
                    {dev:"lo"}, {type:"unreachable"}, {dst:"local"}]) {
    assert.equal(route([{...wifi,...skip},wired]).label, "Wired")
}
assert.equal(route([]).label, "No route")
assert.equal(route([{...wired, dev:"tun0", table:254}]).label, "Routed")
const line = "  eth0: 100 0 0 0 0 0 0 0 200 0 0 0 0 0 0 0"
assert.equal(net.counters(line,"eth",0), null)
assert.equal(net.counters("eth0: 1","eth0",0), null)
const start = net.counters(line,"eth0",100)
const end = {...start, rx:1600, tx:3200, now:1600}
assert.equal(net.rates(start,end).rx, 1000)
assert.equal(net.rates(start,end).tx, 2000)
for (const change of [{device:"eth1"}, {now:100}, {rx:0}, {tx:10}])
    assert.equal(net.rates(start,{...end,...change}), null)
assert.equal(net.rates(null,end), null)
assert.equal(net.format(undefined), "–")
assert.equal(net.format(0), "0 B/s")
assert.equal(net.format(1500), "1.5 kB/s")
assert.equal(net.format(2000000), "2.0 MB/s")
console.log("Network tests passed")
