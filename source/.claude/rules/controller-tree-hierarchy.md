---
paths:
  - "**/*.cs"
---

# Controller Tree Hierarchy

Code is organized as a **tree**: root coordinator → child controllers → leaf components.

Each node may depend on **direct children only** (one level down). It must not reach into grandchildren. Lower nodes must never depend upward on parents or ancestors.

## Rules

1. **One level down only.** A parent controller holds `[SerializeField]` refs to its immediate child controllers/components and delegates to them. It does not call APIs on modules below those children.
2. **No upward dependencies.** Child and leaf modules must not reference, locate, or invoke parent/ancestor controllers (`Find*`, singleton reach-up, serialized parent refs used for orchestration).
3. **Ownership lives at the lowest appropriate node.** Config, side state, and behavior belong on the module that owns them. Parents orchestrate; they do not re-expose or bypass the child that owns the work.
4. **Cross-branch communication goes up then down, or through events.** Sibling subtrees do not reference each other directly. Use a shared ancestor, an event channel, or a narrow interface at the boundary — not a skip-level wire.

## Decision checklist

Before adding a reference or call, ask:

1. **Is the target my direct child?** → OK to `[SerializeField]` + call its public API.
2. **Is the target a grandchild (child of my child)?** → STOP. Call the child; let the child delegate.
3. **Is the target my parent or an ancestor?** → STOP. Use events, callbacks, or data passed in — never pull upward.
4. **Is the target a sibling under another branch?** → STOP. Route through the nearest common ancestor or an event bus.

## Tree shape (generic)

```text
RootController
├── FeatureController
│   ├── SubControllerA
│   │   └── LeafComponent
│   └── SubControllerB
│       └── LeafComponent
└── AnotherFeatureController
    └── ...
```

| Layer | May know | Must not know |
|---|---|---|
| Root | direct child controllers (`FeatureController`, …) | grandchildren (`SubControllerA`, `LeafComponent`) |
| Feature | direct children (`SubControllerA`, `SubControllerB`) | root, sibling features, leaves owned by a sub-controller |
| Sub | its own leaves (`LeafComponent`) | root, feature parent, sibling sub-controllers |
| Leaf | nothing above it for orchestration | any parent or ancestor controller |

```csharp
// CORRECT — parent delegates to direct child only
public void ResetFeature() => _subControllerA.Reset();

// WRONG — parent skips child and touches grandchild
_subControllerA.Leaf.DoWork();

// CORRECT — child owns the leaf; parent calls child API
_subControllerA.PerformWork();

// WRONG — leaf reaches up to ancestor
FeatureController.Instance.ResetFeature();
```

## Wiring

- **Inspector:** parent → direct children only. Child → its own leaves. Never drag a grandchild onto a grandparent’s `[SerializeField]`.
- **Events:** lower modules raise or subscribe at their layer; ancestors react at their layer. Do not subscribe in a leaf to drive a distant ancestor’s workflow without a defined contract.

## One-sentence summary

**Parent knows children; children know their leaves; never skip a level; never look up the tree.**

