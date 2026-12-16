"""Run after login. Output only timing, memory and optional battery readings."""
import csv
import sys
import time
from pathlib import Path
from statistics import median


def memory(text):
    fields = {line.split(":")[0]: int(line.split()[1]) for line in text.splitlines()
              if line.startswith(("MemTotal:", "MemAvailable:", "SwapTotal:", "SwapFree:"))}
    return ((fields["MemTotal"] - fields["MemAvailable"]) * 1024,
            (fields["SwapTotal"] - fields["SwapFree"]) * 1024)


def watts():
    for battery in Path("/sys/class/power_supply").glob("BAT*"):
        def read(name):
            return (battery / name).read_text().strip()
        try:
            if read("status") == "Discharging":
                if (battery / "power_now").exists():
                    return int(read("power_now")) / 1e6
                return abs(int(read("current_now"))) * int(read("voltage_now")) / 1e12
        except (OSError, ValueError):
            continue
    return None


def main():
    start = time.monotonic()
    out = csv.writer(sys.stdout)
    out.writerow(["elapsed_s", "used_bytes", "swap_bytes", "discharge_W"])
    samples = []
    for i in range(12):
        time.sleep(max(0, start + 300 + 5*i - time.monotonic()))
        used, swap = memory(Path("/proc/meminfo").read_text())
        samples.append(used)
        out.writerow([round(time.monotonic()-start, 2), used, swap, watts()])
        sys.stdout.flush()
    print(f"median={median(samples)} max={max(samples)} excess={max(0,max(samples)-10**9)}",
          file=sys.stderr)


if __name__ == "__main__":
    main()
