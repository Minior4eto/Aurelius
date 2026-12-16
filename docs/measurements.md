# Baselines

No complete desktop run yet. On each of three cold boots log into the normal
desktop. With Python 3 available, run from the project directory immediately
after login, using a distinct filename per environment, stage and boot.

```sh
mkdir -p measurements
nohup python3 tools/sample.py > measurements/ryoku-1.csv 2> measurements/ryoku-1.txt </dev/null &
```

Close the terminal and user apps. Leave networking, audio, lock service,
shell and bar running. Leave caches alone. The sampler waits five minutes
and records 12 readings five seconds apart. Allow six minutes before opening
anything. Discard interrupted runs or ones disturbed by sleep. To cancel,
stop the specific background job from the launching shell before closing it.

Log commit, stage, guest or laptop, enabled services, renderer, brightness,
actual refresh, power profile, charge level and workload. Record median
and maximum used bytes, swap trend and peak excess per boot. Only pass
the complete desktop if every reading across all boots is ≤1,000,000,000
bytes. Investigate excess by process and compare stages. Keep raw samples
local. Measure the guest from inside. Console results are diagnostic only.

On the laptop repeat unplugged under matched settings, no VM running.
Report mean discharge watts only for complete discharging samples. Blank
means unavailable. Repeat for longer windows before estimating endurance.
Never infer physical battery life or resume reliability from a guest.

## 2026-12-16 · Hyprland diagnostic in KVM

A single session on the installed guest used 4096 MiB, two CPUs,
VirtIO graphics with 3D off, 1280×800 at 74.994 Hz and the DRM backend.
A Wayland eglinfo probe after sampling reported Mesa llvmpipe with
LLVM 21.1.8. The probe also warned about failed DRI2 screens. No
software rendering override was applied. No laptop measurements apply.

Generation 3 booted and generation 4 was activated in that session.
The serial login stayed open. After the build and shortcut tests,
all graphical windows were closed. Sampling started over five minutes
after login, using awk on /proc/meminfo every five seconds for 12
readings. No caches were dropped. The running generation's system
path starts with rldqxxwk2b4wfh0zkxsnrxsyfdpccifa.

| Median bytes | Maximum bytes | Swap used | Peak excess |
|---:|---:|---:|---:|
| 574,054,400 | 574,074,880 | 0 throughout | 0 |

This interim stage lacks Quickshell, the bar, normal audio and a lock
service. The guest has no swap. Repeat the full procedure above on three
cold boots with all intended services before judging the 1 GB cap.
