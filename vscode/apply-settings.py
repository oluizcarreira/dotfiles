#!/usr/bin/env python3
"""Merge portable settings into a local VS Code JSON settings file."""
import argparse
import json
import shutil
from pathlib import Path
from datetime import datetime
p = argparse.ArgumentParser()
p.add_argument("platform", choices=["bluefin", "windows"])
p.add_argument("target", type=Path)
args = p.parse_args()
root = Path(__file__).resolve().parent
target = args.target.expanduser()
current = json.loads(target.read_text(encoding="utf-8-sig")) if target.exists() else {}
if not isinstance(current, dict):
    raise ValueError("Expected a JSON object")
for name in ["settings.json", args.platform + ".json"]:
    current.update(json.loads((root / name).read_text()))
if target.exists():
    shutil.copy2(target, target.with_name(target.name + ".bak." + datetime.now().strftime("%Y%m%d-%H%M%S")))
target.parent.mkdir(parents=True, exist_ok=True)
target.write_text(json.dumps(current, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
