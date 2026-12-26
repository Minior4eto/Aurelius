#!/usr/bin/env python3
"""aurelius-settings show | get KEY | set KEY VALUE | undo | state | save HASH JSON"""
import copy
import fcntl
import hashlib
import json
import os
import re
import sys
import tempfile
from pathlib import Path

ORDER = ("ram", "agents", "clock", "scene", "disk", "network", "volume", "power")
PINS = ("appearance", "terminal", "calendar", "scene")
DEFAULTS = {
    "schemaVersion": 1,
    "style": {"typeface": "serif", "weight": "regular", "size": 100,
              "position": "auto", "material": "glass", "radius": 22},
    "bar": {"height": 34, "opacity": 94, "radius": 16, "layout": "floating", "agents": "on", "date": "on", "power": "on",
            "order": list(ORDER), "network": "on", "ram": "on", "disk": "on", "volume": "on", "scene": "on"},
    "dock": {"visibility": "intelligent", "pins": list(PINS), "size": "medium"},
    "wallpaper": {"source": "dawn", "depth": "auto"},
    "palette": {"mode": "wallpaper", "locks": {}},
}
RANGES = {"bar.height": (24, 64), "bar.opacity": (75, 100), "bar.radius": (0, 32),
          "style.size": (70, 120), "style.radius": (0, 32)}
CHOICES = {
    "style.typeface": ("serif", "sans", "mono"),
    "style.weight": ("regular", "bold"),
    "style.position": ("auto", "left", "center", "right", "lower"),
    "style.material": ("glass", "satin", "solid"),
    "bar.layout": ("floating", "full", "islands", "split", "minimal"),
    **{f"bar.{key}": ("on", "off") for key in (*ORDER, "date") if key != "clock"},
    "dock.size": ("small", "medium", "large"),
    "dock.visibility": ("intelligent", "always", "auto", "off"),
    "wallpaper.depth": ("auto", "plain", "off"),
    "wallpaper.source": ("dawn", "night"),
    "palette.mode": ("wallpaper", "neutral"),
}
ACCENT = "palette.locks.accent"


def local_image(value):
    return (isinstance(value, str) and value.startswith("/") and not value.startswith("//")
            and not re.search(r"[\x00-\x1f]", value)
            and Path(value).suffix.lower() in (".png", ".jpg", ".jpeg"))


def validate(data):
    if not isinstance(data, dict) or set(data) != set(DEFAULTS):
        raise ValueError("Check the configuration fields")
    if type(data["schemaVersion"]) is not int or data["schemaVersion"] != 1:
        raise ValueError("Unsupported schema version")
    for section in ("style", "wallpaper", "palette", "bar", "dock"):
        if not isinstance(data[section], dict) or set(data[section]) != set(DEFAULTS[section]):
            raise ValueError(f"Check the {section} fields")
    order = data["bar"]["order"]
    if (not isinstance(order, list) or len(order) != len(ORDER)
            or not all(item in order for item in ORDER)):
        raise ValueError("Bar order must include each module and the clock exactly once")
    pins = data["dock"]["pins"]
    if (not isinstance(pins, list) or not pins or any(pin not in PINS for pin in pins)
            or len(set(pins)) != len(pins)):
        raise ValueError("Choose one or more distinct dock actions")
    for key, (low, high) in RANGES.items():
        section, name = key.split(".")
        value = data[section][name]
        if type(value) is not int or not low <= value <= high:
            raise ValueError(f"{key} must be an integer from {low} to {high}")
    for key, options in CHOICES.items():
        section, name = key.split(".")
        if key == "wallpaper.source" and local_image(data[section][name]):
            continue  # A saved image may have moved. Keep other settings usable.
        if data[section][name] not in options:
            raise ValueError(f"{key} must be one of {', '.join(options)}")
    locks = data["palette"]["locks"]
    if locks != {} and (not isinstance(locks, dict) or set(locks) != {"accent"}
                        or not re.fullmatch("#[0-9a-fA-F]{6}", str(locks["accent"]))):
        raise ValueError("Use #RRGGBB for a locked accent")
    return data


def load(path):
    if path.is_symlink():
        raise ValueError("Refusing a symlink")
    data = json.loads(path.read_text(encoding="utf-8"))
    # Expand the original preview in memory. Persist only on explicit save.
    if isinstance(data, dict):
        if isinstance(data.get("wallpaper"), dict):
            data["wallpaper"].setdefault("depth", "auto")
        data.setdefault("style", DEFAULTS["style"].copy())
        data.setdefault("dock", DEFAULTS["dock"].copy())
        if isinstance(data["dock"], dict):
            data["dock"].setdefault("pins", list(PINS))
            data["dock"].setdefault("size", "medium")
        if isinstance(data.get("bar"), dict):
            bar = data["bar"]
            order = bar.get("order")
            if ("network" not in bar and isinstance(order, list)
                    and "network" not in order and "volume" in order):
                order.insert(order.index("volume"), "network")
            for name in (*ORDER, "date", "order", "opacity", "radius"):
                if name == "clock":
                    continue
                data["bar"].setdefault(name, DEFAULTS["bar"][name])
    return validate(data)


def revision(data):
    return hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()


def write_atomic(path, data):
    handle, temporary = tempfile.mkstemp(dir=path.parent, prefix=".preferences-")
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as stream:
            # Keep the default representation readable by the generation 12 writer.
            stored = copy.deepcopy(data)
            if stored["style"] == DEFAULTS["style"]:
                del stored["style"]
            if stored["wallpaper"]["depth"] == "auto":
                del stored["wallpaper"]["depth"]
            bar = stored["bar"]
            order = bar["order"]
            if bar["network"] == "on" and order.index("network") + 1 == order.index("volume"):
                del bar["network"]
                order.remove("network")
            json.dump(stored, stream, indent=2)
            stream.write("\n")
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)
    directory = os.open(path.parent, os.O_RDONLY)
    try:
        os.fsync(directory)
    finally:
        os.close(directory)


def current(path, initialize):
    if path.exists() or path.is_symlink():
        return load(path)
    data = copy.deepcopy(DEFAULTS)
    legacy = path.with_name("preferences.json")
    if legacy.is_symlink():
        raise ValueError("Refusing a legacy symlink")
    if legacy.exists():
        old = json.loads(legacy.read_text())
        if (not isinstance(old, dict) or set(old) != {"version", "bar"}
                or type(old["version"]) is not int or old["version"] != 1
                or not isinstance(old["bar"], dict) or set(old["bar"]) != {"height"}):
            raise ValueError("Check legacy preferences.json")
        data["bar"]["height"] = old["bar"]["height"]
        validate(data)
        initialize = True  # Leave the original intact as a backup.
    if initialize:
        write_atomic(path, data)
    return data


def edit(data, args, backup):
    if args == ["undo"]:
        return load(backup)
    if len(args) == 3 and args[0] == "save":
        if revision(data) != args[1]:
            raise ValueError("Settings changed elsewhere. Cancel and try again.")
        return validate(json.loads(args[2]))
    updated = copy.deepcopy(data)
    if len(args) != 3 or args[0] != "set":
        raise ValueError(__doc__)
    _, key, raw = args
    if key in ("dock.pins", "bar.order"):
        section, name = key.split(".")
        updated[section][name] = raw.split(",")
    elif key == ACCENT:
        updated["palette"]["locks"] = {} if raw == "auto" else {"accent": raw}
    elif key in CHOICES or key in RANGES:
        section, name = key.split(".")
        updated[section][name] = int(raw) if key in RANGES else raw
    else:
        raise ValueError("Unknown setting")
    return validate(updated)


def execute(args, root):
    root.mkdir(mode=0o700, parents=True, exist_ok=True)
    path = root / "config.json"
    backup = root / "previous.json"
    # Lock a stable inode across atomic replacements.
    with open(root / "config.lock", "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        data = current(path, args == ["state"])
        if args == ["show"]:
            print(json.dumps(data, indent=2))
        elif len(args) == 2 and args[0] == "get":
            key = args[1]
            if key in ("dock.pins", "bar.order"):
                section, name = key.split(".")
                print(",".join(data[section][name]))
            elif key == ACCENT:
                print(data["palette"]["locks"].get("accent", "auto"))
            elif key in CHOICES or key in RANGES:
                section, name = key.split(".")
                print(data[section][name])
            else:
                raise ValueError("Unknown setting")
        else:
            if args != ["state"]:
                updated = edit(data, args, backup)
                source = updated["wallpaper"]["source"]
                if (args != ["undo"] and source != data["wallpaper"]["source"]
                        and local_image(source)
                        and not (Path(source).is_file() and os.access(source, os.R_OK))):
                    raise ValueError("Choose a readable local PNG or JPEG file")
                if updated != data or not path.exists():
                    write_atomic(backup, data)
                    write_atomic(path, updated)
                    data = updated
            if args[0] in ("state", "save"):
                print(json.dumps(dict(config=data, revision=revision(data))))


if __name__ == "__main__":
    base = os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config"
    try:
        execute(sys.argv[1:], Path(base) / "aurelius")
    except (ValueError, OSError) as error:
        sys.exit(f"aurelius-settings: {error}")
