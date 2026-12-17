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

DEFAULTS = {
    "schemaVersion": 1,
    "bar": {"height": 34, "layout": "floating"},
    "wallpaper": {"source": "dawn"},
    "palette": {"mode": "wallpaper", "locks": {}},
}
CHOICES = {
    "bar.layout": ("floating", "full"),
    "wallpaper.source": ("dawn", "night"),
    "palette.mode": ("wallpaper", "neutral"),
}
ACCENT = "palette.locks.accent"


def validate(data):
    if not isinstance(data, dict) or set(data) != set(DEFAULTS):
        raise ValueError("Check the configuration fields")
    if type(data["schemaVersion"]) is not int or data["schemaVersion"] != 1:
        raise ValueError("Unsupported schema version")
    for section in ("wallpaper", "palette", "bar"):
        if not isinstance(data[section], dict) or set(data[section]) != set(DEFAULTS[section]):
            raise ValueError(f"Check the {section} fields")
    height = data["bar"]["height"]
    if type(height) is not int or not 24 <= height <= 64:
        raise ValueError("Height must be an integer from 24 to 64")
    for key, options in CHOICES.items():
        section, name = key.split(".")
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
    return validate(json.loads(path.read_text(encoding="utf-8")))


def revision(data):
    return hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()


def write_atomic(path, data):
    handle, temporary = tempfile.mkstemp(dir=path.parent, prefix=".preferences-")
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as stream:
            json.dump(data, stream, indent=2)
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
    if key == ACCENT:
        updated["palette"]["locks"] = {} if raw == "auto" else {"accent": raw}
    elif key in CHOICES or key == "bar.height":
        section, name = key.split(".")
        updated[section][name] = int(raw) if key == "bar.height" else raw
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
            if key == ACCENT:
                print(data["palette"]["locks"].get("accent", "auto"))
            elif key in CHOICES or key == "bar.height":
                section, name = key.split(".")
                print(data[section][name])
            else:
                raise ValueError("Unknown setting")
        else:
            if args != ["state"]:
                updated = edit(data, args, backup)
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
