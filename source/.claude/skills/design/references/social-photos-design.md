# Social image workflow

Create deterministic social-media artwork for game announcements, store campaigns, events, updates, community posts, and other Unity game marketing. Use supplied brand and game assets where possible, preserve their licenses and attribution requirements, and do not publish or upload anything without explicit authorization.

## Inputs

Establish the subject, target platform and placement, required copy, supplied assets, campaign or game identity, desired variants, and delivery format. Ask a concise plain-language question only when a missing choice materially changes the result. Otherwise use documented project conventions and state reasonable assumptions.

If brand guidance is needed, read `../../brand/SKILL.md` fully and follow it. For targeted visual, accessibility, typography, or composition research, read `../../ui-ux-pro-max/SKILL.md` fully and use only verified recommendations relevant to the game's platform and art direction. Neither route authorizes external publishing, package installation, or unrelated project changes.

## Common canvas sizes

Platform specifications can change. Verify current requirements when exact compliance matters; otherwise use the user-provided dimensions or these working defaults.

| Placement | Canvas |
|---|---:|
| Instagram square post | 1080 × 1080 |
| Instagram portrait post | 1080 × 1350 |
| Story, Reel, or TikTok cover | 1080 × 1920 |
| Facebook or LinkedIn landscape post | 1200 × 630 |
| X landscape post | 1200 × 675 |
| YouTube thumbnail | 1280 × 720 |
| Pinterest pin | 1000 × 1500 |

## Workflow

1. Inspect existing brand guidance, approved logos, screenshots, key art, fonts, and prior campaign assets. Do not invent brand rules or reuse assets with unknown rights.
2. Define one clear message and focal point per image. For multiple requested variants, vary art direction intentionally rather than randomly.
3. Create one editable source per concept and target size. HTML/CSS is suitable when the available preview/export path can render it reliably; otherwise use an authorized image or design workflow already available in the runtime.
4. Keep critical copy, logos, character faces, and calls to action inside placement-safe areas. Account for platform overlays on portrait formats and verify readability at thumbnail scale.
5. Export only through an available, authorized capture or image workflow. If exact raster export is unavailable, deliver the editable source and mark the PNG/JPEG output as pending.
6. Visually inspect every exported asset at full size and thumbnail size. Check dimensions, crop, contrast, font/image loading, spelling, branding, compression artifacts, and consistency across variants.
7. Present the artifacts and their dimensions for review. Iterate only on the requested assets; do not publish them.

## Deterministic files

Unless the project already defines another asset convention, write new work beneath:

```text
assets/social/<campaign>/
├── source/
│   └── <concept>-<placement>-<width>x<height>.<editable-extension>
└── export/
    └── <concept>-<placement>-<width>x<height>.<png-or-jpg>
```

Use stable kebab-case names derived from the campaign, concept, placement, and exact canvas size. Never overwrite an existing artifact silently: inspect it first, then create a new variant or obtain authorization to replace it. Keep concept-to-size mapping consistent so reruns produce the same paths and ordering.

## Unity and game-marketing checks

- Prefer captured gameplay, approved key art, and exported UI assets that reflect the actual build.
- Do not imply unimplemented features or use mock gameplay without labeling it.
- Preserve platform-holder, rating, legal, trademark, and store-badge requirements supplied by the project.
- When Unity-rendered screenshots are required, request or use an authorized capture from the correct scene, camera, quality profile, aspect ratio, and build state.
- Keep marketing composition separate from runtime Unity UI implementation. For HUD/menu interaction work, read `../../ux-design/SKILL.md` fully and follow it.

## Delivery record

Report the editable sources, exports, canvas sizes, inputs used, assumptions, and any pending verification. Record licenses or attribution for third-party assets when applicable. External upload, scheduling, advertising spend, or publication always requires explicit user authorization.
