---
name: asset-audit
description: "Read-only audit of game asset folders against the art bible and AGENTS.md naming conventions: naming, texture/audio format and size budgets, data file validity, orphaned (unreferenced) assets and missing referenced files, reported in chat with a COMPLIANT/WARNINGS/NON-COMPLIANT verdict. Use when the user asks to audit assets, check asset naming or budgets, or find unused or missing assets. Not for planned-vs-built content counts, use /content-audit."
argument-hint: "[category|all]"
user-invocable: true
allowed-tools: Read, Glob, Grep
model: sonnet
# Read-only diagnostic skill — no specialist agent delegation needed
---

## Phase 1: Read Standards

Read the art bible or asset standards from the relevant design docs and the AGENTS.md naming conventions.

---

## Phase 2: Scan Asset Directories

Scan the target asset directory using Glob:

- `assets/art/**/*` for art assets
- `assets/audio/**/*` for audio assets
- `assets/vfx/**/*` for VFX assets
- `assets/shaders/**/*` for shaders
- `assets/data/**/*` for data files

---

## Phase 3: Run Compliance Checks

**Naming conventions:**
- Art: `[category]_[name]_[variant]_[size].[ext]`
- Audio: `[category]_[context]_[name]_[variant].[ext]`
- All files must be lowercase with underscores

**File standards:**
- Textures: Power-of-two dimensions, correct format (PNG for UI, compressed for 3D), within size budget
- Audio: Correct sample rate, format (OGG for SFX, OGG/MP3 for music), within duration limits
- Data: Valid JSON/YAML, schema-compliant

**Orphaned assets:** Unity references assets by GUID, not by file name, so a file-name search of code reports false orphans. For each asset:
1. Read its GUID from the `guid:` line of the sibling `[asset].meta` file.
2. Grep for `guid: <GUID>` across serialized files: `*.unity`, `*.prefab`, `*.asset`, `*.mat`, `*.controller`, `*.overrideController`, `*.anim`, `*.spriteatlas`, `*.playable`, `*.mixer`, `*.shadergraph`, `*.uss`, `*.uxml` and other `.meta` files (e.g. sprite atlases or importer references).
3. Treat as referenced (never orphaned) any asset that lives under a `Resources/` or `StreamingAssets/` folder, or that is listed in an Addressables group (grep `Assets/AddressableAssetsData/**/*.asset` for its GUID), since these are loaded by path or address at runtime.
4. Also grep code for the asset's file name or path (e.g. `Resources.Load("...")`, Addressables keys) as a secondary signal.

Flag only assets with no GUID reference and no runtime-load exemption. Note in the report that assets referenced only from scenes not in Build Settings may still be effectively unused.

**Missing assets:** Search code for asset references and verify the files exist.

---

## Phase 4: Output Audit Report

```markdown
# Asset Audit Report -- [Category] -- [Date]

## Summary
- **Total assets scanned**: [N]
- **Naming violations**: [N]
- **Size violations**: [N]
- **Format violations**: [N]
- **Orphaned assets**: [N]
- **Missing assets**: [N]
- **Overall health**: [CLEAN / MINOR ISSUES / NEEDS ATTENTION]

## Naming Violations
| File | Expected Pattern | Issue |
|------|-----------------|-------|

## Size Violations
| File | Budget | Actual | Overage |
|------|--------|--------|---------|

## Format Violations
| File | Expected Format | Actual Format |
|------|----------------|---------------|

## Orphaned Assets (no GUID references found)
| File | Last Modified | Size | Recommendation |
|------|-------------|------|---------------|

## Missing Assets (referenced but not found)
| Reference Location | Expected Path |
|-------------------|---------------|

## Recommendations
[Prioritized list of fixes]

## Verdict: [COMPLIANT / WARNINGS / NON-COMPLIANT]
```

This skill is read-only — it produces a report but does not write files.

---

## Phase 5: Next Steps

- Fix naming violations using the patterns defined in AGENTS.md.
- Delete confirmed orphaned assets after manual review.
- Run `/content-audit` to cross-check asset counts against GDD-specified requirements.
