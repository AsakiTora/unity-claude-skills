T = "template/.claude/"
EDITS = {
    T + "agents/qa-tester.md": [
        ("**Test naming convention**: `[system]_[feature]_test.[ext]`\n**Test function naming**: `test_[scenario]_[expected]`\n\n**Pattern per engine:**\n\n#### Unity (C# / NUnit)\n",
         "**Test file naming**: `[System]Tests.cs` under `Assets/Tests/EditMode/` or `Assets/Tests/PlayMode/`\n**Test method naming**: `[Method]_[Scenario]_[ExpectedResult]`\n\n**Pattern (Unity Test Framework / NUnit):**\n"),
        ("    public void [Scenario]_[Expected]()", "    public void [Method]_[Scenario]_[ExpectedResult]()"),
    ],
    T + "docs/quick-start.md": [
        ("It\norganizes 49 specialized AI agents", "It\norganizes 34 specialized AI agents"),
        ("It includes engine-specialist agents\nfor Godot, Unity, and Unreal — each with dedicated sub-specialists for\nmajor engine subsystems.", "It includes a Unity specialist with\ndedicated sub-specialists for DOTS, shaders, Addressables and UI."),
        (" Use whichever engine set matches your project.", ""),
        ("1. **Set up the engine** — Run `/setup-engine [engine] [version]`\n   (e.g., `/setup-engine godot 4.6`)", "1. **Set up the engine** — Run `/setup-engine unity [version]`\n   (e.g., `/setup-engine unity 6000.0.77f1`)"),
    ],
    T + "docs/hooks-reference/pre-commit-code-quality.md": [
        ("        # For GDScript: gdlint \"$file\" || EXIT_CODE=1\n", ""),
        ("        # For C++: clang-format --dry-run -Werror \"$file\" || EXIT_CODE=1\n", ""),
    ],
    T + "docs/templates/game-concept.md": [
        ("| **Recommended Engine** | [Godot / Unity / Unreal and why — consider scope, team expertise, platform targets] |",
         "| **Engine** | Unity [version] — note render pipeline and any platform-specific constraints |"),
    ],
}
