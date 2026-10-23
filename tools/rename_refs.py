"""Rewrite references to renamed skills inside packs/ and template/."""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RENAMES = {"code-review": "unity-code-review", "brainstorm": "game-concept", "help": "studio-help"}
TEXT_EXT = {".md", ".yaml", ".yml", ".sh", ".ps1", ".json", ".txt", ".py", ".cjs"}

patterns = []
for old, new in RENAMES.items():
    # slash command: /old not preceded by a path/word char, not followed by a name char
    patterns.append((re.compile(rf"(?<![\w./-])/{re.escape(old)}(?![\w-])"), f"/{new}"))
    patterns.append((re.compile(rf"skills/{re.escape(old)}(?![\w-])"), f"skills/{new}"))
    patterns.append((re.compile(rf"^name:\s*{re.escape(old)}\s*$", re.M), f"name: {new}"))

changed = 0
for base in ("packs", "template"):
    for dirpath, _, files in os.walk(os.path.join(ROOT, base)):
        for f in files:
            if os.path.splitext(f)[1] not in TEXT_EXT:
                continue
            p = os.path.join(dirpath, f)
            with open(p, encoding="utf-8", newline="") as fh:
                text = fh.read()
            new_text = text
            for rx, rep in patterns:
                # name: rewrite only applies to the renamed skill's own SKILL.md
                if rx.pattern.startswith("^name") and not any(
                        p.endswith(os.path.join(n, "SKILL.md")) for n in RENAMES.values()):
                    continue
                new_text = rx.sub(rep, new_text)
            if new_text != text:
                with open(p, "w", encoding="utf-8", newline="") as fh:
                    fh.write(new_text)
                changed += 1
                if "-v" in sys.argv:
                    print(os.path.relpath(p, ROOT))
print("files changed:", changed)
