---
name: game-feel
description: "Adds juice to a working Unity mechanic: layered feedback (screen shake via a decaying trauma value, hit-stop, DOTween squash/stretch and punch, flash, particles, number pops) scaled by importance tiers stored in ScriptableObject presets, built on AAMonoBehaviour and DOTween. Use when an action works but feels weak, or the user asks for juice, game feel, punchy/satisfying feedback, screen shake, hit stop, freeze frame, squash and stretch, or polish on taps, hits, pickups, merges or wins. Not for the mechanic itself or for UI panel transitions (AAPanel/AAPopup already fade)."
argument-hint: "[event or feature, e.g. 'coin pickup' or 'merge']"
user-invocable: true
---

# Game Feel (Juice)

A mechanic that *works* feels *good* when every action gets a short, layered, slightly
exaggerated response. This skill adds that polish **on top of** an existing mechanic; it
does not implement the mechanic. Code follows this library's conventions:
`AAMonoBehaviour` hooks, DOTween, values in the Inspector or a ScriptableObject
(`no-hardcoding.md`), tweens linked to their GameObject (`aa-base-classes.md`).

## Core principle

One satisfying impact is usually **4–8 tiny responses within ~100 ms**: a sound, a particle
burst, a brief hit-stop, a flash, a punch/squash on the visual, a small screen shake, a
number popping up. Two rules keep it readable:

1. **Exaggerate briefly, then return to rest.** Juice is transient, never a new resting state.
2. **Scale juice to importance.** A tap is not a level clear. Use tiers (small/medium/large).

## Workflow

1. **Find the event.** Juice hangs off discrete events (`OnTap`, `OnHit`, `OnPickup`,
   `OnMerge`, `OnWin`). If the mechanic does not raise one, add a C# event or a
   ScriptableObject event channel first; subscribe in `RegisterEvent`, unsubscribe in
   `UnregisterEvent`.
2. **Pick 2–3 channels** for the event from the menu below; add until it reads, then stop.
3. **Ease everything.** Linear motion looks robotic: `Ease.OutBack` for a pop,
   `Ease.OutQuad`/`OutCubic` to settle, `Ease.InQuad` for a wind-up.
4. **Keep juice off the simulation.** Shake and squash a *visual* child or a camera pivot,
   never the `Rigidbody`/collider root. Hit-stop changes `Time.timeScale`; it never stalls
   gameplay logic.
5. **Put the numbers in a preset.** Create `FeedbackPreset` assets per tier and assign each
   event a tier, so the whole game stays proportional (see `references/feedback-recipes.md`).
6. **Verify in Play Mode.** Trigger the event repeatedly; confirm it fires, returns to rest,
   does not stack into chaos, does not block input, and survives the object being disabled
   or destroyed mid-tween. Report what you observed.

## Patterns

### 1. Screen shake from decaying trauma

Events **add** trauma (0..1); it decays every frame; the offset is `trauma²` × smooth noise,
so light hits barely move and heavy hits punch. Put the component on a **pivot between the
camera rig and the camera**, so follow logic is untouched.

```csharp
public class CameraShaker : AAMonoBehaviour
{
    [SerializeField] private Transform _pivot;                 // parent of the Camera
    [SerializeField, Min(0f)] private float _decayPerSecond = 1.2f;
    [SerializeField] private Vector2 _maxOffset = new(0.3f, 0.2f);
    [SerializeField, Min(0f)] private float _maxRollDegrees = 3f;
    [SerializeField, Min(0f)] private float _frequency = 25f;
    [SerializeField, Range(0f, 1f)] private float _intensitySetting = 1f; // "reduce shake" option

    private float _trauma;

    public void AddTrauma(float amount) => _trauma = Mathf.Clamp01(_trauma + amount);

    private void LateUpdate()
    {
        if (_trauma <= 0f) return;
        _trauma = Mathf.Max(0f, _trauma - _decayPerSecond * Time.unscaledDeltaTime); // keeps shaking during hit-stop
        float shake = _trauma * _trauma * _intensitySetting;
        float t = Time.unscaledTime * _frequency;
        _pivot.localPosition = new Vector3(
            _maxOffset.x * shake * (Mathf.PerlinNoise(t, 0f) * 2f - 1f),
            _maxOffset.y * shake * (Mathf.PerlinNoise(0f, t) * 2f - 1f), 0f);
        _pivot.localRotation = Quaternion.Euler(0f, 0f, _maxRollDegrees * shake * (Mathf.PerlinNoise(t, t) * 2f - 1f));
    }
}
```

With Cinemachine, use a `CinemachineImpulseSource` (`GenerateImpulse(force)`) on the event and
an Impulse Listener on the camera instead of this component.

### 2. Hit-stop (freeze frame)

Drop `Time.timeScale` and restore it with a **real-time** delay. `DOVirtual.DelayedCall`
ignores time scale by default; `WaitForSeconds` or a scaled tween would never finish.

```csharp
public class HitStop : AAMonoBehaviour
{
    [SerializeField, Range(0.01f, 1f)] private float _slowScale = 0.05f;

    private Tween _restore;
    private float _scaleBefore = 1f;

    public void Play(float duration)
    {
        if (duration <= 0f || Time.timeScale == 0f) return;    // paused: do nothing
        if (_restore == null || !_restore.IsActive()) _scaleBefore = Time.timeScale;
        _restore?.Kill();                                       // latest hit-stop wins
        Time.timeScale = _slowScale;
        _restore = DOVirtual.DelayedCall(duration, () => Time.timeScale = _scaleBefore, ignoreTimeScale: true)
            .SetLink(gameObject);
    }

    protected override void OnDisable()
    {
        base.OnDisable();
        if (_restore != null && _restore.IsActive()) { _restore.Kill(); Time.timeScale = _scaleBefore; }
    }
}
```

UI built on `AAPanel`/`AAPopup` fades with `SetUpdate(true)`, so menus keep animating.

### 3. Squash, stretch and punch with DOTween

Animate a **visual child** (`_visual`), not the root that carries physics. Kill with
`complete: true` before restarting so the scale snaps back to its base first.

```csharp
[SerializeField] private Transform _visual;
[SerializeField] private Vector3 _squash = new(1.3f, 0.7f, 1f);
[SerializeField, Min(0f)] private float _squashTime = 0.05f;
[SerializeField, Min(0f)] private float _settleTime = 0.18f;

private Vector3 _baseScale;

protected override void Awake()
{
    base.Awake();
    _baseScale = _visual.localScale;
}

private void PlayPop()
{
    _visual.DOKill(complete: true);
    DOTween.Sequence()
        .Append(_visual.DOScale(Vector3.Scale(_baseScale, _squash), _squashTime).SetEase(Ease.OutQuad))
        .Append(_visual.DOScale(_baseScale, _settleTime).SetEase(Ease.OutBack))   // overshoot, then settle
        .SetTarget(_visual)        // so _visual.DOKill() can stop the whole sequence
        .SetLink(gameObject);
}
```

For a quick bounce use `_visual.DOPunchScale(punch, duration, vibrato, elasticity).SetLink(gameObject)`.

### 4. One bundle per event, scaled by tier

```csharp
[CreateAssetMenu(menuName = "Game/Feedback Preset")]
public class FeedbackPreset : ScriptableObject
{
    [Range(0f, 1f)] public float Trauma;
    [Min(0f)] public float HitStop;
    [Min(0)] public int ParticleCount;
    public AudioClip Sound;
    public bool Flash;
}
```

A `FeedbackPlayer` (an `AAMonoSingleton` service, or a component wired by `[SerializeField]`)
exposes `Play(FeedbackPreset preset, Vector3 position)` and fans out to the shaker, hit-stop,
pooled particles and audio. Game code only raises the event with its preset.

## Pitfalls

- **Shaking the body instead of the camera/visual** desyncs collision and aim.
- **`Random.Range` offset every frame** buzzes like static; use Perlin noise and decaying trauma.
- **Hit-stop with `WaitForSeconds` or a scaled tween** never resumes at low time scale; use
  `DOVirtual.DelayedCall(..., ignoreTimeScale: true)` or `UniTask.Delay(..., DelayType.UnscaledDeltaTime)`.
- **Hit-stop overriding a pause** (timeScale 0) unpauses the game; skip when paused.
- **Tweens without `SetLink`** keep running on destroyed objects (`DOTween.Kill(this)` in
  `AAMonoBehaviour` does not cover tweens on `transform`).
- **Restarting a pop without killing the previous one** drifts the scale away from base.
- **Instantiating particles per hit** causes GC spikes; use the project's pool / `UnityEngine.Pool`.
- **Over-juicing routine actions** causes fatigue and hides real impacts; keep tiers, and ship
  "reduce screen shake" and "reduce flashing" settings.
- **Juice that blocks input** (long freezes, uncancelable animations) hurts responsiveness.

## References

- `references/feedback-recipes.md` — tier table, easing cheat sheet, flash/knockback/number-pop
  recipes, accessibility settings.
- Related: `unity:audio-setup-mixers` (sound layer), `unity:urp-postprocessing` (vignette or
  chromatic punch), `/perf-profile` (cost of particles and tweens).

## Source

Adapted from `skills/disciplines/game-feel` in
[awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
Apache License 2.0 — see `LICENSE` and `NOTICE` in this folder. Changes: Unity-only, code
rewritten for DOTween and `AAMonoBehaviour`, values moved to Inspector/ScriptableObject,
Godot and other-engine material removed.
