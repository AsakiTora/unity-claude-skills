# Context Management

**The file is the memory, not the conversation.** Decisions live on disk so they
survive compaction, `/clear` and crashed sessions.

## Session State File

Keep `production/session-state/active.md` (gitignored) as a living checkpoint:
current task, progress checklist, key decisions, files in progress, open questions.
Update it after each approved design section, architecture decision, implementation
milestone or test result. After compaction, `/clear` or a new session, read it first.

From Production stage on, add a status block the status line parses (all fields optional):

```markdown
<!-- STATUS -->
Epic: Combat System
Feature: Melee Combat
Task: Implement hitbox detection
<!-- /STATUS -->
```

## Incremental File Writing

For multi-section documents (GDDs, architecture docs, lore):

1. Create the file with all section headers first.
2. Draft one section at a time; write it to the file as soon as it is approved.
3. Update `active.md` after each section.

Only the current section's discussion then needs to stay in context.

## Compaction

When compacting, keep: the pointer to `active.md`, files modified this session and
why, decisions and their rationale, sprint task status, agent outcomes
(success/failure/blocked), test pass/fail counts, open blockers and questions, the
current step, and which document sections are written vs in progress.
