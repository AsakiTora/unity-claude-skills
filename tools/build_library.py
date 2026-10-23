"""One-time bootstrap: split source/ into packs/ and template/ per SKILLS-PLAN.md.

After bootstrap, packs/ and template/ are the source of truth and are edited
directly. Re-running wipes those edits, so it requires --force.

    python -I tools/build_library.py [--force]
"""
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "source")
SRC_CLAUDE = os.path.join(SRC, ".claude")
PACKS = os.path.join(ROOT, "packs")
TEMPLATE = os.path.join(ROOT, "template")

PACK_SKILLS = {
    "core": [
        "code-review", "bug-report", "hotfix", "perf-profile", "tech-debt", "security-audit",
        "smoke-check", "regression-suite", "test-setup", "test-helpers", "test-flakiness",
        "test-evidence-review", "asset-audit", "ponytail", "codebase-design",
        "improve-codebase-architecture", "domain-modeling", "resolving-merge-conflicts",
        "handoff", "help", "start", "project-stage-detect", "setup-engine", "skill-test",
        "skill-improve", "writing-for-agents", "grill-with-docs", "research", "python-pipeline",
        "git-commit-review",
    ],
    "maintain": [
        "bug-triage", "changelog", "patch-notes", "release-checklist", "launch-checklist",
        "day-one-patch", "balance-check", "localize", "playtest-report", "soak-test",
        "quick-design", "reverse-document", "adopt",
    ],
    "preprod": [
        "brainstorm", "prototype", "art-bible", "asset-spec", "map-systems", "design-system",
        "design-review", "review-all-gdds", "consistency-check", "content-audit",
        "propagate-design-change", "architecture-decision", "architecture-review",
        "create-architecture", "create-control-manifest", "create-epics", "create-stories",
        "story-readiness", "dev-story", "story-done", "vertical-slice", "gate-check",
        "sprint-plan", "sprint-status", "scope-check", "estimate", "milestone-review",
        "retrospective", "qa-plan", "ux-design", "ux-review", "onboard",
    ],
    "team": [
        "team-audio", "team-combat", "team-level", "team-live-ops", "team-narrative",
        "team-polish", "team-qa", "team-release", "team-ui",
    ],
}

DROPPED_SKILLS = {
    # not Unity
    "ui-styling", "ui-ux-pro-max", "slides", "banner-design", "brand", "design",
    "create-rule", "wizard",
    # issue-tracker pack (no tracker in use)
    "setup-matt-pocock-skills", "to-spec", "to-tickets", "to-questionnaire", "triage",
    "wayfinder", "teach", "wait-what",
    # duplicates
    "tdd", "diagnosing-bugs", "grill-me", "grilling", "implement", "ask-matt",
}

RENAMES = {
    "code-review": "unity-code-review",
    "brainstorm": "game-concept",
    "help": "studio-help",
}

DROPPED_AGENT_PREFIXES = ("godot-", "ue-", "unreal-")
TEMPLATE_SKIP = {"skills", "agent-memory"}


def main():
    if (os.path.exists(PACKS) or os.path.exists(TEMPLATE)) and "--force" not in sys.argv:
        raise SystemExit("packs/ or template/ already exists; pass --force to wipe and rebuild")
    on_disk = {d for d in os.listdir(os.path.join(SRC_CLAUDE, "skills"))
               if os.path.isdir(os.path.join(SRC_CLAUDE, "skills", d))}
    assigned = [s for skills in PACK_SKILLS.values() for s in skills]
    dupes = {s for s in assigned if assigned.count(s) > 1}
    unknown = (set(assigned) | DROPPED_SKILLS) - on_disk
    unplaced = on_disk - set(assigned) - DROPPED_SKILLS
    if dupes or unknown or unplaced:
        raise SystemExit(f"plan mismatch: dupes={dupes} unknown={unknown} unplaced={unplaced}")

    for d in (PACKS, TEMPLATE):
        shutil.rmtree(d, ignore_errors=True)

    for pack, skills in PACK_SKILLS.items():
        for s in skills:
            shutil.copytree(os.path.join(SRC_CLAUDE, "skills", s),
                            os.path.join(PACKS, pack, RENAMES.get(s, s)))

    dst_claude = os.path.join(TEMPLATE, ".claude")
    for entry in os.listdir(SRC_CLAUDE):
        if entry in TEMPLATE_SKIP:
            continue
        src = os.path.join(SRC_CLAUDE, entry)
        dst = os.path.join(dst_claude, entry)
        if os.path.isdir(src):
            shutil.copytree(src, dst)
        else:
            os.makedirs(dst_claude, exist_ok=True)
            shutil.copy2(src, dst)
    agents_dir = os.path.join(dst_claude, "agents")
    for f in os.listdir(agents_dir):
        if f.startswith(DROPPED_AGENT_PREFIXES):
            os.remove(os.path.join(agents_dir, f))
    for f in ("CLAUDE.md", "AGENTS.md"):
        shutil.copy2(os.path.join(SRC, f), os.path.join(TEMPLATE, f))

    print({p: len(s) for p, s in PACK_SKILLS.items()}, "dropped:", len(DROPPED_SKILLS))


if __name__ == "__main__":
    main()
