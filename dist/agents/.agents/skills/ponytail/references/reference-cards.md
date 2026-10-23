# Reference cards

## Gain

Render this card exactly as a one-shot display:

```text
  ponytail gain                     benchmark median · 5 tasks · 3 models

  Lines of code   no-skill  ████████████████████  100%
                  ponytail  ██▌·················    6–20%   ▼ 80–94%
  Cost            no-skill  ████████████████████  100%
                  ponytail  █████▌··············   23–53%  ▼ 47–77%
  Speed           ponytail  ▸ 3–6× faster

  This repo:  /ponytail debt  (shortcuts you deferred)
              /ponytail audit (what is still cuttable)
```

These are benchmark medians for five everyday tasks across three models, not
measurements of the current repository. Never invent per-repository lines,
cost, token, or speed savings.

## Help

Render a compact table containing these modes:

| Mode | Purpose |
|---|---|
| `lite` | Implement the request and name the simpler alternative. |
| `full` | Use YAGNI, existing code, C# stdlib, Unity native features, then minimum code. |
| `ultra` | Prefer deletion and challenge speculative scope. |
| `review` | Find unnecessary complexity in a diff. |
| `audit` | Rank unnecessary complexity across a repository. |
| `debt` | Inventory deliberate `ponytail:` shortcuts. |
| `gain` | Show the benchmark impact card. |
| `help` | Show this mode reference. |

State that `full` is the default; only `lite`, `full`, and `ultra` persist; and
`stop ponytail`, `ponytail off`, or `normal mode` deactivates it.

### Default-mode configuration

When asked how the default is resolved, report this precedence:

1. `PONYTAIL_DEFAULT_MODE` environment variable.
2. `defaultMode` in `%APPDATA%\ponytail\config.json` on Windows, or
   `~/.config/ponytail/config.json` on other platforms.
3. `full`.

Accepted values are `lite`, `full`, `ultra`, and `off`. Configuration is
optional host integration: inspect and edit it only when the user asks, and do
not claim the current Codex host applies it unless the repository or installed
integration demonstrably reads it.

### Update and more information

This repository-owned Unity/Codex skill is updated through its source-control
workflow. Do not give Claude Code plugin-marketplace commands for it. When the
user asks for upstream documentation or provenance, point to
<https://github.com/DietrichGebert/ponytail>. Keep repository-local behavior and
Unity guardrails authoritative when they differ from upstream.
