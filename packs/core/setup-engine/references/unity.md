# Unity setup

Read only when Unity is selected. Unity is the default for this workspace and an existing Unity project should normally retain it.

## Technology stack

```markdown
- **Engine**: Unity [version]
- **Language**: C#
- **Build System**: Unity Build Pipeline
- **Asset Pipeline**: Unity Asset Import Pipeline + Addressables
```

Naming defaults: PascalCase classes, public members, methods, and class-matching files; `_camelCase` private fields; constants follow the existing PascalCase or UPPER_SNAKE_CASE convention.

Ask whether to set budgets now or leave `[TO BE CONFIGURED]`. If defaults are chosen, use 60 fps, 16.6 ms/frame, and an explicitly labeled engine/platform-appropriate draw-call target; do not invent hardware-sensitive memory limits. Suggest Unity Test Framework/NUnit, but ask before recording it.

## Specialist routing

```markdown
## Engine Specialists
- **Primary**: unity-specialist
- **Language/Code Specialist**: unity-specialist
- **Shader Specialist**: unity-shader-specialist
- **UI Specialist**: unity-ui-specialist
- **Additional Specialists**: unity-dots-specialist, unity-addressables-specialist
- **Routing Notes**: Use primary for architecture/general C#; DOTS for ECS/Jobs/Burst; shader for Shader Graph/HLSL/rendering; UI for UI Toolkit/UGUI; Addressables for loading, catalogs, and asset memory.
```

| File or concern | Specialist |
|---|---|
| `.cs`, `.unity`, `.prefab`, native plugins | unity-specialist |
| `.shader`, `.shadergraph`, `.mat` | unity-shader-specialist |
| `.uxml`, `.uss`, Canvas prefabs | unity-ui-specialist |
| ECS, Jobs, Burst | unity-dots-specialist |
| Addressables | unity-addressables-specialist |

Preserve workspace architecture boundaries: views emit intent and receive prepared data; coordinators depend downward; low-level modules never reach higher-level controllers through singletons, searches, or hidden state.
