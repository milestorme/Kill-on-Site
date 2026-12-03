#!/usr/bin/env python3
"""Compile the newest changelog section into the in-game What's New payload."""
from pathlib import Path
import json
import re

root = Path(__file__).resolve().parent.parent
changelog = (root / "CHANGELOG.md").read_text(encoding="utf-8")
sections = re.split(r"(?m)(?=^## )", changelog)
latest = next(section for section in sections if section.startswith("## "))
version = re.match(r"## (\d+\.\d+\.\d+)(?:\s|$)", latest).group(1)
toc = (root / "KillOnSight-forever.toc").read_text(encoding="utf-8")
assert re.search(r"(?m)^## Version: (.+)$", toc).group(1).strip() == version, "TOC/changelog version mismatch"
lines = []
for line in latest.splitlines()[1:]:
    if line.startswith("### "):
        lines.append(line[4:] + ":")
    elif line.startswith("- "):
        lines.append("• " + line[2:].replace("`", ""))
    elif line.strip():
        raise ValueError("Unexpected changelog line: " + line)
body = "\n\n".join(lines)
(root / "Modules/WhatsNew.lua").write_text(
    "-- Generated from CHANGELOG.md by Tools/generate_whats_new.py. Do not edit by hand.\n"
    "_G.KillOnSight_WhatsNew = {\n"
    f"  version = {json.dumps(version)},\n"
    f"  body = {json.dumps(body, ensure_ascii=False)},\n"
    "}\n", encoding="utf-8")
print("Generated What's New for", version)
