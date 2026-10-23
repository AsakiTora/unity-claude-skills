# Claude Skill Library cho Unity

Thư viện trung tâm chứa skill, agent, hook, rule và docs dành cho Claude Code trong các dự án Unity.
Dự án chỉ nhận đúng các gói mình cần, qua `sync.ps1`.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `packs/core` (36) | Mọi dự án: review code, test, bug, hotfix, perf, setup-engine, điều hướng (`/start`, `/studio-help`) |
| `packs/maintain` (13) | Dự án đã phát hành: patch notes, changelog, release, balance, localize |
| `packs/preprod` (32) | Dự án mới: concept → GDD → kiến trúc → epic/story → sprint → vertical slice |
| `packs/team` (9) | Điều phối nhiều agent (`team-*`) |
| `template/` | `CLAUDE.md` và `.claude/` (34 agent Unity, hooks, rules, docs, `settings.json`) |
| `source/` | Bản gốc copy từ `26.c20-fidget-trading-dumpling`, chỉ để đối chiếu. Không sửa. |
| `tools/` | Script hỗ trợ chỉ có trên máy (không đưa lên git, xem `.gitignore`) |

## Đưa vào một dự án

Chạy thử trước (không ghi gì):

```powershell
.\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain -WhatIf
```

Chạy thật:

```powershell
.\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain
```

- Chạy lại bất cứ lúc nào để cập nhật. Đổi `-Packs` thì skill của gói bị bỏ sẽ được gỡ khỏi dự án.
- Skill dự án tự thêm (không do script cài) không bao giờ bị đụng tới, kể cả khi trùng tên.
- File template mà dự án đã sửa sẽ được giữ nguyên và báo `WARNING`.
- `-SkipTemplate`: chỉ đồng bộ skill.
- Trạng thái lưu ở `<dự án>\.claude\.library-sync.json`.

Sau lần sync đầu: mở Claude trong dự án, chấp nhận hộp thoại trust, chạy `/setup-engine`.

## Sửa skill

Sửa trực tiếp trong `packs/` hoặc `template/`, rồi kiểm tra:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File packs\core\skill-test\scripts\Test-SkillTree.ps1 -SkillsRoot <thư mục .claude\skills đã sync>
```

Thư mục `tools/` (không đưa lên git) chứa script hỗ trợ trên máy dựng thư viện, ví dụ `measure_always_loaded.sh` đo lượng rule và docs nạp sẵn mỗi phiên.

## Mã nguồn bên thứ ba

- `packs/core/unity-project-check/scripts/check_unity_project.py` (giữ nguyên), cùng `game-feel`, `unity-input-system`, `unity-animation`, `puzzle` trong `packs/core/` (đã viết lại cho Unity, DOTween, AAMonoBehaviour) lấy từ [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills), Apache License 2.0. Mỗi thư mục có `LICENSE` và `NOTICE` ghi nguồn và thay đổi; giữ nguyên hai file này khi copy.

## Skill dùng chung ở cấp user (không nằm trong thư viện)

- `superpowers`: brainstorming, TDD, debugging, viết plan.
- `unity`: plugin chính thức của Unity (UI, URP, 2D, IAP, multiplayer…).
- `csharp-lsp`: hiểu code C#.
