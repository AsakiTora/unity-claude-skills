"""Remove Markdown sections whose heading names Godot or Unreal.

A section runs from its heading to the next heading of the same or higher level.
Usage: python -I tools/strip_engine_sections.py FILE...
"""
import re
import sys

HEAD = re.compile(r"^(#{2,6})\s+(.*)$")
ENGINE = re.compile(r"\b(godot|unreal|ue5)\b", re.I)

for path in sys.argv[1:]:
    raw = open(path, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    out, skip_level, in_fence, removed = [], None, False, 0
    for line in raw.replace("\r\n", "\n").split("\n"):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            if skip_level is not None:
                removed += 1
                continue
        m = None if in_fence else HEAD.match(line)
        if m:
            level = len(m.group(1))
            if skip_level is not None and level <= skip_level:
                skip_level = None
            if skip_level is None and ENGINE.search(m.group(2)):
                skip_level = level
        if skip_level is not None:
            removed += 1
            continue
        out.append(line)
    open(path, "w", encoding="utf-8", newline="").write(nl.join(out))
    print(f"{path}: removed {removed} lines")
