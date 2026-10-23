# Brief: adapt an Apache-2.0 skill from awesome-gamedev-agent-skills into this library

Library: D:\Claude_Skill (Claude Code skills for the user's Unity mobile/casual games).
Original files (unmodified downloads): D:\Claude_Skill\tools\import_src\<skill>.md and
<skill>.<reference>.md. Target folder: D:\Claude_Skill\packs\core\<skill>\ (LICENSE already copied).

Write: SKILL.md, references/<reference>.md (Unity-only rewrite), NOTICE.
Model to follow for structure, tone, attribution and conventions:
D:\Claude_Skill\packs\core\game-feel\ (SKILL.md, NOTICE, references/feedback-recipes.md) — read it first.

Library conventions (read these files before writing code):
- template\.claude\rules\aa-base-classes.md — components inherit AAMonoBehaviour; subscribe in
  RegisterEvent, unsubscribe in UnregisterEvent, cache singletons in InitInstance; base.X() calls.
- template\.claude\rules\no-hardcoding.md, no-defensive-null-checks.md, unity-component-wiring.md,
  no-static-mono-methods.md, singleton-instance-cache.md — tunables in [SerializeField]/ScriptableObject,
  wire refs in the Inspector, no Find*/defensive fallbacks.
- template\.claude\docs\unity-dev-guide.md — AA framework, MVP/pure C# domain layer, zero-GC hot
  paths, UniTask preferred over coroutines, DOTween for tweens (always .SetLink(gameObject)).
- Code style: C# Allman braces, _camelCase private fields, PascalCase methods.

Facts from the user's projects (D:\ProjectUnity\Maintain, read-only — do not modify anything there):
- Unity 6 (6000.0.x), mobile casual games (fidget, antistress minigames, coloring, AR drawing, merge/trade).
- Input: Active Input Handling is mostly "Both" (one project legacy-only). Most used APIs:
  Input.GetMouseButton/Down/Up (≈130 uses), Lean Touch (≈22), EnhancedTouch (≈16), PlayerInput (≈16),
  Mouse.current/Pointer.current, IPointerClick/Down/Up/DragHandler. A default InputSystem_Actions.inputactions exists.
- Animation: DOTween is used far more than Animator (hundreds of tween call sites vs a few dozen
  Animator files). UI uses AAPanel/AAPopup fades.

Rules:
1. Unity-only. Remove Godot/other-engine content and links to skills this library doesn't have.
   Related skills you may reference: game-feel, unity-project-check, perf-profile, test-helpers,
   unity:* plugin skills (unity:ui, unity:ui-ugui, unity:ui-uitk, unity:tilemap-ruletile-createfromsegment,
   unity:tilemap-palette-create, unity:sprite-editor, unity:2d-pixel-perfect, unity:optimize-audio),
   superpowers:test-driven-development.
2. Keep the original's good structure (When to use / when not, workflow, patterns, pitfalls, references)
   and its correct technical content; fix anything wrong for Unity 6.0. Don't invent APIs — if unsure,
   describe the approach instead.
3. Frontmatter: name, description (single line, double-quoted, no inner double quotes, 300–550 chars,
   shape: what it does + 'Use when …' + 'Not for … use …'), argument-hint, user-invocable: true.
4. SKILL.md under ~200 lines; push depth into references/.
5. NOTICE: same format as game-feel/NOTICE, listing the original path and what you changed (date 2026-10-23).
6. End SKILL.md with a '## Source' section like game-feel's.
7. Write only inside your target folder. Do not commit. Finish with a 5-line summary of what you changed
   and anything you were unsure about.
