# Baselines

On each of three cold boots log into the normal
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

## 2026-12-16 · Setup desktop in KVM

Same virtual hardware as above plus an ich9 sound card with no host
audio. DRM backend, VirtIO with 3D off. The renderer was not probed
again. Each boot logged in on tty1, ran `exec start-hyprland`, waited
at least five minutes and took 12 readings five seconds apart. No login
shell or application window stayed open. No caches were dropped.

| Stage | Median bytes | Maximum bytes | Swap |
|---|---:|---:|---:|
| Generation 4, Hyprland only | 666,677,248 | 667,377,664 | 0 |
| Generation 5, plus Quickshell | 719,269,888 | 720,142,336 | 0 |
| Generation 6, cold boot 1 | 715,808,768 | 716,152,832 | 0 |
| Generation 6, cold boot 2 | 710,991,872 | 711,483,392 | 0 |
| Generation 6, cold boot 3 | 709,804,032 | 710,283,264 | 0 |

All 36 generation 6 readings are under 1,000,000,000 bytes. Generations
4 and 5 are one boot each. Quickshell cost about 52 MB, which includes
PipeWire, started in generation 5 but not in 4. The audio, lock and
settings additions showed no measurable extra cost. UPower starts on
demand and was inactive while sampling. There is no bar, lock daemon or
swap yet, so this does not close milestone one. It says nothing about
the laptop.

## 2026-12-21 · Generation 15 native desktop

The installed KVM guest at [35ec384](https://github.com/Minior4eto/Aurelius/commit/35ec384cbe61f440f528416160eee67dad93768f)
passed all 36 readings. The median across the three runs was 878,153,728
bytes. The peak left 120,097,280 bytes below the decimal 1 GB limit.

| Cold boot | Median bytes | Maximum bytes | Peak excess | Swap used |
|---|---:|---:|---:|---:|
| 1 | 879,874,048 | 879,902,720 | 0 | 0 |
| 2 | 878,153,728 | 878,186,496 | 0 | 0 |
| 3 | 876,556,288 | 876,584,960 | 0 | 0 |

Each run started from a powered-off guest with two virtual CPUs, 4096 MiB
RAM and VirtIO graphics. The display ran at 1280×800 and 74.994 Hz.
After each run eglinfo reported llvmpipe with LLVM 21.1.8. The desktop
used Moonrise, automatic colours, the depth clock, 32 px Islands bar,
89% opacity, 10 px corners and Smart dock. Quickshell, PipeWire,
WirePlumber, DHCP and the firewall were active. The guest uses swaylock
on demand and has no separate lock daemon. It has no swap or battery.
Brightness, power profile and discharge measurements do not apply.

To repeat, power on, sign in on tty1 and run `exec start-hyprland`.
From the guest checkout, check `bash tests/desktop.sh` and that no
application windows are open. Run the sampler above as a transient
user service from a separate console. Use Python from the installed
settings wrapper if Python is absent from PATH. Log out of the console
before sampling. After six minutes repeat the desktop and service checks
and retrieve the CSV. Shut down completely between runs. Leave caches
alone. Keep the CSV files private.

The recorded times were 300 through 355 seconds at five-second intervals
on each boot. Memory is MemTotal minus MemAvailable inside the guest.
The maximum was 163,749,888 bytes above the earlier generation 6
maximum. That baseline lacked the native bar, dock and wallpaper.
The difference includes all intervening changes. It cannot isolate
one component. No system or user units failed at the end of the runs.
This result covers the current guest workload only. Repeat when adding
services and later on physical hardware.

## 2026-12-26 · Generation 17 visual refinement

The [refined shell](https://github.com/Minior4eto/Aurelius/commit/942c6df90b841d07eac765e43710059bda747f55)
passed all 36 readings across three cold boots in KVM. The median was
890,445,824 bytes. Peak use left 107,612,672 bytes below the strict
1,000,000,000-byte limit.

| Guest run | Median bytes | Maximum bytes | Swap used |
|---|---:|---:|---:|
| Generation 16, one existing session | 873,758,720 | 873,779,200 | 0 |
| Generation 17, cold boot 1 | 892,370,944 | 892,387,328 | 0 |
| Generation 17, cold boot 2 | 890,445,824 | 890,458,112 | 0 |
| Generation 17, cold boot 3 | 813,883,392 | 813,912,064 | 0 |

The new peak was 18,608,128 bytes above the single baseline peak.
The baseline session had already been running for several minutes
before the sampler started. Boot 3 was lower than the other two despite
the same active service and layer checks. The reason is unknown. These
system-wide measurements cannot isolate the cost of the new components.

Use the generation 15 protocol above with the same guest and saved
profile, including Moonrise and the Smart dock. Generation 17 used the
new defaults for the serif clock, glass and corners. All three boots
used 1280 × 800 and llvmpipe with LLVM 21.1.8. The desktop, audio,
DHCP and firewall services were active. No application windows or
failed units were reported. No caches were dropped. The same sampler
ran from 300 to 355 seconds at five-second intervals. An initial
service launch with a relative script path produced no samples.
Using the absolute guest path fixed it. All three counted runs began
from power off after that fix. This covers the default guest desktop.
Other wallpapers and physical hardware need separate measurements.
