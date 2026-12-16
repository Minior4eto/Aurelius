# Baselines

No controlled run yet. On each of three cold boots log into the normal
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
