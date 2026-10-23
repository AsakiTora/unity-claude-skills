"""One-off: rewrite multi-tool (.agents primary) passages for a Claude-only library."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

EDITS = {
    "packs/core/setup-engine/SKILL.md": [(
        "`CLAUDE.md` and `.agents/` are the primary control plane. Treat `CLAUDE.md` and `.claude/` only as legacy compatibility surfaces: do not read or edit them unless they already exist and the user explicitly requests compatibility synchronization or migration. If `.claude/docs/technical-preferences.md` is absent, do not silently fall back to a legacy preferences file; create the primary file through step 4. When migration is explicitly requested, read the existing legacy file, propose the primary equivalent without carrying obsolete tool/model metadata forward, and obtain separate approval for each primary or compatibility write. Compatibility synchronization must not replace the primary files.",
        "`CLAUDE.md` and `.claude/` are the only control plane. If `.claude/docs/technical-preferences.md` is absent, create it through step 4. Ignore `AGENTS.md`, `.agents/`, `.cursor/` and `.gemini/` unless the user explicitly asks to migrate content from them; then propose the `.claude/` equivalent without carrying obsolete tool/model metadata forward, and obtain separate approval for each write.",
    )],
    "packs/core/skill-improve/SKILL.md": [(
        "Improve one existing skill without broadening its purpose. `.agents/skills` is\nauthoritative; `.claude/skills` is an exact compatibility mirror.",
        "Improve one existing skill without broadening its purpose. Skills live in\n`.claude/skills`.",
    )],
    "packs/core/skill-test/SKILL.md": [(
        "skills. `.agents/skills` is authoritative. `.claude/skills` is a legacy\ncompatibility tree used only for drift comparison.",
        "skills under `.claude/skills`.",
    )],
    "packs/preprod/architecture-review/SKILL.md": [(
        "- `CLAUDE.md` and relevant `.agents/` project guidance. Treat `.agents` as primary; use legacy locations only when an existing project file explicitly depends on them.",
        "- `CLAUDE.md` and relevant `.claude/` project guidance (docs, rules).",
    )],
    "packs/preprod/design-system/SKILL.md": [
        ("documents. Treat `.agents` as the primary agent/skill tree. If a required studio\ntemplate exists only under `.claude/docs`, use it as a compatibility template; do\nnot treat it as the workspace instruction authority.",
         "documents. Studio templates live under `.claude/docs/templates`."),
        ("`.claude/docs/templates/game-design-document.md`, falling back to the compatibility\ntemplate `.claude/docs/templates/game-design-document.md` when no primary template\nexists. Do not",
         "`.claude/docs/templates/game-design-document.md`. Do not"),
    ],
    "packs/preprod/design-system/references/section-guidance.md": [(
        "come from the template selected in `SKILL.md` section 3: prefer the primary\n`.agents` template and use the `.claude` template only as its documented\ncompatibility fallback.",
        "come from the template selected in `SKILL.md` section 3\n(`.claude/docs/templates/game-design-document.md`).",
    )],
    "packs/preprod/design-system/references/specialist-reviews.md": [(
        "  `.claude/docs/director-gates.md` when present, otherwise from the compatibility\n  document `.claude/docs/director-gates.md`. Ask",
        "  `.claude/docs/director-gates.md`. Ask",
    )],
    "packs/preprod/gate-check/SKILL.md": [(
        "1. Read `CLAUDE.md` and treat `.agents/` as the primary agent configuration tree.",
        "1. Read `CLAUDE.md` and the `.claude/` docs it imports.",
    )],
    "packs/preprod/gate-check/references/unity-gate-rubrics.md": [(
        "under the project's current `.agents/` or `docs/` structure.",
        "under `.claude/docs/` or `docs/`.",
    )],
    "packs/preprod/review-all-gdds/SKILL.md": [(
        "Treat `.agents/` and `CLAUDE.md` as the workspace instruction sources.",
        "Treat `CLAUDE.md` and `.claude/` as the workspace instruction sources.",
    )],
    "packs/preprod/ux-design/SKILL.md": [(
        "from project guidance under `CLAUDE.md` or `.agents/` when configured. The legacy `.claude/docs/technical-preferences.md` may be read as a compatibility source.",
        "from `CLAUDE.md` and `.claude/docs/technical-preferences.md` when configured.",
    )],
    "template/.claude/CONTRIBUTING.md": [(
        "- Skills are authored in `.claude/skills/<name>/SKILL.md`; matching\n  `.claude/skills/<name>/` folders are compatibility mirrors. Keep both trees\n  synchronized. Flat",
        "- Skills are authored in `.claude/skills/<name>/SKILL.md`. In the central\n  library (D:\\Claude_Skill) they live in `packs/<pack>/<name>/` and are copied\n  into projects by `sync.ps1`. Flat",
    )],
    "template/.claude/docs/hooks-reference.md": [(
        "`.claude/skills/` primary or `.claude/skills/` mirror changes | Advises running `/skill-test`; `.claude/skills/` is authoritative and `.claude/skills/` remains its compatibility mirror |",
        "`.claude/skills/` changes | Advises running `/skill-test` |",
    )],
    "template/.claude/hooks/validate-skill-change.sh": [
        ("# Fires when a primary skill or compatibility mirror is written or edited.",
         "# Fires when a skill under .claude/skills/ is written or edited."),
        ("# `.claude/skills/` is authoritative; `.claude/skills/` is a compatibility mirror.\nif ! echo \"$FILE_PATH\" | grep -qE '(^|/)\\.(agents|claude)/skills/'; then",
         "if ! echo \"$FILE_PATH\" | grep -qE '(^|/)\\.claude/skills/'; then"),
        ("# Extract the skill name from either supported tree.\nSKILL_NAME=$(echo \"$FILE_PATH\" | grep -oE '\\.(agents|claude)/skills/[^/]+' | sed -E 's|\\.(agents|claude)/skills/||')",
         "SKILL_NAME=$(echo \"$FILE_PATH\" | grep -oE '\\.claude/skills/[^/]+' | sed -E 's|\\.claude/skills/||')"),
        ("echo \"Keep .claude/skills as an exact compatibility mirror of .agents/skills.\" >&2\n", ""),
    ],
}

failed = []
for rel, pairs in EDITS.items():
    path = os.path.join(ROOT, rel)
    with open(path, encoding="utf-8", newline="") as fh:
        raw = fh.read()
    crlf = "\r\n" in raw
    text = raw.replace("\r\n", "\n")
    for old, new in pairs:
        if text.count(old) != 1:
            failed.append(f"{rel}: found {text.count(old)}x: {old[:60]!r}")
            continue
        text = text.replace(old, new)
    if crlf:
        text = text.replace("\n", "\r\n")
    with open(path, "w", encoding="utf-8", newline="") as fh:
        fh.write(text)

print("\n".join(failed) or "all edits applied")
sys.exit(1 if failed else 0)
