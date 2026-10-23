# Brief: rewrite skill descriptions (proposal only)

Library: D:\Claude_Skill — Claude Code skills for Unity game projects, in packs/<pack>/<skill>/SKILL.md.
All current descriptions (85 skills) with a `weak` flag: tools/descriptions_before.json.

## Goal
Claude picks a skill from its `description` alone. Rewrite the description of each assigned skill so Claude
knows WHAT it does and WHEN to use it, and can tell it apart from neighbours.

## Rules
1. Read the whole SKILL.md (and skim references/ if the body points there) before writing. Describe what the
   skill actually does, not what its title suggests. Never invent capabilities.
2. Shape: `<What it does, one sentence, naming the main output file/artifact if any>. Use when <concrete
   situations and typical user phrasings>. [Not for <X> — use <other skill>.]` The last sentence only when a
   real neighbour could be confused with it.
3. English. 200–450 characters is the target; never above 600.
4. Plain text, no double quotes (") and no line breaks — it will be stored as a YAML double-quoted string.
   Use single quotes or backticks if you must quote.
5. Mention prerequisites in the "Use when" part when the body enforces them (e.g. "after /create-epics").
6. Neighbours to separate from, besides the other library skills in descriptions_before.json:
   - superpowers plugin: brainstorming, systematic-debugging, test-driven-development, writing-plans,
     executing-plans, subagent-driven-development, requesting-code-review, receiving-code-review,
     verification-before-completion, writing-skills, finishing-a-development-branch
   - unity plugin: unity:localization, unity:build-live-game, unity:optimize-audio, unity:optimize-web,
     unity:optimize-text-mesh-pro, unity:ui, unity:ui-ugui, unity:ui-uitk, unity:unity-cli,
     unity:unity-package-management, unity:physics-3d-collision, unity:urp-postprocessing,
     unity:setup-multiplayer-services, unity:implement-in-app-purchases, unity:new-unity-project
   - built-in commands: /code-review (generic diff bug hunt), /security-review, /init
7. Do NOT edit any SKILL.md or any other file except your output file.

## Output
Write a JSON object to your output file: { "<skill-name>": "<new description>", ... } with exactly your
assigned skills. UTF-8, no comments. Then reply with a short note listing any skill whose body you found
misleading, broken, or overlapping with another skill (one line each) — no other summary.
