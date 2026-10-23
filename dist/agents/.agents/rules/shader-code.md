---
paths:
  - "Assets/**/*.shader"
  - "Assets/**/*.hlsl"
  - "Assets/**/*.compute"
  - "Assets/**/*.cginc"
---

# Shader Code Standards

All shader files under `Assets/` must follow these standards to maintain
visual quality, performance, and cross-platform compatibility.

## Naming Conventions
- File naming: `[Prefix]_[Category]_[Name]`
  - `SG_Env_Water` (Shader Graph), `S_Env_Water.shader` (hand-written), `M_Env_Water` (material)
- Use descriptive names that indicate the material purpose
- Shader menu path in the `Shader "..."` line follows `Project/[Category]/[Name]`

## Code Quality
- All uniforms/parameters must have descriptive names and appropriate hints
- Group related properties with `[Header]` in the Properties block or Shader Graph categories
- Comment non-obvious calculations (especially math-heavy sections)
- No magic numbers — use named constants or documented uniform values
- Include authorship and purpose comment at the top of each shader file

## Performance Requirements
- Document the target platform and complexity budget for each shader
- Use appropriate precision: `half`/`mediump` on mobile where full precision isn't needed
- Minimize texture samples in fragment shaders
- Avoid dynamic branching in fragment shaders — use `step()`, `mix()`, `smoothstep()`
- No texture reads inside loops
- Two-pass approach for blur effects (horizontal then vertical)

## Cross-Platform
- Test shaders on minimum spec target hardware
- Provide fallback/simplified versions for lower quality tiers
- Document which render pipeline the shader targets (URP / HDRP / Built-in)
- Do not mix shaders from different render pipelines in the same directory

## Variant Management
- Minimize shader variants — each variant is a separate compiled shader
- Document all keywords/variants and their purpose
- Use feature stripping where possible to reduce build size
- Log and monitor total variant count per shader
