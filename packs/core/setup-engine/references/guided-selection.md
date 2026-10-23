# Guided engine selection

Use only for a new or engine-neutral project. First read `design/gdd/game-concept.md` when present and extract genre, scope, platforms, art style, team size, and any prior recommendation. If absent, say: "No game concept found. Consider running `/game-concept` first to discover what you want to build — it will also recommend an engine. Or tell me about your game and I can help you pick."

Ask the user in this order, using the interaction mechanism available in the current environment:

1. Prior experience: Godot, Unity, Unreal Engine 5, Multiple, or None. A specific engine choice becomes the recommendation; confirm it and skip the matrix. Multiple/None continues.
2. Target platform: PC, Mobile, Console, Web, or Multiple. Platform is the strongest filter: mobile and broad multiplatform favor Unity; console favors Unity/Unreal; web favors Godot or Unity; PC leaves all viable.
3. Gather 2D/3D needs, primary input, team size/experience, language preference, and licensing constraints.

- Unity: strongest general fit for this workspace, mobile, mid-scope 3D, multiplatform indie production, C#, console support, and broad ecosystem.
- Godot 4: strongest for 2D, small stylized/contained projects, solo iteration, open-source control, and zero engine royalties; console and large-3D ecosystems need caution.
- Unreal Engine 5: strongest for photorealistic/high-end 3D, mature large worlds, high-end PC/console, and Blueprint; heavier editor and C++ complexity.

Verify current licensing and platform-support claims using official sources.

Do not reduce the decision to an eliminating score. Present a comparison using the user's factors, one primary recommendation, and the best alternative with its switching condition. State exactly: "This is a starting point, not a verdict — you can always migrate engines, and many developers switch between projects."

Confirm with `[Primary] (Recommended)`, `[Alternative]`, `[Third engine]`, `Explore further`, and free text. For Explore further, generate concept-specific multi-select topics covering the primary engine's limitations, alternative tradeoffs, language impact, and at least one relevant risk such as streaming, multiplayer, adaptive audio, or mobile constraints. Answer selected topics before returning to confirmation.
