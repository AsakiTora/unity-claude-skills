---
name: unity-animation
description: "Drives Unity 6 Animator Controllers for skeletal and sprite-frame character animation: parameters set from script through a static AnimHashes holder, transitions, blend trees, layers with Avatar Masks, humanoid IK, culling and update modes, and waiting for a state with Animation Events, StateMachineBehaviour or UniTask, on AAMonoBehaviour. Use when the user mentions Animator, Mecanim, state machine, blend tree, .controller, SetTrigger or animation events. Not for UI, prop or one-off motion (use DOTween) or juice tweens (use game-feel)."
argument-hint: "[character or feature, e.g. 'player locomotion' or 'chest open']"
user-invocable: true
---

# Unity Animation (Animator / Mecanim)

Drive character animation with the `Animator` and Animator Controllers: parameters,
transitions, blend trees, layers and humanoid IK. Targets **Unity 6 (6000.0)**. Code follows
this library's conventions: `AAMonoBehaviour` hooks, refs wired by `[SerializeField]`,
fixed ids in a static holder class (`no-hardcoding.md`), UniTask instead of coroutines.

## Pick the tool first

These projects use DOTween far more than the Animator. Choose before you build:

| Motion | Tool | Why |
|---|---|---|
| UI panels, buttons, props, pickups, one-off moves/fades/scales | **DOTween** | Code-driven, no asset, cheap, easy to chain; `AAPanel`/`AAPopup` already fade |
| Hit/tap/merge feedback (punch, squash, shake) | **DOTween via `game-feel`** | `game-feel` owns juice |
| Skeletal characters, sprite-frame (flipbook) animation, anything with states and transitions | **Animator** | Clip blending, state machine, Avatar retargeting, IK |
| Authored multi-object sequences (intro, cutscene, tutorial beat) | **Timeline** (`PlayableDirector`) | Timed tracks for animation, activation, audio, signals |

A prop that only opens, spins or bobs does not need an Animator; an authored clip on a few
props is fine, but with dozens of instances prefer DOTween (see Performance).

## When to use

- Connecting clips into a state machine and driving it from gameplay code.
- Blending locomotion (idle, walk, run) or 8-direction movement with a blend tree.
- Layering an upper-body action over movement with an Avatar Mask; humanoid foot/hand/look IK.
- 2D sprite-frame animation of characters (frame keys on `SpriteRenderer.sprite`).
- Reacting to the end of a clip, or to a frame inside it (footstep, hit frame, spawn VFX).

**Not for:** value tweens (DOTween), juice (`game-feel`), sprite slicing (`unity:sprite-editor`).

## Workflow

1. **Add the `Animator`** to the model root (or the sprite object) and assign a Controller.
   For a humanoid model set the rig to **Humanoid** so it has an Avatar (retargeting, IK).
2. **Define parameters** on the Controller: `Float` (Speed), `Bool` (IsGrounded), `Int`,
   `Trigger` (Jump). Transitions read them as conditions.
3. **Add every parameter and state name you call from code to `AnimHashes`** (one static
   holder, see pattern 1). Never pass strings to `SetX` / `CrossFade`.
4. **Set parameters from script**; let transitions choose states. Use `CrossFade` only for
   explicit interrupts (hit reaction, death).
5. **Blend continuous motion with a Blend Tree**, not a web of discrete states.
6. **Configure the Animator component**: Update Mode, Culling Mode, Apply Root Motion,
   `keepAnimatorStateOnDisable` (see Settings).
7. **React to completion** with an Animation Event, a `StateMachineBehaviour`, or a UniTask
   wait on state info (pattern 3), never a timer guessed from clip length.
8. **Verify in Play Mode** with the Animator window open: watch the active state, the
   transition bar and live parameter values; trigger every path and report what you saw.

## Patterns

### 1. Hashes in a holder, Animator wired by SerializeField

```csharp
public static class AnimHashes
{
    public static readonly int Speed = Animator.StringToHash("Speed");
    public static readonly int IsGrounded = Animator.StringToHash("IsGrounded");
    public static readonly int Jump = Animator.StringToHash("Jump");
    public static readonly int Hit = Animator.StringToHash("Hit");   // state short name
}

public class CharacterAnim : AAMonoBehaviour
{
    [SerializeField] private Animator _animator;
    [SerializeField, Min(0f)] private float _speedDampTime = 0.1f;
    [SerializeField, Min(0f)] private float _hitFadeSeconds = 0.08f;

    protected override void LoadComponents()
    {
        base.LoadComponents();
        _animator = GetComponent<Animator>();   // edit-time fill (Reset); assign in Inspector otherwise
    }

    public void Tick(float planarSpeed, bool grounded)
    {
        _animator.SetFloat(AnimHashes.Speed, planarSpeed, _speedDampTime, Time.deltaTime);
        _animator.SetBool(AnimHashes.IsGrounded, grounded);
    }

    public void PlayJump() => _animator.SetTrigger(AnimHashes.Jump);

    public void PlayHit() => _animator.CrossFadeInFixedTime(AnimHashes.Hit, _hitFadeSeconds);
}
```

`CrossFade` takes a **normalized** duration (fraction of the source state);
`CrossFadeInFixedTime` takes seconds. Both accept a state hash.

### 2. React to a frame or the end of a state (no timers)

- **Animation Event** — key an event on the clip (Animation window or the clip's import
  settings, Events). Unity calls a method by name on components on the **same GameObject as
  the Animator**. Best for a specific frame: footstep, hit frame, release projectile.

  ```csharp
  public event Action AttackHitFrame;              // gameplay subscribes in RegisterEvent

  private void OnAttackHit() => AttackHitFrame?.Invoke();   // name typed in the clip's event
  ```

- **`StateMachineBehaviour`** — add to a state in the Controller; `OnStateEnter` /
  `OnStateExit` fire per state without touching clips. It is a ScriptableObject-like asset
  shared per Controller instance and cannot hold scene refs: forward to a component on the
  Animator's object (`animator.GetComponent<T>()`, cached in a field on first call).

### 3. Await a state with UniTask

`GetCurrentAnimatorStateInfo(0)` called right after `SetTrigger` / `CrossFade` / `Play`
still describes the **previous** state, so its `length` and `normalizedTime` are wrong. The
Animator applies the change on its next update. Wait until the target is current and out of
transition, then until it finishes:

```csharp
public async UniTask PlayAndWaitAsync(int stateHash, CancellationToken ct)
{
    _animator.CrossFadeInFixedTime(stateHash, _hitFadeSeconds);
    await UniTask.WaitUntil(() => IsCurrent(stateHash), cancellationToken: ct);
    await UniTask.WaitUntil(() => _animator.GetCurrentAnimatorStateInfo(0).normalizedTime >= 1f
                                  || !IsCurrent(stateHash), cancellationToken: ct);
}

private bool IsCurrent(int stateHash) =>
    !_animator.IsInTransition(0) && _animator.GetCurrentAnimatorStateInfo(0).shortNameHash == stateHash;
```

Pass `destroyCancellationToken`. The second condition stops waiting if another transition
interrupts the state. For looping states `normalizedTime` keeps growing; wait on an event instead.

### 4. 2D sprite-frame animation

Create clips by dragging sliced sprites into the Animation window (keys on
`SpriteRenderer.sprite`, or `Image.sprite` for UI). Set the sample rate per clip, turn off
**Loop Time** for one-shots, and use transitions **without exit time and with 0 duration**:
sprite frames cannot blend, so any cross-fade just delays the switch. Flip direction with
`SpriteRenderer.flipX` from code, not with mirrored clips.

## Animator settings that bite

- **Update Mode**: `Normal` (scaled time), `Fixed` (physics step; was *Animate Physics*),
  `Unscaled Time` — use it for UI and anything that must animate while `Time.timeScale` is 0
  (pause menu, hit-stop from `game-feel`).
- **Culling Mode**: `Always Animate`, `Cull Update Transforms` (keeps state, skips writing
  transforms off-screen), `Cull Completely` (stops off-screen). Culling uses Renderers under
  the Animator; Animation Events and root motion stop when culled completely.
- **`keepAnimatorStateOnDisable`**: off by default, so `SetActive(false)` then `true` resets
  to the default state and parameters. Turn it on for pooled or toggled objects that must
  resume where they were; leave it off for pooled objects that should start fresh.
- **Apply Root Motion**: root motion *or* scripted movement, never both.
- **Write Defaults**: keep it consistent across all states in a Controller; mixing on and off
  causes properties to stick or snap.

## Performance (mobile)

Each active `Animator` costs evaluation every frame even when idle in a static pose. For
dozens of props, coins or UI items, use DOTween or disable the Animator when idle. For
characters: Culling Mode `Cull Update Transforms`, Optimize Game Objects on the rig import,
few layers, no IK unless needed. Profile with `/perf-profile` (look for `Animators.Update`).

## DOTween and an Animator on the same object

The Animator writes **every property any of its clips animate**, every frame, so a tween on
those properties is overwritten (it appears to do nothing or jitters). Tween a **parent**
transform (wrap the model in a `Visual` pivot), or a property no clip touches; add
`.SetLink(gameObject)` as usual. With Write Defaults on, states that do not animate a property
still write its default, so check every state, not only the current one.

## Pitfalls

- **Trigger fires later unexpectedly** — triggers stay set until a transition consumes them.
  `ResetTrigger` when the moment has passed, or use a `Bool` for sustained conditions.
- **Laggy response** — `Has Exit Time` waits for the clip; uncheck it for jump, hit, sprite flips.
- **Waiting with `WaitForSeconds(info.length)`** right after a state change reads the old
  state; use pattern 2 or 3.
- **Animation Event method not found** — renaming the method breaks the clip silently (only a
  console error at runtime); keep event method names stable and grep clips before renaming.
- **Events skipped** — a transition that leaves before the event time never fires it; put
  completion events slightly before the end or use `OnStateExit`.
- **Upper-body layer overrides legs** — assign an Avatar Mask and choose Override vs Additive.
- **IK does nothing** — needs Humanoid Avatar, IK Pass on the layer, calls inside `OnAnimatorIK`.

## References

- `references/blend-trees-and-ik.md` — blend tree types and thresholds, layers and Avatar
  Masks, humanoid IK and foot placement, Animator Override Controllers.
- Related: `game-feel` (juice tweens), `/perf-profile`, `unity:sprite-editor`,
  `unity:2d-pixel-perfect`, `unity:ui-ugui` (UI motion), `superpowers:test-driven-development`.

## Source

Adapted from `skills/unity/unity-animation` in
[awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
Apache License 2.0 — see `LICENSE` and `NOTICE` in this folder. Changes: retargeted to Unity
6.0, DOTween/Animator/Timeline decision added, code rewritten for `AAMonoBehaviour`, an
`AnimHashes` holder and UniTask, coroutine timing replaced, settings, performance and 2D
sections added, links to skills outside this library removed.
