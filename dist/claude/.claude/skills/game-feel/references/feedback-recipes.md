# Feedback recipes — depth for `game-feel` (Unity, DOTween)

## 1. Importance tiers

Create one `FeedbackPreset` asset per tier and assign every juicy event to a tier.

| Tier | Trauma | Hit-stop | Particles | Extra | Example events |
|------|:------:|:--------:|:---------:|-------|----------------|
| small | 0.10–0.20 | none | 0–4 | tick SFX, small punch | tap, UI press, coin, footstep |
| medium | 0.30–0.50 | 0.04–0.06 s | 6–12 | flash, squash | hit, land, pickup, merge |
| large | 0.70–1.00 | 0.10–0.15 s | 20–40 | flash + zoom + number pop | crit, boss hit, level clear, death |

Shaker starting points: `_maxOffset` 0.2–0.4 world units (or 8–16 px for a UI-space camera),
roll 2–5°, decay 1.0–1.5 trauma per second.

## 2. Easing cheat sheet (DOTween `Ease`)

| Goal | Ease | Notes |
|------|------|-------|
| Pop in / appear | `OutBack` | overshoots, then settles |
| Lively landing | `OutElastic`, `OutBounce` | sparingly; reads as cartoonish |
| Settle / come to rest | `OutQuad`, `OutCubic` | default for most motion |
| Wind-up before an action | `InQuad`, `InCubic` | slow start, fast finish |
| Smooth A→B (camera, slide) | `InOutSine` | both ends eased |

Set a project default once with `DOTween.defaultEaseType` only if the team agrees; otherwise
call `.SetEase()` on every tween.

## 3. The rest of the menu

- **Flash:** tint for 1–3 frames, then tween back. `SpriteRenderer`: `_sprite.DOColor(flashColor, t).SetLoops(2, LoopType.Yoyo)`.
  Meshes: change a `MaterialPropertyBlock` color instead of `renderer.material` (which
  instantiates a material per object). A true white flash on sprites needs a shader with a
  flash-amount property.
- **Knockback:** one `Rigidbody.AddForce(direction * force, ForceMode.Impulse)` (or `Rigidbody2D`)
  away from the hit normal, clamped, plus a short input lockout. Physics in `FixedUpdate` only.
- **Number pop:** pooled `TextMeshPro` (world) or `TextMeshProUGUI` (overlay) that moves up with
  `DOMoveY(...).SetEase(Ease.OutCubic)` and fades with `DOFade`, with a small random horizontal
  drift so stacked hits fan out. Join both in a `Sequence` and `SetLink` it.
- **Particles:** a one-shot `ParticleSystem.Play()` at the contact point from a pool; never
  `Instantiate`/`Destroy` per hit.
- **Zoom / post punch:** briefly tween the camera's orthographic size or FOV, or a URP Volume
  weight (vignette, chromatic aberration), and return.
- **Anticipation and follow-through:** a tiny wind-up before a big action and a settle after it
  read as weight; author them in the Animator or as a DOTween `Sequence`.
- **Haptics (mobile):** a short vibration on medium/large tiers only, behind a setting.

## 4. Accessibility settings

- **Reduce screen shake:** scale the shaker output (0–100%, default 60–80%).
- **Reduce flashing:** replace white flashes with a static tint (photosensitivity).
- **Reduce motion:** drop roll, zoom punches and large squash.
- **Haptics on/off.**

Store them with the game's other settings and read them in `InitInstance`.
