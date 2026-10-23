---
name: design
description: Route visual-design requests to the owning skill, while directly handling this package's logo, corporate identity, SVG icon, and social-image workflows. Use for mixed or ambiguous design requests; prefer the specialized skill when the deliverable is already clear.
argument-hint: "[design-type] [context]"
license: MIT
metadata:
  author: claudekit
  version: "2.2.0"
---

# Design Router

Identify the requested deliverable, load only its owning skill or reference, and keep implementation aligned with the current project. In Unity projects, treat game UI assets, HUD visuals, store art, pitch material, and brand work as the primary context; do not assume a web stack.

## Route First

| Request | Owner | Action |
|---|---|---|
| Brand identity, voice, visual rules, asset consistency | `brand` | Read `../brand/SKILL.md` fully, then follow it as the source of truth. |
| Banner, cover, ad creative, website/store hero | `banner-design` | Read `../banner-design/SKILL.md` fully, then follow its workflow and references. |
| Presentation, pitch deck, milestone or publisher deck | `slides` | Read `../slides/SKILL.md` fully, then follow its workflow and references. |
| HTML/Tailwind/shadcn component styling, web design tokens, CSS variables | `ui-styling` | Read `../ui-styling/SKILL.md` fully, then follow it; it is not a Unity UI Toolkit/uGUI workflow. |
| Logo or logo exploration | This skill | Read `references/logo-design.md` and only the relevant logo reference. |
| Corporate identity deliverables and mockups | This skill | Read `references/cip-design.md` and the relevant CIP reference. |
| SVG icon or icon set generation | This skill | Read `references/icon-design.md`. |
| Social post/photo composition and export | This skill | Read `references/social-photos-design.md`. |

For ambiguous or multi-deliverable requests, read `references/design-routing.md`, choose one owner per deliverable, and sequence shared brand decisions before dependent assets.

## Unity Boundary

- Use this router for visual assets and presentation material around a Unity game, not for gameplay architecture or domain design.
- For Unity HUD/menu interaction specifications, read `../ux-design/SKILL.md` fully and follow it; for a full UI production pipeline, read `../team-ui/SKILL.md` fully and follow it. Do not route Unity runtime UI to the web-only implementation guidance in `ui-styling`.
- Existing project art direction, platform constraints, render pipeline, target resolution, safe areas, and asset-import rules override generic defaults.
- UI views display prepared data and emit user intent; visual work must not introduce direct view-to-gameplay-controller dependencies.

## Design Intelligence Boundary

`ui-ux-pro-max` is a separate research and recommendation skill. When that intelligence is needed, read `../ui-ux-pro-max/SKILL.md` fully and follow it. It does not own the final artifact and must not replace the selected specialist's workflow. Apply only recommendations that fit Unity and the project's established art direction.

## Owned Workflows

All script commands use repository-root-relative paths beginning with
`.agents/skills/design/scripts/`. Run them from the repository root with
`python` on Windows; if unavailable, try `py -3`.

- **Logo:** Read `references/logo-design.md`. Load the style, color, or prompt reference only as needed. Scripts are under `.agents/skills/design/scripts/logo/`; generated images use a white background unless the user requests another deliverable format.
- **Corporate identity:** Read `references/cip-design.md`. Use `.agents/skills/design/scripts/cip/` for search, mockup generation, and presentation rendering. Reuse an approved logo when available.
- **Icons:** Read `references/icon-design.md`. Use `.agents/skills/design/scripts/icon/generate.py` for SVG output and validate legibility at every requested Unity import/display size.
- **Social images:** Read `references/social-photos-design.md`. Honor platform dimensions, safe zones, supplied copy, and brand assets; visually inspect every export.

## Shared Rules

- Ask only for missing choices that materially change the artifact.
- Do not invent brand rules, licensing, platform requirements, or Unity asset constraints.
- Use user-supplied and appropriately licensed assets when available.
- Verify dimensions, readability, contrast, crop behavior, and output paths before delivery.
- If generation or export tooling is unavailable, provide the editable source and state which output remains pending.

## Owned Resources

- Logo: `references/logo-design.md`, `references/logo-style-guide.md`, `references/logo-color-psychology.md`, `references/logo-prompt-engineering.md`, `.agents/skills/design/scripts/logo/`
- CIP: `references/cip-design.md`, `references/cip-deliverable-guide.md`, `references/cip-style-guide.md`, `references/cip-prompt-engineering.md`, `.agents/skills/design/scripts/cip/`
- Icons: `references/icon-design.md`, `.agents/skills/design/scripts/icon/`
- Social images: `references/social-photos-design.md`

Banner and slide guidance deliberately remains in the sibling `banner-design` and `slides` skills; do not copy it back into this package.
