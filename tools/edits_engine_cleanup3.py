T = "template/.claude/docs/templates/"
EDITS = {
    T + "architecture-decision-record.md": [
        ("| **Engine** | [e.g. Godot 4.6 / Unity 6 / Unreal Engine 5.4] |", "| **Engine** | [e.g. Unity 6000.0.x] |"),
        ("`docs/engine-reference/godot/modules/physics.md`", "`docs/engine-reference/unity/modules/physics.md`"),
    ],
    T + "architecture-traceability.md": [
        ("- **Engine**: [e.g. Godot 4.6]", "- **Engine**: [e.g. Unity 6000.0.x]"),
    ],
    T + "pitch-document.md": [
        ("**Engine**: [Godot / Unity / Unreal]", "**Engine**: Unity [version]"),
    ],
    T + "technical-design-document.md": [
        ("| **Engine** | [e.g. Godot 4.6 / Unity 6 / Unreal Engine 5.4] |", "| **Engine** | [e.g. Unity 6000.0.x] |"),
        ("e.g. `CharacterBody3D.move_and_slide() (Godot 4.x)`", "e.g. `CharacterController.Move() (Unity 6)`"),
        ("`docs/engine-reference/godot/modules/physics.md`", "`docs/engine-reference/unity/modules/physics.md`"),
    ],
}
