#!/usr/bin/env python3
"""Pick an available iOS simulator without scraping display names."""
import json
import sys
import re

def select_device(payload, device_family):
    if device_family not in ("iPhone", "iPad"):
        raise ValueError("Expected iPhone or iPad")
    candidates = []
    for runtime, devices in payload.get("devices", {}).items():
        match = re.fullmatch(r"com\.apple\.CoreSimulator\.SimRuntime\.iOS-(\d+(?:-\d+)*)", runtime)
        if not match:
            continue
        version = tuple(int(part) for part in match.group(1).split("-"))
        for device in devices:
            if device.get("isAvailable") is True and device.get("name", "").startswith(device_family) and device.get("udid"):
                candidates.append((version, device["name"], device["udid"]))
    if not candidates:
        raise ValueError("No available " + device_family + " simulator")
    return max(candidates)[-1]

if __name__ == "__main__":
    try:
        print(select_device(json.load(sys.stdin), sys.argv[1]))
    except (IndexError, ValueError) as error:
        print(error, file=sys.stderr)
        sys.exit(1)
