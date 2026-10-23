# Game Studio Architecture & Agent Collaboration Protocol

This project integrates the **Claude Code Game Studios** multi-agent hierarchy and workflow principles.

## Collaborative Protocol
- **User-Driven Decisions:** Propose options, surface trade-offs, draft changes, and obtain approval before large architectural shifts.
- **Role Awareness:** Maintain domain boundaries (Lead Programmer, Gameplay Specialist, Systems Designer, QA Tester, etc.).
- **Data-Driven & Clean Architecture:** Never hardcode game balance values; decouple UI from gameplay; enforce clean event-driven interfaces.
- **Unity 6 & C# Conventions:** Follow the project's established conventions (AAMonoBehaviour, ScriptableObject Event Channels, UniTask, DOTween).
