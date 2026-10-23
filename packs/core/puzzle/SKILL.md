---
name: puzzle
description: "Builds Unity grid puzzle logic as a pure C# board model plus presenter and DOTween view: legal moves, match-3 detect, clear, gravity, seeded refill and cascades returned as event lists, input locked until the view finishes, snapshot or command undo, deadlock reshuffle, plus sokoban, merge and paint-by-number rules. Use when building or fixing a match-3, block pusher, merge board or coloring game, its cascades, undo or solvability. Not for juice, use game-feel; not for tile art, use the unity:tilemap skills."
argument-hint: "[genre or feature, e.g. 'match-3 cascade', 'sokoban undo', 'merge board', 'paint by number']"
user-invocable: true
---

# Puzzle (grid and board games)

The board model, move input, rule resolution, scoring, undo and level data for
discrete-board puzzles, with the correctness rules (single source of truth, deterministic
resolution, exact undo, input lock) that keep them fair. Rendering and juice come from
**Composition**. Conventions: MVP layering (`unity-dev-guide.md`), `AAMonoBehaviour` views,
DOTween with `SetLink`, UniTask, tunables in ScriptableObjects, refs wired in the Inspector.

## When to use

- The game is a **discrete board** the player changes with moves, and the board
  **resolves by rules**: match-3, sokoban/block pusher, sliding tiles, merge board,
  paint-by-number, logic grid.
- Designing or debugging cascades, undo, deadlocks, level progression or solvability.

**Not for:** feedback polish (`game-feel`), tile art and palettes (`unity:tilemap-*`,
`unity:sprite-editor`), HUD and menus (`unity:ui`), physics-driven puzzles (no discrete
board state to resolve).

## Core loop

**Read the board → plan a move → make the move → the board resolves (match, push, fall,
fill, merge, cascade) → see progress → repeat until solved or failed.** The fun is the
planning; the code's job is to resolve each move **instantly and deterministically in the
model**, then present it clearly over time.

## Architecture

| Layer | Type | Owns | Depends on |
|---|---|---|---|
| Board model (domain) | plain C# class, asmdef with `noEngineReferences` | cells, rules, score, moves, seeded `System.Random`, undo snapshots | nothing |
| Presenter | plain C# class | input lock, history, win/lose, calls the view | domain, UniTask |
| View | `AAMonoBehaviour` implementing the view interface (`IMatch3View`) | piece pool, cell→world mapping, one DOTween `Sequence` per move | Unity, DOTween |
| Composition root | `AAMonoBehaviour` | builds model from the level SO, wires presenter, reports results to the project's save system | all of the above |

Input (the project's pointer handlers, `IPointerDownHandler` / drag handlers or its input
wrapper) converts a pointer to a cell and calls the presenter; it never touches the model.

## Workflow

1. **Write the rules as pure C#.** Board as `int[]` (row-major, `0` = empty), moves as
   methods that validate first and return `false` without changing anything when illegal.
2. **Test first** (`superpowers:test-driven-development`): EditMode NUnit tests for each
   rule before any view exists (see **Testing**).
3. **Every mutation appends an event** (`Swapped`, `Matched`, `Fell`, `Spawned`,
   `Shuffled`) to a caller-owned `List<BoardEvent>`; the view replays those events and
   never re-reads a half-updated board.
4. **Presenter locks input** from the move until the view's `Sequence` completes.
5. **View** groups events by (cascade step, kind) into one `Sequence` and adds juice per
   event with `game-feel`.
6. **Level data** in a ScriptableObject (size, piece types, seed, move limit, targets,
   layout); results go to the project's existing save system.
7. **Verify in Play Mode:** spam taps during a cascade (must be ignored), undo mid-level,
   play to a deadlock, finish a level and reload to confirm progress saved. Report what you saw.

## Patterns

### 1. Resolve to stability, emitting events

```csharp
// Match3Board (pure C#). One player move can chain; loop until nothing matches.
private void Resolve(List<BoardEvent> events)
{
    int step = 0;
    int matched;
    while ((matched = FindMatches()) > 0)
    {
        step++;
        Score += matched * _rules.PointsPerPiece * step;  // deeper chains pay more
        ClearMatched(events, step);                       // Matched events
        ApplyGravity(events, step);                       // Fell events
        Refill(events, step);                             // Spawned events, seeded RNG
    }
    LastCascadeDepth = step;
}
```

### 2. Presenter: input locked until the view finishes

```csharp
public async UniTask SwapAsync(Cell a, Cell b, CancellationToken ct)
{
    if (_isBusy) return;
    _isBusy = true;
    try
    {
        Match3Snapshot before = _board.CreateSnapshot();   // cells, score, moves, RNG draws
        _events.Clear();
        if (!_board.TrySwap(a, b, _events))
        {
            await _view.PlayRejectedSwapAsync(a, b, ct);
            return;
        }
        _history.Push(before);
        if (!_board.HasValidMove()) _board.Shuffle(_events);
        await _view.PlayAsync(_events, ct);
    }
    finally
    {
        _isBusy = false;
    }
}
```

### 3. View: one Sequence, grouped by step and kind

```csharp
_sequence = DOTween.Sequence().SetLink(gameObject);
for (int i = 0; i < events.Count; i++)
{
    BoardEvent e = events[i];
    Tween tween = BuildTween(e);        // DOMove / DOScale per event, durations from a config SO
    if (e.Step != groupStep || e.Kind != groupKind) _sequence.Append(tween);
    else _sequence.Join(tween);         // same group plays together
    groupStep = e.Step;
    groupKind = e.Kind;
}
await _sequence.ToUniTask(TweenCancelBehaviour.CompleteWithSequenceCallback, ct);
```

`ToUniTask` needs UniTask's DOTween support (`UNITASK_DOTWEEN_SUPPORT`); otherwise complete
a `UniTaskCompletionSource` from `OnComplete`/`OnKill`. Undo restores a snapshot (including
the RNG position, so replaying a move gives the same refill) and snaps the view with
`Rebuild`. Full board, presenter, view and undo code: `references/board-and-resolution.md`.

## Genre notes

### Match-3
- Initial fill has no runs and at least one valid move. After each move check
  `HasValidMove`; on deadlock shuffle (keep piece counts) until playable, or end the level.
- Special pieces (4-line, L/T, 5) are a layer on top of `FindMatches`; encode them in the id.

### Sokoban and grid logic
- Resolution is a legality check (`TryMove`: wall, box, box-beyond), not a cascade; win
  when every target holds a box.
- Command undo (direction + pushed flag) is compact and exact; undo is essential here.
- Flag dead states (box in a non-target corner); sliding tiles and switches share this shape.

### Merge
- Grid of `(chain, tier)`; drop same chain + same tier below max → target becomes tier + 1,
  source empties. Otherwise move to empty or bounce back.
- Chain definitions (sprites, values, max tier) in a ScriptableObject; generators stop with
  feedback when the board is full.

### Coloring / paint-by-number
- Regions with ids baked from the line art (id map + per-region color, area, bounds).
- Fill = right color on an unfilled region; progress = filled area / total; complete at 100 %.
- Hint = next unfilled region, preferring the selected color; pan/zoom to its bounds.

```csharp
public bool TryFill(int regionId, int colorIndex)
{
    if (_filled[regionId] || _regionColor[regionId] != colorIndex) return false;
    _filled[regionId] = true;
    _filledArea += _regionArea[regionId];          // Progress = (float)_filledArea / _totalArea
    return true;
}
```

## Pitfalls

- **Logic in the view** (reading transforms to decide matches) → state and visuals drift.
  The model is the only truth; the view replays its events.
- **Resolving once** → cascades missed. Loop until stable.
- **Input during resolution** → double moves, corrupted pieces. Lock until the `Sequence`
  completes; on cancel, complete it so pieces land where the model says.
- **Undo that misses state** → score, moves or RNG drift. Snapshot everything; test that a
  replay after undo is identical.
- **Unseeded refill** → no reproducible levels or bug reports. **No deadlock check** → soft-lock.
- **Unsolvable generated levels** → generate-and-verify or reverse-generate in an editor tool.
- **Tweens without `SetLink`**, spawned pieces visible above an unmasked board,
  `Instantiate` per piece instead of `UnityEngine.Pool`.
- **Teaching several mechanics at once** → one new mechanic per level.

## Testing

The board model gets EditMode NUnit tests in `Assets/Tests/EditMode/` (assembly from
`/test-setup`, referencing the domain asmdef; expose internals with `InternalsVisibleTo`).
Cover at least: match detection (row, column, L/T overlap counted once), gravity, cascade
count for a crafted layout, undo restores exactly (and a replay matches), deadlock detection,
and per genre: sokoban push/undo, merge tier rules, coloring progress and completion.
Use `test-helpers` for board factories. Examples in the reference, section 13.

## Composition

- **Juice:** `game-feel` for match pops, landing squash, chain number pops, screen shake tiers.
- **Board art:** `unity:tilemap-palette-create`, `unity:tilemap-ruletile-createfromsegment`,
  `unity:tilemap-ruletile-createempty` (backgrounds, walls); `unity:sprite-editor` (piece sheets).
- **HUD and menus:** `unity:ui`, `unity:ui-ugui` or `unity:ui-uitk`; screens on `AAPanel`, dialogs on `AAPopup`.
- **Tests:** `superpowers:test-driven-development` for the board model; `test-helpers` for factories.
- **Data:** levels in ScriptableObjects; progress through the project's existing save system
  (find its data manager or save service; do not add a second one).

## References

- `references/board-and-resolution.md` — full C# for `Cell`, `BoardEvent`, `PuzzleRandom`,
  `Match3Board` (matches, gravity, refill, deadlock, shuffle), presenter and DOTween view,
  undo strategies, sokoban board with command undo, merge rules, coloring bake/display/model,
  solvable generation, level SO, EditMode test examples.

## Source

Adapted from `skills/genres/puzzle` in
[awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
Apache License 2.0 — see `LICENSE` and `NOTICE` in this folder. Changes: Unity-only,
pseudocode rewritten as C# (pure domain model, presenter, `AAMonoBehaviour` DOTween view),
merge and coloring sections added, Godot and other-engine material removed.
