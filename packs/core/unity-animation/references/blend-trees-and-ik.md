# Blend trees, layers and humanoid IK — depth for `unity-animation` (Unity 6.0)

Every parameter, layer and state name used from code lives in `AnimHashes` (or a sibling
holder such as `AnimLayers`), and every tunable (damp times, IK weights, ray lengths) is a
`[SerializeField]` field. Components inherit `AAMonoBehaviour` and get `_animator` by
`[SerializeField]`, as in SKILL.md pattern 1.

## 1. Blend trees

A Blend Tree blends several clips by one or two `Float` parameters, so continuous motion is
one node instead of many states and transitions.

| Type | Parameters | Use for |
|---|---|---|
| **1D** | one (`Speed`) | idle 0 → walk 2 → run 6 |
| **2D Simple Directional** | two (`MoveX`, `MoveY`) | one clip per direction (forward, back, strafe left/right), no two clips in the same direction |
| **2D Freeform Directional** | two | several clips per direction (walk forward and run forward) |
| **2D Freeform Cartesian** | two | non-directional pairs (speed × turn rate) |
| **Direct** | one weight per child | facial blend shapes, manual mixing |

```csharp
public static class AnimHashes
{
    public static readonly int Speed = Animator.StringToHash("Speed");
    public static readonly int MoveX = Animator.StringToHash("MoveX");
    public static readonly int MoveY = Animator.StringToHash("MoveY");
}

// in the character component
_animator.SetFloat(AnimHashes.MoveX, move.x, _moveDampTime, Time.deltaTime);
_animator.SetFloat(AnimHashes.MoveY, move.y, _moveDampTime, Time.deltaTime);
```

- Damped `SetFloat` must be called **every frame** to converge; calling it once only moves
  a fraction of the way.
- Use **Compute Thresholds → Speed** (or match thresholds to each clip's real root speed)
  so feet do not slide.
- Turn **Automate Thresholds** off before typing custom thresholds; when on it spaces them evenly.
- For 2D sprite characters, a 2D Simple Directional tree with four or eight facing clips and
  `MoveX`/`MoveY` replaces a state per direction. Sprite keys cannot interpolate, so the clip
  with the highest weight shows; snap the inputs to directions rather than damping them.

## 2. Layers and Avatar Masks

Layers let an upper-body action (wave, throw, hold item) play over base locomotion.

- **Weight** 0–1 and **Blending**: `Override` replaces lower layers for the masked bones;
  `Additive` adds the difference from the clip's reference pose on top.
- An **Avatar Mask** (humanoid body parts, or a transform list for generic rigs) restricts
  the layer, so the legs keep walking while the arms act.
- **Sync** a layer to reuse another layer's state machine with different clips (injured walk).

```csharp
public static class AnimLayers
{
    public const string UpperBody = "UpperBody";
}

public class CharacterLayers : AAMonoBehaviour
{
    [SerializeField] private Animator _animator;
    [SerializeField, Min(0f)] private float _layerBlendSpeed = 6f;

    private int _upperBodyLayer;
    private float _targetWeight;

    protected override void Awake()
    {
        base.Awake();
        _upperBodyLayer = _animator.GetLayerIndex(AnimLayers.UpperBody); // own component, safe in Awake
    }

    public void SetHolding(bool holding) => _targetWeight = holding ? 1f : 0f;

    private void Update()
    {
        float weight = Mathf.MoveTowards(_animator.GetLayerWeight(_upperBodyLayer), _targetWeight,
                                         _layerBlendSpeed * Time.deltaTime);
        _animator.SetLayerWeight(_upperBodyLayer, weight);
    }
}
```

Layer weights are not reset by the Animator; fade them back to 0 explicitly. Every extra
layer is evaluated every frame, even at weight 0, so keep the count low on mobile.

## 3. Animator Override Controller

To reuse one state machine for many skins or characters, create an **Animator Override
Controller** that swaps clips but keeps states, transitions and parameters. Assign it as the
`Animator`'s controller in the Inspector, or at runtime via `runtimeAnimatorController` from a
`[SerializeField] AnimatorOverrideController`. All variants share `AnimHashes`.

## 4. Humanoid IK (`OnAnimatorIK`)

IK moves hands, feet and head toward targets **after** the pose is sampled. Requirements:
Humanoid Avatar, **IK Pass** enabled on the layer, and the calls made inside
`OnAnimatorIK` on a component on the same GameObject as the Animator.

```csharp
public class CharacterIK : AAMonoBehaviour
{
    [SerializeField] private Animator _animator;
    [SerializeField] private Transform _lookTarget;
    [SerializeField] private Transform _rightHandTarget;
    [SerializeField, Range(0f, 1f)] private float _lookWeight = 1f;
    [SerializeField, Range(0f, 1f)] private float _handWeight = 1f;

    private bool _ikActive;   // runtime state, toggled by gameplay

    public void SetIKActive(bool active) => _ikActive = active;

    private void OnAnimatorIK(int layerIndex)
    {
        float look = _ikActive ? _lookWeight : 0f;
        float hand = _ikActive ? _handWeight : 0f;

        _animator.SetLookAtWeight(look);
        _animator.SetLookAtPosition(_lookTarget.position);

        _animator.SetIKPositionWeight(AvatarIKGoal.RightHand, hand);
        _animator.SetIKRotationWeight(AvatarIKGoal.RightHand, hand);
        _animator.SetIKPosition(AvatarIKGoal.RightHand, _rightHandTarget.position);
        _animator.SetIKRotation(AvatarIKGoal.RightHand, _rightHandTarget.rotation);
    }
}
```

The targets are required `[SerializeField]` refs (no null checks, per
`no-defensive-null-checks.md`); turn IK off with weight 0. For a smooth release, move the
weight toward 0 over a few frames with `Mathf.MoveTowards` (serialized speed) instead of a hard cut.

`AvatarIKGoal`: `LeftFoot`, `RightFoot`, `LeftHand`, `RightHand`. `SetLookAtWeight` has
overloads for body, head, eyes and clamp weights; the single-argument form covers most cases.

### Foot placement on uneven ground

1. Enable **Foot IK** on the locomotion states.
2. In `OnAnimatorIK`, read each foot with `_animator.GetIKPosition(AvatarIKGoal.LeftFoot)`,
   raycast down from slightly above it with a serialized length and `LayerMask`
   (`Physics.Raycast` with a `RaycastHit` out parameter, no allocation).
3. On a hit, `SetIKPosition` to the hit point plus the foot height and `SetIKRotation` to
   `Quaternion.FromToRotation(Vector3.up, hit.normal) * transform.rotation`; drive the weight
   from a float curve on the clip (a parameter named like the curve) so feet release when lifted.
4. Lower the body (pelvis) by the larger foot offset, or the higher foot leaves the other in the air.

Foot IK is relatively costly; on mobile casual games enable it only for the hero character.

## 5. Gotchas

- IK calls outside `OnAnimatorIK` are ignored; `OnAnimatorIK` runs once per IK-pass layer.
- IK and layer weights persist until you change them; fade to 0 when disengaging.
- Additive layers need the clip's **reference pose** set in its import settings, or the pose drifts.
- A Blend Tree child with **Loop Time** off holds its last frame when the parameter stays on it.
- Generic (non-humanoid) rigs do not support `OnAnimatorIK`; use the Animation Rigging
  package's constraints (Two Bone IK, Multi-Aim) instead.
