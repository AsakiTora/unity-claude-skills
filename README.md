# Claude Skill Library cho Unity

Thư viện trung tâm chứa skill, agent, hook, rule và docs cho coding agent (Claude Code, Codex, Antigravity, Gemini CLI, Cursor…) trong các dự án Unity.
`packs/` và `template/` là nguồn duy nhất; bố cục cho từng agent được sinh ra từ đó.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `packs/core` (38) | Mọi dự án: review code, test, bug, hotfix, perf, setup-engine, điều hướng (`/start`, `/studio-help`) |
| `packs/maintain` (13) | Dự án đã phát hành: patch notes, changelog, release, balance, localize |
| `packs/preprod` (32) | Dự án mới: concept → GDD → kiến trúc → epic/story → sprint → vertical slice |
| `packs/team` (9) | Điều phối nhiều agent (`team-*`) |
| `template/` | `CLAUDE.md` và `.claude/` (34 agent Unity, hooks, rules, docs, `settings.json`) |
| `source/` | Bản gốc copy từ `26.c20-fidget-trading-dumpling`, chỉ để đối chiếu. Không sửa. |
| `dist/claude`, `dist/agents`, `dist/cursor` | Bản dựng sẵn cho từng agent, đủ 4 gói, copy thẳng vào gốc dự án. **Sinh tự động, không sửa tay.** |
| `sync.ps1` | Cài các gói đã chọn vào một dự án, theo từng agent (`-Target`) |
| `build-dist.ps1` | Sinh lại `dist/` |
| `tools/` | Script hỗ trợ chỉ có trên máy (không đưa lên git, xem `.gitignore`) |

## Agent nào dùng thư mục nào

| Agent | `-Target` / thư mục `dist/` | Ghi vào dự án |
|---|---|---|
| Claude Code | `claude` | `CLAUDE.md`, `.claude/` (skills, agents, hooks, rules, docs, `settings.json`) |
| Codex, Antigravity, Gemini CLI, GitHub Copilot | `agents` | `AGENTS.md`, `GEMINI.md`, `.agents/skills`, `.agents/docs`, `.agents/rules` |
| Cursor | `agents` + `cursor` | như trên, thêm `.cursor/rules/*.mdc` (rule tự nạp theo đường dẫn file) |

Khác biệt khi không dùng Claude Code:
- không có hook, `settings.json`, status line và subagent, nên các skill `team-*` kém hiệu quả;
- rule có `paths:` được liệt kê trong `AGENTS.md` để agent tự đọc khi sửa file khớp (Cursor tự nạp qua `.mdc`);
- trong bản `agents`, mọi đường dẫn `.claude/` và `CLAUDE.md` đã được đổi thành `.agents/` và `AGENTS.md`.

## Đưa vào một dự án

Nhanh: copy nội dung `dist/<agent>/` vào gốc dự án Unity (đủ cả 4 gói, không theo dõi cập nhật).

Nên dùng: `sync.ps1` (chọn gói, cập nhật an toàn, giữ file dự án đã sửa).

Chạy thử trước (không ghi gì):

```powershell
.\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain -WhatIf
```

Chạy thật:

```powershell
.\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain
```

Nhiều agent cùng lúc (mặc định chỉ `claude`):

```powershell
.\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain -Target claude,agents,cursor
```

- Chạy lại bất cứ lúc nào để cập nhật. Đổi `-Packs` thì skill của gói bị bỏ sẽ được gỡ khỏi dự án.
- Skill dự án tự thêm (không do script cài) không bao giờ bị đụng tới, kể cả khi trùng tên.
- File template mà dự án đã sửa sẽ được giữ nguyên và báo `WARNING`.
- `-SkipTemplate`: chỉ đồng bộ skill.
- Trạng thái lưu riêng cho từng agent ở `<dự án>\.claude|.agents|.cursor\.library-sync.json`.

Sau lần sync đầu: mở Claude trong dự án, chấp nhận hộp thoại trust, chạy `/setup-engine`.

## Sửa skill

Sửa trực tiếp trong `packs/` hoặc `template/` (không sửa `dist/`), chạy `.\build-dist.ps1` để sinh lại `dist/`, rồi kiểm tra:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File packs\core\skill-test\scripts\Test-SkillTree.ps1 -SkillsRoot <thư mục .claude\skills đã sync>
```

Thư mục `tools/` (không đưa lên git) chứa script hỗ trợ trên máy dựng thư viện, ví dụ `measure_always_loaded.sh` đo lượng rule và docs nạp sẵn mỗi phiên.

## Mã nguồn bên thứ ba

- `packs/core/unity-project-check/scripts/check_unity_project.py` (giữ nguyên), cùng `game-feel`, `game-ui-ux`, `unity-input-system`, `unity-animation`, `puzzle` trong `packs/core/` (đã viết lại cho Unity, DOTween, AAMonoBehaviour) lấy từ [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills), Apache License 2.0. Mỗi thư mục có `LICENSE` và `NOTICE` ghi nguồn và thay đổi; giữ nguyên hai file này khi copy.
- `packs/core/game-ui-design` lấy từ [skills-for-antigravity](https://github.com/omer-metin/skills-for-antigravity) (Ömer Metin), Apache License 2.0: viết lại `SKILL.md` (quy trình, cấu hình uGUI/TextMeshPro, checklist review), giữ `references/patterns.md`, bỏ phần regex cho web. Có `LICENSE` và `NOTICE`.

## Skill dùng chung ở cấp user (không nằm trong thư viện)

- `superpowers`: brainstorming, TDD, debugging, viết plan.
- `unity`: plugin chính thức của Unity (UI, URP, 2D, IAP, multiplayer…).
- `csharp-lsp`: hiểu code C#.
