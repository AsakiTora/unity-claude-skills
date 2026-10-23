# Godot and Unreal setup

Read only after the user selects Godot or Unreal.

## Godot

Ask for GDScript, C#, or both before proposing configuration.

```markdown
# GDScript
- **Engine**: Godot [version]
- **Language**: GDScript
- **Build System**: SCons (engine), Godot Export Templates
- **Asset Pipeline**: Godot Import System + custom resource pipeline

# C#
- **Engine**: Godot [version]
- **Language**: C# (.NET 8+, primary), C++ via GDExtension (native plugins only)
- **Build System**: .NET SDK + Godot Export Templates
- **Asset Pipeline**: Godot Import System + custom resource pipeline

# Both
- **Engine**: Godot [version]
- **Language**: GDScript (gameplay/UI), C# (performance-critical systems), C++ via GDExtension (native only)
- **Build System**: .NET SDK + Godot Export Templates
- **Asset Pipeline**: Godot Import System + custom resource pipeline
```

For GDScript, the Language value must be exactly `GDScript`; GDExtension availability does not make C++ a project language. Use snake_case variables/functions/files, past-tense snake_case signals, PascalCase classes/scenes, and UPPER_SNAKE_CASE constants. For C#, use PascalCase public members/methods/files/constants, `_camelCase` private fields, `partial` Godot classes, and PascalCase `EventHandler` signal delegates.

Route `.gd` to `godot-gdscript-specialist` (typing, idioms, signals), `.cs`/`.csproj`/NuGet to `godot-csharp-specialist` (`[Signal]`, `[Export]`, tooling), shaders to `godot-shader-specialist`, native extensions to `godot-gdextension-specialist`, and scenes/UI/cross-language architecture to `godot-specialist` (no separate UI specialist). Mixed projects route per file and prefer signals at language boundaries. Suggest GUT only with approval. Present the selected language, naming, and routing before asking whether to customize or save.

## Unreal Engine

```markdown
- **Engine**: Unreal Engine [version]
- **Language**: C++ (primary), Blueprint (gameplay prototyping)
- **Build System**: Unreal Build Tool (UBT)
- **Asset Pipeline**: Unreal Content Pipeline
```

Use Unreal prefixed PascalCase (`A`, `U`, `F`), PascalCase members/functions, and `b` boolean prefixes. Route `.cpp`, `.h`, `.umap`, general `.uasset`, `.usf`, `.ush`, materials, native plugins/modules, and architecture to `unreal-specialist`; Blueprint graphs to `ue-blueprint-specialist`; UMG/CommonUI to `ue-umg-specialist`; GAS to `ue-gas-specialist`; multiplayer/replication to `ue-replication-specialist`. Suggest Unreal Automation Testing only with approval.
