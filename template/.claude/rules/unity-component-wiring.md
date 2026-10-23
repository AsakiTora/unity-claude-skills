---
paths:
  - "Assets/**/*.cs"
---

# Unity Component Wiring (Read This Before Writing Mono Code)

## 0. Mental model (Unity is not a service locator)

In Unity, a **Component** lives on a **GameObject**. GameObjects form a **Hierarchy** in a **Scene** (or Prefab).

If object A and object B are both already present in the same scene hierarchy (or the same prefab), the relationship between them is **authoring-time data**. You express that relationship by dragging references into `[SerializeField]` slots in the Inspector. Unity saves those references in the scene/prefab YAML. At runtime they are already filled — you do **not** search for them.

**Wrong instinct:** “I need the overlay camera → call `FindObjectOfType` / `FindFirstObjectByType` / `GameObject.Find` / `Camera.main` / `transform.Find`.”

**Correct instinct:** “That camera already exists in the hierarchy → declare `[SerializeField] private Camera _overlay;` → assign it in the Inspector (or nest it under this object in the scene so the author wires it once).”

Searching the scene at runtime for something that was always there is an anti-pattern. It is slow, brittle, order-dependent, breaks when duplicates exist, and invents code that only exists because the agent refused to use the Inspector.

---

## 1. Hard rule — same hierarchy ⇒ SerializeField

**If a component you need lives in the same scene hierarchy (or same prefab) as the script that uses it, you MUST expose it as `[SerializeField]` and assign it in the Editor.**

Forbidden for same-hierarchy refs (non-exhaustive):

- `FindObjectOfType` / `FindObjectsOfType`
- `FindFirstObjectByType` / `FindAnyObjectByType` / `FindObjectsByType`
- `GameObject.Find` / `GameObject.FindWithTag` / `GameObject.FindGameObjectWithTag`
- `Camera.main` as a substitute for a wired camera ref
- `transform.Find("Some/Path")` to reach siblings/cousins that should be serialized
- Custom “Resolve*” / “Adopt*” / “Discover*” methods whose only job is locating or re-parenting scene objects that could have been authored correctly

Allowed:

- Using the `[SerializeField]` field directly
- Reading a public getter that returns a field that was itself SerializeField-assigned on that sibling component (still: the **link to that sibling** must be SerializeField on the caller)

```csharp
// CORRECT — same scene, wired once in Inspector
public class SomeController : AAMonoBehaviour
{
    [SerializeField] private Camera _baseCamera;
    [SerializeField] private Camera _overlayA;
    [SerializeField] private Camera _overlayB;
}
```

```csharp
// WRONG — inventing runtime discovery for scene objects
protected override void Awake()
{
    if (_partner == null)
        _partner = FindFirstObjectByType<SomePartnerBehaviour>();
    BootstrapHierarchy(); // re-parents / reconfigures what the scene should already define
}
```

---

## 2. Hard rule — GetComponent only on objects YOU instantiate (or on `this`)

`GetComponent` / `TryGetComponent` / `GetComponentInChildren` is for:

1. **`this` GameObject** — components on the same object the script sits on (common, OK), or
2. **Runtime-instantiated objects** — you just `Instantiate(prefab)` and need a component on the new instance.

It is **not** a substitute for SerializeField links to other objects that already exist in the scene.

```csharp
// OK — component on the same GameObject
var anim = GetComponent<Animator>();

// OK — object created at runtime
GameObject go = Instantiate(_itemPrefab);
var item = go.GetComponent<ItemView>();

// WRONG — hunting through the loaded scene for a permanent object
var partner = FindFirstObjectByType<SomePartnerBehaviour>();
var child = partner.GetComponentInChildren<Camera>();
```

`GetComponent` on a **SerializeField-assigned** reference is fine when checking an **optional** sibling component on that same assigned object (e.g. AudioListener may or may not exist). That is not scene search; the object was already wired.

---

## 3. Scene authoring vs runtime logic — do not write code that “fixes” hierarchy

**Authoring (Editor / scene / prefab):**

- Parent overlay cameras under Main Camera if that is the intended hierarchy
- Set URP Base / Overlay render types on the Camera components
- Assign Camera Stack entries on the Base camera’s Universal Additional Camera Data
- Disable AudioListeners you do not want
- Drag every needed reference into SerializeField slots

**Runtime code should only do what must change while the game runs:**

- Enable / disable which overlay is active
- Move / tween a transform pose
- React to game phase events

**Runtime code must NOT exist solely to discover, re-parent, or re-tag permanent scene cameras.**

### Concrete anti-pattern from this project (do not repeat)

Agent explanation that led to bad code:

> “`AdoptOverlays` / `Adopt` attach room + trade overlay cameras into the URP Camera Stack of Main Camera (Base): clear stack, parent overlays under Main Camera, set Overlay, disable camera + AudioListener, add to `cameraStack`. Then `Activate` enables one overlay…”

That description mixes two things:

| Belongs in the **Scene / Prefab** (author once) | Belongs in **runtime code** |
|---|---|
| Parent overlays under Main Camera | `Activate` — enable one overlay, disable the other |
| Base vs Overlay render type | Tween / snap to pose transforms |
| Initial cameraStack contents | Respond to Lobby / Trade / Final |
| Untag Base, disable spare AudioListeners | |

If overlays already live under Main Camera in the hierarchy and are referenced by SerializeField, you do **not** need `Adopt` / `AdoptOverlays` methods whose purpose is only to establish that setup. Writing two functions “just to handle parenting/stack” is inventing architecture for a wiring problem the Inspector already solves.

```csharp
// Runtime: ONLY switch which overlay draws
private void Activate(Camera overlay)
{
    _roomOverlay.enabled = overlay == _roomOverlay;
    _tradeOverlay.enabled = overlay == _tradeOverlay;
}
```

Stack membership, parentage, and render types should already be correct in the scene. If they are not, **fix the scene**, do not paper over it with Awake bootstrap code.

---

## 4. Decision checklist (agent must run this before coding)

Before writing any `Find*`, `Camera.main`, `Adopt*`, `Resolve*`, or `GetComponent` on a foreign scene object, answer:

1. **Does this object already exist in the open scene / prefab hierarchy?**  
   → YES: `[SerializeField]` + Inspector assign. STOP. Do not search.
2. **Is this object spawned at runtime from a prefab/pool?**  
   → YES: `Instantiate` / pool rent, then `GetComponent` on **that instance**.
3. **Is the component on the same GameObject as this script?**  
   → YES: `GetComponent` on `this` is OK (or SerializeField on the same object).
4. **Am I about to write a method whose only job is re-parenting or registering permanent scene objects?**  
   → YES: delete the method; fix hierarchy + SerializeField instead.
5. **Am I about to null-check a SerializeField and then Find a fallback?**  
   → FORBIDDEN (see also `no-defensive-null-checks.md`). Wire the field.

---

## 5. One-sentence summary

**Permanent hierarchy relationships are data (SerializeField + scene). Runtime code changes state. Never use Find-family APIs to reconstruct relationships that the scene already knows.**
