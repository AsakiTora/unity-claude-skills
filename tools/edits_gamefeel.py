P = "packs/core/game-feel/SKILL.md"
EDITS = {P: [
    ("    [SerializeField, Range(0f, 1f)] private float _slowScale = 0.05f;", "    [SerializeField, Range(0.01f, 1f)] private float _slowScale = 0.05f;"),
    ("        .Append(_visual.DOScale(_baseScale, _settleTime).SetEase(Ease.OutBack))   // overshoot, then settle\n        .SetLink(gameObject);",
     "        .Append(_visual.DOScale(_baseScale, _settleTime).SetEase(Ease.OutBack))   // overshoot, then settle\n        .SetTarget(_visual)        // so _visual.DOKill() can stop the whole sequence\n        .SetLink(gameObject);"),
]}
