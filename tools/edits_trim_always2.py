EDITS = {
    "template/.claude/docs/coding-standards.md": [
        ("- All public methods must be unit-testable (dependency injection over singletons)",
         "- Domain and presenter logic must be unit-testable pure C# (inject dependencies); shared managers may use `AAMonoSingleton<T>` as described in the Unity Development Guide"),
    ],
}
