EDITS = {
    "packs/core/test-setup/SKILL.md": [
        ("- **Files**: `[system]_[feature]_test.[ext]`\n- **Functions**: `test_[scenario]_[expected]`\n- **Example**: `combat_damage_test.gd` → `test_base_attack_returns_expected_damage()`",
         "- **Files**: `[System]Tests.cs`\n- **Methods**: `[Method]_[Scenario]_[ExpectedResult]`\n- **Example**: `CombatDamageTests.cs` → `BaseAttack_WithNoModifiers_ReturnsExpectedDamage()`"),
    ],
    "packs/preprod/content-audit/SKILL.md": [
        ("- Glob `assets/**/*.tscn`, `assets/**/*.unity`, `assets/**/*.umap`\n- Glob `src/**/*.tscn`, `src/**/*.unity`",
         "- Glob `Assets/**/*.unity`"),
        ("- Glob `assets/data/**/enemies/**`, `assets/data/**/characters/**`\n- Glob `src/**/enemies/**`, `src/**/characters/**`\n- Look for `.json`, `.tres`, `.asset`, `.yaml` data files defining entity stats",
         "- Glob `Assets/**/enemies/**`, `Assets/**/characters/**` (case-insensitive)\n- Look for `.asset` (ScriptableObject), `.json`, `.csv` data files defining entity stats"),
        ("- Glob `assets/data/**/items/**`, `assets/data/**/equipment/**`,\n  `assets/data/**/loot/**`\n- Look for `.json`, `.tres`, `.asset` data files",
         "- Glob `Assets/**/items/**`, `Assets/**/equipment/**`, `Assets/**/loot/**`\n- Look for `.asset`, `.json`, `.csv` data files"),
        ("- Glob `assets/data/**/abilities/**`, `assets/data/**/skills/**`,\n  `assets/data/**/spells/**`\n- Look for `.json`, `.tres`, `.asset` data files",
         "- Glob `Assets/**/abilities/**`, `Assets/**/skills/**`, `Assets/**/spells/**`\n- Look for `.asset`, `.json`, `.csv` data files"),
    ],
    "packs/preprod/story-readiness/SKILL.md": [
        ("(paths containing `assets/`, or file extensions `.png`, `.jpg`, `.svg`,\n  `.wav`, `.ogg`, `.mp3`, `.glb`, `.gltf`, `.tres`, `.tscn`, `.res`).",
         "(paths containing `Assets/`, or file extensions `.png`, `.jpg`, `.psd`,\n  `.wav`, `.ogg`, `.mp3`, `.fbx`, `.glb`, `.prefab`, `.unity`, `.asset`, `.mat`)."),
    ],
    "packs/preprod/story-done/SKILL.md": [
        ("| AC-1: [criterion text] | Assets/Tests/EditMode/test_foo.gd::test_bar | COVERED |",
         "| AC-1: [criterion text] | Assets/Tests/EditMode/FooTests.cs::Bar_WhenX_ReturnsY | COVERED |"),
    ],
    "packs/core/start/SKILL.md": [
        ("Glob for source files in `src/` (`*.gd`, `*.cs`, `*.cpp`, `*.h`, `*.rs`, `*.py`, `*.js`, `*.ts`).",
         "Glob for C# source files under `Assets/` (`Assets/**/*.cs`, excluding `Assets/Plugins/` and third-party packages)."),
    ],
    "packs/maintain/reverse-document/SKILL.md": [
        ("- `src/core/event-system.cpp` → Specific file", "- `Assets/Scripts/Core/EventSystem.cs` → Specific file"),
    ],
}
