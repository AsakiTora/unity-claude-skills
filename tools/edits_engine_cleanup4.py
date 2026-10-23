EDITS = {
    "packs/core/unity-code-review/SKILL.md": [
        ("""If an engine is configured, determine which specialist applies to each file and spawn in parallel:

- Primary language files (`.gd`, `.cs`, `.cpp`) → Language/Code Specialist
- Shader files (`.gdshader`, `.hlsl`, shader graph) → Shader Specialist
- UI screen/widget code → UI Specialist
- Cross-cutting or unclear → Primary Specialist

Also spawn the **Primary Specialist** for any file touching engine architecture (scene structure, node hierarchy, lifecycle hooks).""",
         """Determine which Unity specialist applies to each file and spawn in parallel:

- Shader files (`.shader`, `.hlsl`, `.shadergraph`) → `unity-shader-specialist`
- UI code (uGUI, UI Toolkit, `.uxml`, `.uss`) → `unity-ui-specialist`
- Addressables / asset loading code → `unity-addressables-specialist`
- DOTS / ECS code → `unity-dots-specialist`
- Other C# or cross-cutting → `unity-specialist`

Also spawn `unity-specialist` for any file touching engine architecture (scene structure, GameObject hierarchy, MonoBehaviour lifecycle)."""),
    ],
}
