# RTK (Rust Token Killer)

A Cursor `preToolUse` hook rewrites `Shell` commands to `rtk <cmd>` globally.
Binary: `%USERPROFILE%\.local\bin\rtk.exe` (must be on PATH).

When calling Shell for verbose tools, prefer the `rtk` prefix if the hook did not already rewrite:

- git status / log / diff / add / commit / push / pull
- ls, tree, find, grep, rg, cat
- test runners and linters RTK knows (dotnet test, cargo test, pytest, etc.)

Do not wrap Unity MCP, `unity-mcp-cli`, or interactive prompts.
Built-in Read / Grep / Glob do not pass through the hook; keep using them.
Disable one command with `RTK_DISABLED=1`.
Check savings with `rtk gain`.
