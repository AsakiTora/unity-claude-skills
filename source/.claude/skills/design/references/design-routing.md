# Design routing details

Use this reference only for ambiguous requests or packages containing multiple deliverables. A specialist owns each output; this router coordinates order and shared inputs without duplicating specialist instructions.

## Ownership

| Deliverable | Owner |
|---|---|
| Brand identity, voice, visual standards, brand audit | `brand` |
| Banner, cover, advertising creative, store/website hero | `banner-design` |
| Presentation, pitch deck, publisher or milestone deck | `slides` |
| HTML/Tailwind/shadcn implementation, web design tokens, CSS variables | `ui-styling` |
| Logo exploration and generation | `design` logo mode |
| Corporate identity collateral and mockups | `design` CIP mode |
| SVG icons and icon sets | `design` icon mode |
| Social post/photo composition | `design` social-photo mode |

For every sibling route, read `../<owner>/SKILL.md` fully from the `design`
skill directory, then follow that skill. Do not assume slash-command invocation.
`ui-ux-pro-max` supplies optional design intelligence: read
`../ui-ux-pro-max/SKILL.md` fully when needed. It can inform an owner but does
not become the artifact owner.

## Unity routing

- Route HUD/menu interaction specifications by reading `../ux-design/SKILL.md` fully and following it.
- Route end-to-end Unity UI production coordination by reading `../team-ui/SKILL.md` fully and following it.
- Keep `ui-styling` for web surfaces and tooling; do not apply its component stack to uGUI or UI Toolkit.
- For game-facing assets, gather target platform, reference resolution, aspect ratio, safe area, render pipeline, compression/import constraints, and current art direction before production.

## Package sequencing

Choose only the stages required by the request:

1. Establish or read brand rules with `brand`.
2. Create or approve a logo with this skill's logo mode when needed.
3. Produce CIP collateral, icons, banners, or social images through their respective owners.
4. Build a deck with `slides` after approved visual assets exist.
5. Verify each artifact against its target platform and Unity import/display context when applicable.

Examples:

- A Steam launch pack may use `brand` → `banner-design` plus this skill's icon mode → `slides` only if a publisher deck is also requested.
- A Unity HUD redesign uses `ux-design` for interaction and structure; use this skill's icon mode only when custom SVG assets are in scope.
- A marketing site uses `brand` → `ui-styling`; `ui-ux-pro-max` may supply targeted design recommendations.
