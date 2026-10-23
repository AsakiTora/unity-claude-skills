#!/bin/bash
# Bytes Claude loads every session from the template: CLAUDE.md, its @imports, and rules without `paths:`.
cd "$(dirname "$0")/../template" || exit 1
total=0
for f in CLAUDE.md $(grep -oE '^@[^ ]+' CLAUDE.md | sed 's/^@//'); do
  [ -f "$f" ] || { echo "  (missing in template) $f"; continue; }
  n=$(wc -c < "$f"); total=$((total+n)); printf '%6d  %s\n' "$n" "$f"
done
for f in .claude/rules/*.md; do
  head -5 "$f" | grep -q '^paths:' && continue
  n=$(wc -c < "$f"); total=$((total+n)); printf '%6d  %s (rule, always)\n' "$n" "$f"
done
echo "total bytes: $total (~$((total/4)) tokens)"
