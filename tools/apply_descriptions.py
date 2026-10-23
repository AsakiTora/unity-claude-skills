"""Write new skill descriptions into SKILL.md frontmatter.

Usage: python -I tools/apply_descriptions.py PROPOSALS.json [...]
Each JSON maps skill name -> description. The skill is looked up under packs/*/<name>/.
Replaces the whole `description:` entry (including folded/indented continuation lines)
with a single double-quoted line. Other frontmatter keys are untouched.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FRONTMATTER = re.compile(r"\A---\r?\n(.*?)\r?\n---", re.S)
DESC_ENTRY = re.compile(r"^description:[^\n]*(?:\n[ \t]+[^\n]*)*", re.M)

errors = []
count = 0
for proposal_file in sys.argv[1:]:
    proposals = json.load(open(proposal_file, encoding="utf-8"))
    for name, desc in proposals.items():
        matches = glob.glob(os.path.join(ROOT, "packs", "*", name, "SKILL.md"))
        if len(matches) != 1:
            errors.append(f"{name}: found {len(matches)} SKILL.md")
            continue
        if '"' in desc or "\n" in desc or not desc.strip():
            errors.append(f"{name}: description has a double quote, newline or is empty")
            continue
        if len(desc) > 600:
            errors.append(f"{name}: {len(desc)} chars (> 600)")
            continue
        path = matches[0]
        raw = open(path, encoding="utf-8", newline="").read()
        nl = "\r\n" if "\r\n" in raw else "\n"
        text = raw.replace("\r\n", "\n")
        fm = FRONTMATTER.match(text)
        if not fm or len(DESC_ENTRY.findall(fm.group(1))) != 1:
            errors.append(f"{name}: frontmatter has no single description entry")
            continue
        new_fm = DESC_ENTRY.sub(lambda m: "description: " + json.dumps(desc, ensure_ascii=False), fm.group(1))
        text = text[:fm.start(1)] + new_fm + text[fm.end(1):]
        open(path, "w", encoding="utf-8", newline="").write(text.replace("\n", nl))
        count += 1

print(f"updated {count} skills")
for e in errors:
    print("ERROR", e)
sys.exit(1 if errors else 0)
