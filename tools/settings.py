#!/usr/bin/env python3
"""The one writer for Aurelius user preferences. A settings UI must call this too.

usage: aurelius-settings show | get KEY | set KEY VALUE
"""
import copy
import fcntl
import json
import os
import sys
import tempfile
from pathlib import Path

VERSION = 1
DEFAULTS = {"version": VERSION, "bar": {"height": 34}}
# Provisional sanity bounds, not a design choice. The design stage may narrow them.
RANGES = {"bar.height": (24, 64)}


class Invalid(ValueError):
    pass


def preferences_path():
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.join(os.path.expanduser("~"), ".config")
    return Path(base) / "aurelius" / "preferences.json"


def check_value(key, value):
    if key not in RANGES:
        raise Invalid(f"unknown setting {key!r}, expected one of {', '.join(RANGES)}")
    low, high = RANGES[key]
    # bool is a subclass of int, so compare the exact type.
    if type(value) is not int or not low <= value <= high:
        raise Invalid(f"{key} must be a whole number from {low} to {high}")


def validate(data):
    if not isinstance(data, dict) or set(data) != set(DEFAULTS):
        raise Invalid("expected exactly the fields: " + ", ".join(DEFAULTS))
    if type(data["version"]) is not int or data["version"] != VERSION:
        raise Invalid(f"unsupported schema version {data['version']!r}")
    bar = data["bar"]
    if not isinstance(bar, dict) or set(bar) != set(DEFAULTS["bar"]):
        raise Invalid("bar must contain exactly: height")
    check_value("bar.height", bar["height"])
    return data


def load(path):
    if path.is_symlink():
        raise Invalid(f"{path} is a symlink; preferences must be a plain writable file")
    try:
        text = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return copy.deepcopy(DEFAULTS)
    try:
        return validate(json.loads(text))
    except (json.JSONDecodeError, Invalid) as error:
        raise Invalid(f"{path} is invalid and was left untouched: {error}") from None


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


def set_value(path, key, raw):
    try:
        value = int(raw)
    except ValueError:
        raise Invalid(f"{key} must be a whole number") from None
    check_value(key, value)
    path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
    # A separate lock file, because replacing the JSON changes its inode.
    with open(path.with_suffix(".lock"), "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        data = load(path)
        section, name = key.split(".")
        data[section][name] = value
        write_atomic(path, validate(data))


def main(args):
    path = preferences_path()
    try:
        if args == ["show"]:
            print(json.dumps(load(path), indent=2))
        elif len(args) == 2 and args[0] == "get" and args[1] in RANGES:
            section, name = args[1].split(".")
            print(load(path)[section][name])
        elif len(args) == 3 and args[0] == "set":
            set_value(path, args[1], args[2])
        else:
            print(__doc__.strip().splitlines()[-1], file=sys.stderr)
            return 2
    except (Invalid, OSError) as error:
        print(f"aurelius-settings: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
