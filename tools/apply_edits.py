"""Apply exact, single-occurrence string edits from a JSON-free Python spec module.

Usage: python -I tools/apply_edits.py SPEC.py
SPEC.py defines EDITS = {path: [(old, new), ...]} with LF line endings.
"""
import runpy
import sys

edits = runpy.run_path(sys.argv[1])["EDITS"]
bad = []
for path, pairs in edits.items():
    raw = open(path, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    text = raw.replace("\r\n", "\n")
    for old, new in pairs:
        n = text.count(old)
        if n != 1:
            bad.append(f"{path}: {n}x {old[:70]!r}")
            continue
        text = text.replace(old, new)
    open(path, "w", encoding="utf-8", newline="").write(text.replace("\n", nl))
print("\n".join(bad) or "all edits applied")
sys.exit(1 if bad else 0)
