# Board models and resolution — depth for `puzzle` (Unity, pure C# + DOTween)

Board coordinates are `Cell(x, y)` with `(0, 0)` top-left and `y` growing **down**. Unity
world/`Grid` space has `y` growing up, so only the view flips `y` (section 6). Piece id `0`
means empty; real pieces are `1..PieceTypes`.

## 1. Layering and assemblies

| Folder (adapt to the project) | asmdef | References | Contains |
|---|---|---|---|
| `Scripts/Puzzle/Domain/` | `Puzzle.Domain`, `"noEngineReferences": true` | nothing | `Cell`, `BoardEvent`, `PuzzleRandom`, `Match3Rules`, `Match3Board`, other board models |
| `Scripts/Puzzle/Presentation/` | `Puzzle.Presentation` | Domain, UniTask, DOTween | presenter, `IMatch3View`, view components, level SO |
| `Assets/Tests/EditMode/Puzzle/` | `EditModeTests` (from `/test-setup`) | Domain | NUnit tests |

`noEngineReferences` makes the compiler reject any `UnityEngine` use in the domain, which
keeps the model testable without Play Mode. Give tests access to internals with
`[assembly: System.Runtime.CompilerServices.InternalsVisibleTo("EditModeTests")]` in an
`AssemblyInfo.cs` inside the domain folder.

## 2. Core domain types

```csharp
using System;

namespace Game.Puzzle
{
    public readonly struct Cell : IEquatable<Cell>
    {
        public readonly int X;
        public readonly int Y;

        public Cell(int x, int y)
        {
            X = x;
            Y = y;
        }

        public bool IsAdjacentTo(Cell other) => Math.Abs(X - other.X) + Math.Abs(Y - other.Y) == 1;
        public bool Equals(Cell other) => X == other.X && Y == other.Y;
        public override bool Equals(object obj) => obj is Cell other && Equals(other);
        public override int GetHashCode() => (X * 397) ^ Y;
    }

    public enum BoardEventKind { Swapped, Matched, Fell, Spawned, Shuffled }

    public readonly struct BoardEvent
    {
        public readonly BoardEventKind Kind;
        public readonly Cell From;   // Matched/Shuffled: same as To; Spawned: virtual cell above the board
        public readonly Cell To;
        public readonly int Piece;
        public readonly int Step;    // 0 = the player's swap, 1..n = cascade step

        public BoardEvent(BoardEventKind kind, Cell from, Cell to, int piece, int step)
        {
            Kind = kind;
            From = from;
            To = to;
            Piece = piece;
            Step = step;
        }
    }

    // Seeded System.Random that can be rewound for undo: it counts draws and replays them.
    public sealed class PuzzleRandom
    {
        private readonly int _seed;
        private Random _random;

        public int Draws { get; private set; }

        public PuzzleRandom(int seed)
        {
            _seed = seed;
            _random = new Random(seed);
        }

        public int Next(int maxExclusive)
        {
            Draws++;
            return _random.Next(maxExclusive);
        }

        public void Restore(int draws)
        {
            _random = new Random(_seed);
            for (int i = 0; i < draws; i++)
            {
                _random.Next();   // each Next call consumes one sample of the seeded generator
            }
            Draws = draws;
        }
    }

    public readonly struct Match3Rules
    {
        public readonly int Width;
        public readonly int Height;
        public readonly int PieceTypes;        // >= 3, or the no-match fill below cannot terminate
        public readonly int Seed;
        public readonly int MoveLimit;
        public readonly int PointsPerPiece;
        public readonly int MaxShuffleAttempts;

        public Match3Rules(int width, int height, int pieceTypes, int seed, int moveLimit,
            int pointsPerPiece, int maxShuffleAttempts)
        {
            Width = width;
            Height = height;
            PieceTypes = pieceTypes;
            Seed = seed;
            MoveLimit = moveLimit;
            PointsPerPiece = pointsPerPiece;
            MaxShuffleAttempts = maxShuffleAttempts;
        }
    }
}
```

`PuzzleRandom.Restore` costs one call per draw since the level started, which is negligible
for a puzzle session. If you need a seed that reproduces across runtimes (a server-side daily
puzzle), write a small integer PRNG (xorshift/PCG) whose state is a field you snapshot; the
seeded `System.Random` sequence is only guaranteed for the runtime that produced it.

## 3. Match-3 board model

```csharp
using System;
using System.Collections.Generic;

namespace Game.Puzzle
{
    public sealed class Match3Board
    {
        public const int Empty = 0;
        public const int MinRun = 3;

        private readonly Match3Rules _rules;
        private readonly int[] _cells;
        private readonly bool[] _matched;
        private readonly PuzzleRandom _rng;

        public int Width => _rules.Width;
        public int Height => _rules.Height;
        public int Score { get; private set; }
        public int MovesLeft { get; private set; }
        public int LastCascadeDepth { get; private set; }

        public Match3Board(Match3Rules rules)
        {
            _rules = rules;
            _cells = new int[rules.Width * rules.Height];
            _matched = new bool[_cells.Length];
            _rng = new PuzzleRandom(rules.Seed);
            MovesLeft = rules.MoveLimit;
        }

        public int this[int x, int y] => _cells[y * Width + x];

        // Authored layouts and tests. Row-major, y = 0 is the top row.
        public void Load(int[] cells) => Array.Copy(cells, _cells, _cells.Length);

        public bool TrySwap(Cell a, Cell b, List<BoardEvent> events)
        {
            if (MovesLeft <= 0 || !InBounds(a) || !InBounds(b) || !a.IsAdjacentTo(b)) return false;
            if (!SwapMakesMatch(a, b)) return false;          // illegal move: board unchanged

            Swap(a, b);
            MovesLeft--;
            events.Add(new BoardEvent(BoardEventKind.Swapped, a, b, _cells[Index(b)], 0));
            Resolve(events);
            return true;
        }

        private void Resolve(List<BoardEvent> events)
        {
            int step = 0;
            int matched;
            while ((matched = FindMatches()) > 0)
            {
                step++;
                Score += matched * _rules.PointsPerPiece * step;
                ClearMatched(events, step);
                ApplyGravity(events, step);
                Refill(events, step);
            }
            LastCascadeDepth = step;
        }

        // Marks every cell in a horizontal or vertical run of >= MinRun. Returns the marked count.
        internal int FindMatches()
        {
            Array.Clear(_matched, 0, _matched.Length);
            int count = 0;
            for (int y = 0; y < Height; y++)
            {
                count += MarkRuns(y * Width, 1, Width);       // row: stride 1
            }
            for (int x = 0; x < Width; x++)
            {
                count += MarkRuns(x, Width, Height);          // column: stride Width
            }
            return count;
        }

        internal bool IsMatched(Cell cell) => _matched[Index(cell)];

        private int MarkRuns(int start, int stride, int length)
        {
            int marked = 0;
            int run = 1;
            for (int i = 1; i <= length; i++)
            {
                int previous = _cells[start + (i - 1) * stride];
                bool same = i < length && previous != Empty && _cells[start + i * stride] == previous;
                if (same)
                {
                    run++;
                    continue;
                }
                if (run >= MinRun)
                {
                    for (int k = i - run; k < i; k++)
                    {
                        int index = start + k * stride;
                        if (_matched[index]) continue;        // already counted by the other axis
                        _matched[index] = true;
                        marked++;
                    }
                }
                run = 1;
            }
            return marked;
        }

        private void ClearMatched(List<BoardEvent> events, int step)
        {
            for (int i = 0; i < _cells.Length; i++)
            {
                if (!_matched[i]) continue;
                Cell cell = CellOf(i);
                events.Add(new BoardEvent(BoardEventKind.Matched, cell, cell, _cells[i], step));
                _cells[i] = Empty;
            }
        }

        // Compacts each column downward; empties end up at the top.
        internal void ApplyGravity(List<BoardEvent> events, int step)
        {
            for (int x = 0; x < Width; x++)
            {
                int write = Height - 1;
                for (int y = Height - 1; y >= 0; y--)
                {
                    int piece = this[x, y];
                    if (piece == Empty) continue;
                    if (y != write)
                    {
                        _cells[write * Width + x] = piece;
                        _cells[y * Width + x] = Empty;
                        events.Add(new BoardEvent(BoardEventKind.Fell, new Cell(x, y), new Cell(x, write), piece, step));
                    }
                    write--;
                }
            }
        }

        private void Refill(List<BoardEvent> events, int step)
        {
            for (int x = 0; x < Width; x++)
            {
                int empties = 0;
                while (empties < Height && this[x, empties] == Empty) empties++;
                for (int y = 0; y < empties; y++)
                {
                    int piece = 1 + _rng.Next(_rules.PieceTypes);
                    _cells[y * Width + x] = piece;
                    // Spawn from above the board so new pieces fall in as a stack.
                    events.Add(new BoardEvent(BoardEventKind.Spawned, new Cell(x, y - empties), new Cell(x, y), piece, step));
                }
            }
        }

        private bool InBounds(Cell c) => c.X >= 0 && c.X < Width && c.Y >= 0 && c.Y < Height;
        private int Index(Cell c) => c.Y * Width + c.X;
        private Cell CellOf(int index) => new Cell(index % Width, index / Width);

        private void Swap(Cell a, Cell b)
        {
            int ia = Index(a);
            int ib = Index(b);
            (_cells[ia], _cells[ib]) = (_cells[ib], _cells[ia]);
        }
    }
}
```

Sections 4 and 7 add `SwapMakesMatch`, `HasValidMove`, `Shuffle`, `FillWithoutMatches`,
`CreateSnapshot` and `Restore` to the same class.

**Spawned matches:** refill as written can create free cascades, which `Resolve` scores as
normal. If you do not want free cascades, reject a refill color that would complete a run
(same check as `FillWithoutMatches`), at the cost of slightly more predictable boards.

**Special pieces** (4 in a line → line clear, L/T or 5 → bomb/color bomb) are a layer on top:
in `FindMatches` record run lengths and shapes, keep one cell of a 4+/L/T run as a special
piece instead of clearing it, and add `Activated` events. Encode the special type in the
piece id (for example `color + type * 16`) so the board stays an `int[]`.

## 4. Initial board, deadlock detection, reshuffle

```csharp
// Inside Match3Board.
public void FillWithoutMatches(List<BoardEvent> events)
{
    for (int y = 0; y < Height; y++)
    {
        for (int x = 0; x < Width; x++)
        {
            int piece;
            do
            {
                piece = 1 + _rng.Next(_rules.PieceTypes);
            }
            while ((x >= 2 && this[x - 1, y] == piece && this[x - 2, y] == piece)
                || (y >= 2 && this[x, y - 1] == piece && this[x, y - 2] == piece));
            _cells[y * Width + x] = piece;
        }
    }
    if (!HasValidMove()) Shuffle(events);
}

public bool HasValidMove()
{
    for (int y = 0; y < Height; y++)
    {
        for (int x = 0; x < Width; x++)
        {
            if (x + 1 < Width && SwapMakesMatch(new Cell(x, y), new Cell(x + 1, y))) return true;
            if (y + 1 < Height && SwapMakesMatch(new Cell(x, y), new Cell(x, y + 1))) return true;
        }
    }
    return false;
}

// Only the two touched cells can start a new run, so check lines through them (O(W + H)).
private bool SwapMakesMatch(Cell a, Cell b)
{
    Swap(a, b);
    bool match = HasRunThrough(a) || HasRunThrough(b);
    Swap(a, b);
    return match;
}

private bool HasRunThrough(Cell c)
{
    int piece = this[c.X, c.Y];
    if (piece == Empty) return false;
    return CountFrom(c, -1, 0, piece) + CountFrom(c, 1, 0, piece) + 1 >= MinRun
        || CountFrom(c, 0, -1, piece) + CountFrom(c, 0, 1, piece) + 1 >= MinRun;
}

private int CountFrom(Cell c, int dx, int dy, int piece)
{
    int count = 0;
    int x = c.X + dx;
    int y = c.Y + dy;
    while (x >= 0 && x < Width && y >= 0 && y < Height && this[x, y] == piece)
    {
        count++;
        x += dx;
        y += dy;
    }
    return count;
}

// Keeps piece counts; retries until the board has no matches and at least one move.
public void Shuffle(List<BoardEvent> events)
{
    for (int attempt = 0; attempt < _rules.MaxShuffleAttempts; attempt++)
    {
        for (int i = _cells.Length - 1; i > 0; i--)
        {
            int j = _rng.Next(i + 1);
            (_cells[i], _cells[j]) = (_cells[j], _cells[i]);
        }
        if (FindMatches() == 0 && HasValidMove()) break;
    }
    for (int i = 0; i < _cells.Length; i++)
    {
        Cell cell = CellOf(i);
        events.Add(new BoardEvent(BoardEventKind.Shuffled, cell, cell, _cells[i], 0));
    }
}
```

If every attempt fails (tiny board, few colors), regenerate with `FillWithoutMatches`, or end
the level, per your design. Call `HasValidMove` after every resolved move (the presenter does);
a board with no move is a soft-lock.

## 5. Scoring

`matched * PointsPerPiece * step` is linear in chain depth. For a steeper curve use
`matched * PointsPerPiece * (1 << (step - 1))`, capped. Keep the formula in the domain and the
numbers in `Match3Rules`, filled from the level ScriptableObject (section 10).

## 6. Presenter and view

```csharp
using System.Collections.Generic;
using System.Threading;
using Cysharp.Threading.Tasks;

namespace Game.Puzzle
{
    public interface IMatch3View
    {
        UniTask PlayAsync(IReadOnlyList<BoardEvent> events, CancellationToken ct);
        UniTask PlayRejectedSwapAsync(Cell a, Cell b, CancellationToken ct);
        void Rebuild(Match3Board board);   // snap to state without animation (load, undo); reads only
        void ShowStats(int score, int movesLeft);
    }

    public sealed class Match3Presenter
    {
        private readonly Match3Board _board;
        private readonly IMatch3View _view;
        private readonly List<BoardEvent> _events = new();
        private readonly Stack<Match3Snapshot> _history = new();
        private bool _isBusy;

        public Match3Presenter(Match3Board board, IMatch3View view)
        {
            _board = board;
            _view = view;
        }

        public bool IsBusy => _isBusy;

        public async UniTask SwapAsync(Cell a, Cell b, CancellationToken ct)
        {
            if (_isBusy) return;                       // input locked while the view plays
            _isBusy = true;
            try
            {
                Match3Snapshot before = _board.CreateSnapshot();
                _events.Clear();
                if (!_board.TrySwap(a, b, _events))
                {
                    await _view.PlayRejectedSwapAsync(a, b, ct);
                    return;
                }
                _history.Push(before);
                if (!_board.HasValidMove()) _board.Shuffle(_events);
                await _view.PlayAsync(_events, ct);
                _view.ShowStats(_board.Score, _board.MovesLeft);
                // Win/lose check here: raise an event the composition root handles.
            }
            finally
            {
                _isBusy = false;
            }
        }

        public void Undo()
        {
            if (_isBusy || _history.Count == 0) return;
            _board.Restore(_history.Pop());
            _view.Rebuild(_board);
            _view.ShowStats(_board.Score, _board.MovesLeft);
        }
    }
}
```

The view builds **one** `Sequence` from the event list: the first event of each
(step, kind) group is `Append`ed, the rest of the group `Join`ed, so all clears of a step play
together, then all falls, then all spawns, then the next step.

```csharp
using System.Collections.Generic;
using System.Threading;
using Cysharp.Threading.Tasks;
using DG.Tweening;
using UnityEngine;
using UnityEngine.Pool;

namespace Game.Puzzle
{
    public class Match3View : AAMonoBehaviour, IMatch3View
    {
        [SerializeField] private Grid _grid;
        [SerializeField] private Transform _pieceRoot;
        [SerializeField] private PieceView _piecePrefab;
        [SerializeField] private Match3ViewConfig _config;   // SO: durations, eases, sprite per piece id

        private ObjectPool<PieceView> _pool;
        private PieceView[] _pieces;   // mirrors the board, index y * width + x
        private int _width;
        private int _height;
        private Sequence _sequence;

        protected override void Awake()
        {
            base.Awake();
            _pool = new ObjectPool<PieceView>(
                () => Instantiate(_piecePrefab, _pieceRoot),
                piece => piece.gameObject.SetActive(true),
                piece => piece.gameObject.SetActive(false));
        }

        public async UniTask PlayAsync(IReadOnlyList<BoardEvent> events, CancellationToken ct)
        {
            _sequence = DOTween.Sequence().SetLink(gameObject);
            int groupStep = -1;
            BoardEventKind groupKind = default;
            for (int i = 0; i < events.Count; i++)
            {
                BoardEvent e = events[i];
                Tween tween = BuildTween(e);
                if (e.Step != groupStep || e.Kind != groupKind) _sequence.Append(tween);
                else _sequence.Join(tween);
                groupStep = e.Step;
                groupKind = e.Kind;
            }
            // On cancel, jump to the end and still fire nested callbacks (pool releases, sprite swaps),
            // so pieces snap to their final cells and match the board model.
            await _sequence.ToUniTask(TweenCancelBehaviour.CompleteWithSequenceCallback, ct);
        }

        private Tween BuildTween(BoardEvent e)
        {
            switch (e.Kind)
            {
                case BoardEventKind.Swapped:
                {
                    PieceView a = _pieces[Index(e.From)];
                    PieceView b = _pieces[Index(e.To)];
                    _pieces[Index(e.From)] = b;
                    _pieces[Index(e.To)] = a;
                    return DOTween.Sequence()
                        .Join(a.transform.DOMove(ToWorld(e.To), _config.SwapDuration).SetEase(_config.SwapEase))
                        .Join(b.transform.DOMove(ToWorld(e.From), _config.SwapDuration).SetEase(_config.SwapEase));
                }
                case BoardEventKind.Matched:
                {
                    PieceView piece = _pieces[Index(e.From)];
                    _pieces[Index(e.From)] = null;
                    return piece.transform.DOScale(0f, _config.ClearDuration).SetEase(_config.ClearEase)
                        .OnComplete(() => _pool.Release(piece));
                }
                case BoardEventKind.Fell:
                {
                    PieceView piece = _pieces[Index(e.From)];
                    _pieces[Index(e.From)] = null;
                    _pieces[Index(e.To)] = piece;
                    float duration = _config.FallSecondsPerCell * (e.To.Y - e.From.Y);
                    return piece.transform.DOMove(ToWorld(e.To), duration).SetEase(_config.FallEase);
                }
                case BoardEventKind.Spawned:
                {
                    PieceView piece = _pool.Get();
                    piece.SetSprite(_config.SpriteFor(e.Piece));
                    piece.transform.localScale = Vector3.one;
                    piece.transform.position = ToWorld(e.From);   // above the board, hidden by a mask
                    _pieces[Index(e.To)] = piece;
                    float duration = _config.FallSecondsPerCell * (e.To.Y - e.From.Y);
                    return piece.transform.DOMove(ToWorld(e.To), duration).SetEase(_config.FallEase);
                }
                default: // Shuffled
                {
                    PieceView piece = _pieces[Index(e.To)];
                    Sprite sprite = _config.SpriteFor(e.Piece);
                    return DOTween.Sequence()
                        .Append(piece.transform.DOScale(0f, _config.ShuffleHalfDuration))
                        .AppendCallback(() => piece.SetSprite(sprite))
                        .Append(piece.transform.DOScale(1f, _config.ShuffleHalfDuration));
                }
            }
        }

        // Board y grows down, Grid y grows up.
        private Vector3 ToWorld(Cell c) => _grid.GetCellCenterWorld(new Vector3Int(c.X, _height - 1 - c.Y, 0));
        private int Index(Cell c) => c.Y * _width + c.X;

        // Rebuild, PlayRejectedSwapAsync (swap there and back) and ShowStats omitted.
    }
}
```

Notes:

- `Tween.ToUniTask(...)` needs UniTask's DOTween integration (scripting define
  `UNITASK_DOTWEEN_SUPPORT`). Without it, await a `UniTaskCompletionSource` completed from
  `OnComplete` and `OnKill`, with `.AttachExternalCancellation(ct)`.
- Pass `this.GetCancellationTokenOnDestroy()` from the composition root so a scene unload
  completes the sequence instead of leaving the presenter busy.
- Spawned pieces start above the board: put a `SpriteMask` (world) or `RectMask2D` (UI) over
  the board area. For a uGUI board, replace `Grid` with a cell-size calculation on
  `anchoredPosition` and tween with `DOAnchorPos`.
- Juice per event (pop on Matched, landing squash on Fell, chain-step number pop) is added
  in `BuildTween` using `game-feel` recipes; scale it by `e.Step`.
- The input component converts a pointer position with `_grid.WorldToCell(...)`, flips `y`,
  ignores input while `presenter.IsBusy`, and calls `presenter.SwapAsync(a, b, token).Forget()`.

## 7. Undo strategies

| Strategy | Stores | Pros | Cons |
|----------|--------|------|------|
| Snapshot | full board + counters + RNG draws per move | trivial, exact | memory on big boards |
| Command | the move + inverse data | compact | must implement an inverse per rule |
| Redo stack | popped snapshots/commands | redo support | clear it on every new move |

Snapshot for the match-3 board (inside `Match3Board`):

```csharp
public readonly struct Match3Snapshot
{
    public readonly int[] Cells;
    public readonly int Score;
    public readonly int MovesLeft;
    public readonly int RngDraws;

    public Match3Snapshot(int[] cells, int score, int movesLeft, int rngDraws)
    {
        Cells = cells;
        Score = score;
        MovesLeft = movesLeft;
        RngDraws = rngDraws;
    }
}

public Match3Snapshot CreateSnapshot() => new((int[])_cells.Clone(), Score, MovesLeft, _rng.Draws);

public void Restore(Match3Snapshot snapshot)
{
    Array.Copy(snapshot.Cells, _cells, _cells.Length);
    Score = snapshot.Score;
    MovesLeft = snapshot.MovesLeft;
    _rng.Restore(snapshot.RngDraws);
}
```

One array clone per move is fine (moves are not per frame). Undo must restore **everything**
that affects play: board, score, moves left, RNG position, special-piece and objective
counters. Test it: replaying the same move after undo must produce the identical board.
Cap history depth by design (single-step vs. full) and clear redo on a new move.

## 8. Sokoban / grid logic

Resolution is a legality check, not a cascade. Command undo is natural because each move is
small and invertible.

```csharp
public enum Tile : byte { Floor, Wall, Target }

public readonly struct SokobanMove
{
    public readonly int Dx;
    public readonly int Dy;
    public readonly bool Pushed;

    public SokobanMove(int dx, int dy, bool pushed)
    {
        Dx = dx;
        Dy = dy;
        Pushed = pushed;
    }
}

public sealed class SokobanBoard
{
    private readonly Tile[] _tiles;
    private readonly bool[] _boxes;
    private readonly Stack<SokobanMove> _history = new();
    private readonly int _width;
    private int _boxesOnTargets;
    private readonly int _targetCount;

    public Cell Player { get; private set; }
    public bool IsSolved => _boxesOnTargets == _targetCount;

    // ctor from level data omitted: copies tiles/boxes, counts targets and boxes already on targets.

    public bool TryMove(int dx, int dy)
    {
        var ahead = new Cell(Player.X + dx, Player.Y + dy);
        if (IsWall(ahead)) return false;
        bool pushed = false;
        if (HasBox(ahead))
        {
            var beyond = new Cell(ahead.X + dx, ahead.Y + dy);
            if (IsWall(beyond) || HasBox(beyond)) return false;   // no double push, no push into wall
            MoveBox(ahead, beyond);
            pushed = true;
        }
        Player = ahead;
        _history.Push(new SokobanMove(dx, dy, pushed));
        return true;
    }

    public bool Undo()
    {
        if (_history.Count == 0) return false;
        SokobanMove move = _history.Pop();
        var previous = new Cell(Player.X - move.Dx, Player.Y - move.Dy);
        if (move.Pushed) MoveBox(new Cell(Player.X + move.Dx, Player.Y + move.Dy), Player);
        Player = previous;
        return true;
    }

    private void MoveBox(Cell from, Cell to)
    {
        if (_tiles[Index(from)] == Tile.Target) _boxesOnTargets--;
        if (_tiles[Index(to)] == Tile.Target) _boxesOnTargets++;
        _boxes[Index(from)] = false;
        _boxes[Index(to)] = true;
    }

    // Bounds are guaranteed by a wall border in level data.
    private bool IsWall(Cell c) => _tiles[Index(c)] == Tile.Wall;
    private bool HasBox(Cell c) => _boxes[Index(c)];
    private int Index(Cell c) => c.Y * _width + c.X;
}
```

- Return `PlayerMoved` / `BoxPushed` events like match-3 so the view tweens instead of
  re-reading state; the view tweens with `DOMove` per step and locks input the same way.
- **Dead states:** a box in a non-target corner (two orthogonal walls) can never move again;
  show a restart hint. Precompute "dead floor" cells per level in the editor bake.
- Hold-to-repeat moves should queue at most one pending move, not one per frame.
- Sliding-tile, ice-slide and switch/door puzzles fit the same shape: pure `TryMove`, event
  list, command undo, `IsSolved`.

## 9. Merge (combine equal items into the next tier)

- State: a grid of `MergeItem { Chain, Tier }` (`Chain == 0` is empty). Item definitions
  (sprites, sell value, max tier per chain) live in a `MergeChainData` ScriptableObject; the
  domain only sees ids and a `maxTier[]` array.
- Drop rules (pure C#): same chain + same tier + below max → target becomes `Tier + 1`, source
  empties (`Merged` event); drop on empty → move; otherwise swap or bounce back (your design).
- Generators spawn tier-0 items into the nearest empty cell; when the board is full,
  disable the generator and show feedback instead of failing silently.
- Merge-3/merge-5 variants (three or more equal items connected): flood-fill the connected
  group on drop; 5 gives a bonus item.
- The view drags a visual with the pointer, then on drop calls the presenter; snap back with
  a short DOTween move on reject. Merge pop and new-tier reveal are `game-feel` medium tier.
- Board and inventory state persist through the project's existing save system; serialize
  `(chain, tier)` per cell, never prefab references.

## 10. Coloring / paint-by-number

- **Level bake (editor):** from the line art, produce a region-id map (every pixel holds a
  region id) and per region: expected palette index, pixel area, bounding box, label position.
  Store it in the level ScriptableObject (ids as an `int[]`/`ushort[]` or a point-filtered,
  uncompressed, non-sRGB texture with mipmaps off).
- **Tap → region:** screen → world → UV of the drawing → id from the CPU-side id array (avoid
  `GetPixel` on a texture every tap; read it once at load or keep the baked array).
- **Display:** a shader samples the id map and a small state texture (one texel per region,
  holding the fill color or "unfilled"); a fill updates one texel with `SetPixel` + `Apply()`
  on that small texture only. Animate the fill (radial reveal from the tap point) with a
  DOTween-driven material property.
- **Model** (pure C#):

```csharp
public sealed class ColoringModel
{
    private readonly int[] _regionColor;   // expected palette index per region
    private readonly int[] _regionArea;    // pixels, from the bake
    private readonly bool[] _filled;
    private readonly int _totalArea;
    private int _filledArea;

    public ColoringModel(int[] regionColor, int[] regionArea)
    {
        _regionColor = regionColor;
        _regionArea = regionArea;
        _filled = new bool[regionColor.Length];
        for (int i = 0; i < regionArea.Length; i++) _totalArea += regionArea[i];
    }

    public float Progress => (float)_filledArea / _totalArea;
    public bool IsComplete => _filledArea == _totalArea;

    public bool TryFill(int regionId, int colorIndex)
    {
        if (_filled[regionId] || _regionColor[regionId] != colorIndex) return false;  // wrong color or done
        _filled[regionId] = true;
        _filledArea += _regionArea[regionId];
        return true;
    }

    // Hint = next unfilled region, preferring the selected color. -1 when complete.
    public int NextHint(int selectedColor)
    {
        int fallback = -1;
        for (int i = 0; i < _filled.Length; i++)
        {
            if (_filled[i]) continue;
            if (_regionColor[i] == selectedColor) return i;
            if (fallback < 0) fallback = i;
        }
        return fallback;
    }

    public bool IsFilled(int regionId) => _filled[regionId];
    public void Load(bool[] filled) { /* restore from save; recompute _filledArea */ }
}
```

- Progress by area feels fairer than by region count (tiny regions count less); pick one and
  keep it consistent with what the UI shows. Per-color progress ("12/40 for color 3") is the
  same loop filtered by color; mark a palette swatch done when its count reaches zero.
- The hint pans/zooms the camera to the region bounding box and pulses it; tiny regions may
  need a magnifier or a minimum tap radius.
- Free-color mode (any color anywhere) drops the `_regionColor` check and completes when
  every region is filled.
- Save the filled bitset per level through the project's existing save system after each fill
  (debounced), and the completion flag on finish.

## 11. Logic puzzles and solvable generation

For logic grids (nonograms, flow, circuits) the resolution is **validity + win check** after
each move: a pure total function `Evaluate(board) → Solved | Unsolved | Invalid`. Undo and a
clear display of the current constraints matter more than animation.

Generated levels must be solvable:

- **Generate-and-verify:** produce a candidate, run a solver (BFS/A* over board states with a
  state hash for push/slide puzzles; `HasValidMove` for match-3), keep it only if solvable
  within the move budget. Run it in an editor tool, not at runtime on device.
- **Reverse generation:** start solved and apply random legal inverse moves (pulls for
  sokoban, slides for sliding tiles); the scramble is solvable by construction.
- Store the seed and intended difficulty in the level asset so a bad level can be reproduced.

## 12. Level data and progress

```csharp
[CreateAssetMenu(menuName = "Game/Puzzle/Match3 Level")]
public class Match3LevelData : ScriptableObject
{
    [Min(3)] public int Width = 8;
    [Min(3)] public int Height = 8;
    [Range(3, 8)] public int PieceTypes = 5;
    public int Seed;
    [Min(1)] public int MoveLimit = 20;
    [Min(1)] public int PointsPerPiece = 10;
    [Min(1)] public int MaxShuffleAttempts = 50;
    public int TargetScore;
    public int[] Layout;   // optional authored start (row-major); empty = FillWithoutMatches

    public Match3Rules ToRules() =>
        new(Width, Height, PieceTypes, Seed, MoveLimit, PointsPerPiece, MaxShuffleAttempts);
}
```

- The SO is read-only data; never write runtime state into it.
- A composition-root `AAMonoBehaviour` holds `[SerializeField]` refs to the level SO, the view
  and the input component, builds `Match3Board` + `Match3Presenter` in `InitInstance`, and on
  level end hands the result (level id, score, stars) to the project's existing save/data
  manager. Look up how the project saves (search for its data manager or save service) and
  call it; do not add a parallel save system.

## 13. EditMode tests

Location `Assets/Tests/EditMode/Puzzle/`, assembly `EditModeTests` referencing `Puzzle.Domain`.

```csharp
using System.Collections.Generic;
using Game.Puzzle;
using NUnit.Framework;

public class Match3BoardTests
{
    private readonly List<BoardEvent> _events = new();

    private static Match3Board CreateBoard(int width, int height, int[] cells)
    {
        var board = new Match3Board(new Match3Rules(width, height, pieceTypes: 4, seed: 1,
            moveLimit: 10, pointsPerPiece: 10, maxShuffleAttempts: 50));
        board.Load(cells);
        return board;
    }

    [Test]
    public void FindMatches_HorizontalRunOfThree_MarksThreeCells()
    {
        var board = CreateBoard(4, 1, new[] { 1, 1, 1, 2 });
        Assert.AreEqual(3, board.FindMatches());
        Assert.IsFalse(board.IsMatched(new Cell(3, 0)));
    }

    [Test]
    public void ApplyGravity_CompactsColumnDownward()
    {
        var board = CreateBoard(1, 3, new[] { 2, 0, 0 });
        board.ApplyGravity(_events, 1);
        Assert.AreEqual(0, board[0, 0]);
        Assert.AreEqual(2, board[0, 2]);
        Assert.AreEqual(BoardEventKind.Fell, _events[0].Kind);
    }

    [Test]
    public void TrySwap_DropIntoRow_CascadesAtLeastTwice()
    {
        var board = CreateBoard(3, 4, new[]
        {
            2, 4, 3,
            3, 1, 2,
            2, 1, 3,
            1, 4, 4,
        });
        Assert.IsTrue(board.TrySwap(new Cell(0, 3), new Cell(1, 3), _events));
        Assert.GreaterOrEqual(board.LastCascadeDepth, 2);   // column clear drops 4 into a 4-4-4 row
    }

    [Test]
    public void Restore_AfterSwap_ReplaysIdentically()
    {
        var board = CreateBoard(3, 4, new[] { 2, 4, 3, 3, 1, 2, 2, 1, 3, 1, 4, 4 });
        Match3Snapshot before = board.CreateSnapshot();
        board.TrySwap(new Cell(0, 3), new Cell(1, 3), _events);
        int[] after = board.CreateSnapshot().Cells;

        board.Restore(before);
        CollectionAssert.AreEqual(before.Cells, board.CreateSnapshot().Cells);
        Assert.AreEqual(before.Score, board.Score);
        Assert.AreEqual(before.MovesLeft, board.MovesLeft);

        board.TrySwap(new Cell(0, 3), new Cell(1, 3), _events);
        CollectionAssert.AreEqual(after, board.CreateSnapshot().Cells);   // RNG restored too
    }

    [Test]
    public void HasValidMove_DiagonalPattern_IsDeadlocked()
    {
        var cells = new int[16];
        for (int y = 0; y < 4; y++)
        {
            for (int x = 0; x < 4; x++) cells[y * 4 + x] = (x + 2 * y) % 4 + 1;
        }
        Assert.IsFalse(CreateBoard(4, 4, cells).HasValidMove());
    }
}
```

Also worth a test each: an illegal swap leaves the board and `MovesLeft` unchanged;
`FillWithoutMatches` yields `FindMatches() == 0` and `HasValidMove()` for many seeds;
`Shuffle` preserves piece counts; sokoban `Undo` after a push restores box and player;
`ColoringModel` rejects the wrong color and reaches `IsComplete` exactly at 100 %.
