# Brief: fix logic bugs in skill bodies

Library: D:\Claude_Skill — Claude Code skills for Unity, in packs/<pack>/<skill>/SKILL.md (+ references/).
Shared docs/templates live in template/.claude/docs/ (read-only for you unless your task list names a file there).

Rules:
1. Fix only the issues assigned to you. Read the whole skill (and the other skills/templates it talks to)
   before editing, confirm the issue is real, then make the smallest edit that removes the contradiction.
   If an issue turns out not to be real, leave it and say so.
2. Do not touch the `description:` frontmatter line. Do not rename skills.
3. Keep the path conventions `src/`, `assets/`, `tests/` as they are (deliberate decision) unless your task
   is explicitly about two skills disagreeing on a path.
4. Keep each file's existing line endings (CRLF or LF) and style. Use the Edit tool.
5. Edit only the files of your assigned skills (plus any file your task list names). Do not commit.
6. Finish with a report: per issue, one line — FIXED (what you changed) / NOT REAL (why) / PARTIAL (what is left).
