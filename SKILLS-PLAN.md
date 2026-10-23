# Phương án tổ chức lại skill cho các dự án Unity

Nguồn khảo sát: `D:\ProjectUnity\Maintain\26.c20-fidget-trading-dumpling\.claude` (105 skill, 49 agent).
Ngày: 2026-10-23.

## 1. Hiện trạng

- Mỗi dự án tự giữ một bản copy riêng của bộ skill, và các bản đã lệch nhau:
  - `27.c09-ar-drawing` có 72 skill.
  - `fidget-trading-dumpling` có 105 skill (có thêm `create-rule`).
  - `DataSaveSystem` có ~104 skill.
- Hai dự án `DataSaveSystem` và `26.c16-dumpling-trade` vẫn còn `settings.json` lỗi JSON. Hook và quy tắc deny ở hai dự án này đang tắt.
- Bộ skill trộn từ 3 nguồn có cách làm việc khác nhau:
  - **Claude Code Game Studios (CCGS)**, khoảng 70 skill: quy trình studio theo chuỗi GDD → ADR → epic → story → sprint.
  - **mattpocock/skills**, khoảng 25 skill: quy trình dựa trên issue tracker, kiểu TypeScript/web.
  - **ui-ux-pro-max**, 6 skill: thiết kế web và marketing.
- Ở cấp user đã có thêm `superpowers` (15 skill) và `unity` (31 skill) dùng chung cho mọi dự án.

## 2. Hướng đề xuất: một thư viện trung tâm, chia theo gói

Dùng `D:\Claude_Skill` làm **nguồn duy nhất**. Skill được chia thành các gói. Một script đồng bộ sẽ copy đúng những gói mà từng dự án cần vào `.claude/skills` của dự án đó.

```
D:\Claude_Skill\
  packs\
    core\          mọi dự án Unity
    maintain\      dự án đã phát hành / đang vận hành (thư mục Maintain)
    preprod\       dự án mới: concept → GDD → kiến trúc → vertical slice
    team\          điều phối nhiều agent (team-*)
  source\          bản copy gốc, giữ nguyên để đối chiếu
  agents\          agent dùng chung (đã bỏ Godot/Unreal)
  hooks\  docs\  rules\  settings.json   template chung
  sync.ps1         copy các gói đã chọn vào một dự án (chỉ khi bạn chỉ định)
```

Lợi ích:
- Sửa skill một lần là áp dụng cho mọi dự án.
- Dự án Maintain không phải mang theo khoảng 30 skill tiền sản xuất không dùng tới.
- Danh sách skill ngắn hơn, nên Claude gọi đúng skill dễ hơn.

## 3. Phân loại từng skill

### Bỏ: không hợp Unity (8 skill)

| Skill | Lý do |
|---|---|
| `ui-styling`, `ui-ux-pro-max` | Dành cho web (shadcn, Tailwind, React), nặng ~10MB. UI Unity đã có `unity:ui`, `unity:ui-ugui`, `unity:ui-uitk`. |
| `slides`, `banner-design`, `brand`, `design` | Làm slide HTML, banner, logo, nhận diện thương hiệu. Nếu cần làm ảnh store hoặc ads, chỉ giữ lại `banner-design` trong gói tuỳ chọn. |
| `create-rule` | Viết rule cho Cursor (`.cursor/rules`), không phải Claude. |
| `wizard` | Tạo hướng dẫn Bash tương tác, ít dùng trong dự án Unity. |

### Gộp hoặc đổi tên: trùng lặp

| Hiện có | Trùng với | Đề xuất |
|---|---|---|
| `tdd` | `superpowers:test-driven-development` | Bỏ `tdd`. Ghi lệnh chạy Unity Test Framework vào `CLAUDE.md`. |
| `diagnosing-bugs` | `superpowers:systematic-debugging` | Bỏ `diagnosing-bugs`, dùng bản của Superpowers. |
| `grill-me`, `grilling`, `grill-with-docs` | Ba skill gần như giống nhau | Chỉ giữ `grill-with-docs`. |
| `help`, `ask-matt`, `start`, `project-stage-detect` | Cả bốn đều làm việc "chỉ đường"; `help` còn trùng lệnh `/help` có sẵn | Gộp thành một skill `studio-start`: phát hiện giai đoạn dự án rồi gợi ý bước tiếp theo. |
| `code-review` | Trùng lệnh `/code-review` có sẵn | Đổi tên thành `unity-code-review`. |
| `brainstorm` | Dễ nhầm với `superpowers:brainstorming` | Đổi tên thành `game-concept`. Skill này dùng cho ý tưởng game, còn của Superpowers dùng cho thiết kế tính năng. |
| `implement` | `dev-story` và `superpowers:executing-plans` | Bỏ `implement`. |
| `localize` | `unity:localization` | Giữ cả hai nhưng sửa mô tả: `unity:localization` lo cài đặt package; `localize` lo quy trình (quét chuỗi, brief cho dịch giả, kiểm tra). |
| `prototype` | Lock ghi nguồn Matt nhưng nội dung là của CCGS, dài 568 dòng | Tách phần tham chiếu ra file riêng, đưa bản chính xuống dưới 500 dòng. |

### Gói `core` (mọi dự án, 27 skill)

`unity-code-review`, `bug-report`, `hotfix`, `perf-profile`, `tech-debt`, `security-audit`,
`smoke-check`, `regression-suite`, `test-setup`, `test-helpers`, `test-flakiness`, `test-evidence-review`,
`asset-audit`, `ponytail`, `codebase-design`, `improve-codebase-architecture`, `domain-modeling`,
`resolving-merge-conflicts`, `handoff`, `studio-start`, `setup-engine`, `skill-test`, `skill-improve`,
`writing-for-agents`, `grill-with-docs`, `research`, `python-pipeline`

### Gói `maintain` (dự án trong thư mục Maintain, 13 skill)

`bug-triage`, `changelog`, `patch-notes`, `release-checklist`, `launch-checklist`, `day-one-patch`,
`balance-check`, `localize`, `playtest-report`, `soak-test`, `quick-design`, `reverse-document`, `adopt`

### Gói `preprod` (dự án mới, 32 skill)

`game-concept`, `prototype`, `art-bible`, `asset-spec`, `map-systems`, `design-system`, `design-review`,
`review-all-gdds`, `consistency-check`, `content-audit`, `propagate-design-change`, `architecture-decision`,
`architecture-review`, `create-architecture`, `create-control-manifest`, `create-epics`, `create-stories`,
`story-readiness`, `dev-story`, `story-done`, `vertical-slice`, `gate-check`, `sprint-plan`, `sprint-status`,
`scope-check`, `estimate`, `milestone-review`, `retrospective`, `qa-plan`, `ux-design`, `ux-review`, `onboard`

### Gói `team` (tuỳ chọn)

`team-audio`, `team-combat`, `team-level`, `team-live-ops`, `team-narrative`, `team-polish`, `team-qa`, `team-release`, `team-ui`

### Bỏ: gói `tracker` (không dùng issue tracker, 8 skill)

`setup-matt-pocock-skills`, `to-spec`, `to-tickets`, `to-questionnaire`, `triage`, `wayfinder`, `teach`, `wait-what`

### Agent

- Bỏ 15 agent dành cho Godot và Unreal: `godot-*`, `ue-*`, `unreal-specialist`.
- Giữ 34 agent còn lại.

## 4. Sửa lỗi kèm theo (thực hiện trong bản ở `D:\Claude_Skill`)

1. `settings.json` của template không được chứa comment `//`. Bỏ khối `SessionStart` rỗng.
2. Tạo `docs/agent-content/security/trust-boundary.md`, hoặc bỏ link tới file này trong `research`, `triage`, `wizard`.
3. Dọn `skills-lock.json`: bỏ 14 mục không còn trong thư mục, cập nhật nguồn cho các skill đã đổi tên.
4. Thêm vào template `CLAUDE.md` các quy tắc Unity:
   - lệnh chạy test EditMode;
   - lệnh kiểm tra compile;
   - luôn giữ file `.meta` đi kèm asset;
   - không dùng git worktree;
   - sửa scene và prefab qua `unity:unity-cli`.
5. Khi đưa vào một dự án mới, chạy `/setup-engine` một lần để điền `technical-preferences.md` và tạo `docs/engine-reference/unity/`.

## 5. Đã quyết định

- Dùng **thư viện trung tâm** tại `D:\Claude_Skill`.
- **Không dùng issue tracker**: bỏ hẳn gói `tracker` (8 skill).
- **Không đụng tới các dự án hiện có** trong `D:\ProjectUnity`. Chỉ copy bộ skill gốc từ `26.c20-fidget-trading-dumpling` sang `D:\Claude_Skill` (đọc, không sửa), rồi chỉnh trên bản copy.

## 6. Thứ tự thực hiện

1. Copy `.claude` (skills, agents, hooks, docs, rules, settings.json) và `skills-lock.json` từ dự án gốc vào `D:\Claude_Skill\source\`. Bản này giữ nguyên để đối chiếu.
2. Dựng `packs\` theo mục 3:
   - bỏ 8 skill không hợp Unity, gói `tracker` và 15 agent Godot/Unreal;
   - gộp, đổi tên các skill trùng (`studio-start`, `unity-code-review`, `game-concept`).
3. Sửa các lỗi ở mục 4 trên bản trong `packs\` và template.
4. Viết `sync.ps1`: copy các gói đã chọn vào thư mục `.claude` của một dự án đích, chỉ chạy khi bạn chỉ định dự án.
5. Kiểm tra: chạy lại script lint (frontmatter, tên, link hỏng, JSON settings), sau đó thử sync vào một thư mục test trống và mở session thật.

## 7. Kết quả thực hiện (2026-10-23)

Đã dựng xong. Khác với phương án ban đầu:

- **Chỉ dùng Claude Code**: `.claude/` và `CLAUDE.md` là nguồn duy nhất. Đã bỏ các chỉ dẫn coi `.agents/` là nguồn chính. `AGENTS.md` chuyển thành `.claude/docs/unity-dev-guide.md` và được import trong `CLAUDE.md`.
- **Không gộp `help`/`start`/`project-stage-detect` thành một skill**: ba skill làm việc khác nhau (gợi ý bước tiếp theo, onboarding, audit toàn dự án). Gộp lại sẽ ra một skill quá dài. Chỉ đổi `help` thành `studio-help` và bỏ `ask-matt`.
- **Giữ `grilling`**: `grill-with-docs` và `improve-codebase-architecture` gọi tới nó. Chỉ bỏ `grill-me`.
- **Thêm `git-commit-review`** (có trong `.agents/skills` của dự án gốc) vào gói `core`.
- **Test đặt trong `Assets/Tests/`** (`EditMode`, `PlayMode`, `Helpers`) thay vì `tests/unit` và `tests/integration`. Unity không compile code ngoài `Assets/`.
- **`setup-engine` chỉ cấu hình Unity**; đã bỏ phần chọn engine và hướng dẫn cho Godot/Unreal.
- **`prototype`** tách còn 389 dòng (+ `references/paths.md`, `references/spike-mode.md`), và bỏ `isolation: worktree`.
- **Bỏ rule `rtk.md`** (hook của Cursor). Các tham chiếu `.mdc` đổi thành `.md`.
- **Hook `.sh` chuyển sang LF**. Bản gốc dùng CRLF.

Số skill cuối cùng: core 31, maintain 13, preprod 32, team 9 (tổng 85). Bỏ 22. Agent: 34.

- **Dọn Godot/Unreal (lần 2)**: ví dụ trong rules chuyển sang C# (`engine-code`, `gameplay-code`, `test-standards`, `shader-code`); `smoke-check` chạy test Unity bằng batchmode; template tài liệu, agent `qa-tester`, hook `detect-gaps` và statusline quét `Assets/**/*.cs`; sửa lỗi mã hoá ký tự (mojibake) trong 10 file rule.

## 8. Lỗi nội dung skill (phát hiện khi viết lại mô tả, 2026-10-23)

**Phần "Sai logic / mâu thuẫn" đã sửa hết** (2026-10-23), trừ `team-live-ops` vốn không có mục "Common blockers"; `team-combat` và `team-ui` giữ nguyên vì danh sách cũ phù hợp. Phần "Trùng lặp" chưa xử lý. Không tính các chỗ chỉ do đường dẫn `src/`, `assets/`, `tests/` (đã quyết định giữ nguyên).

**Sai logic / mâu thuẫn**
- `architecture-decision`: bước cuối gợi ý viết GDD sau ADR (ngược pipeline); tự chuyển story Blocked → Ready không hỏi; ADR mới luôn là Proposed nhưng không bước nào chuyển sang Accepted, trong khi `story-readiness` và `create-control-manifest` đòi Accepted.
- `create-control-manifest`: đọc mục "Implementation Guidelines" mà template ADR không có.
- `map-systems`: nói `/design-system` tự chạy `/design-review`, nhưng `design-system` cấm việc đó.
- `sprint-plan`: mode `status` trùng `sprint-status`; tạo task từ GDD thay vì đọc story file của `create-stories`.
- `quick-design`: phạm vi tự mâu thuẫn (dưới ~4 giờ ở đầu, tới 1 tuần ở dưới).
- `perf-profile`: tự nhận read-only nhưng Phase 5 ghi known issue; còn sót `_process()`, `Tick()`.
- `start`: nói ghi 1 file nhưng ghi 2; Phase 3c đứng trước 3b.
- `reverse-document`: nhãn "read-only" nhưng ghi file; còn câu hỏi về "smart pointers" (C++).
- `test-flakiness`: còn sót `get_tree()`, `GdUnitSkip`, `@pytest.mark.skip`, `randf`.
- `test-helpers`: tên file không thống nhất (`GameAssertions.cs` / `game_assertions.cs`).
- `test-setup`: nói `.asmdef` bắt buộc nhưng không tạo.
- `localize`: `rtl-check` còn grep `HBoxContainer`, `LinearLayout`, `HorizontalBox`; QA mode gọi `/validate` thay vì `/localize validate`.
- `changelog`: hai mục "Phase 7"; `patch-notes` tìm `production/releases/[version]/changelog.md` mà không skill nào tạo.
- `soak-test` đọc `production/playtests/` trong khi `playtest-report` ghi `production/qa/playtests/`.
- `team-qa`: tên file và verdict ở dòng session-state không khớp phần sign-off; Phase 6 tự tham chiếu "Phases 4–6".
- `team-audio`: gọi `accessibility-specialist` và engine specialist nhưng không có trong danh sách giao việc.
- `team-polish`: mô tả chạy song song mâu thuẫn giữa delegation note và pipeline.
- `team-release`: Phase 5 lấy sign-off của `technical-director` nhưng không bước nào gọi agent này.
- `team-level`: thiếu kiểm tra khi không có tham số.
- Mọi `team-*`: mục "Common blockers" chép từ template story, không hợp với live-ops/narrative/level.
- `asset-audit`: kiểm tra orphan bằng tên file, bỏ qua GUID trong `.meta` nên báo sai trong Unity.
- `hotfix`: ghi "explicit only" nhưng thiếu cờ (đã thêm `disable-model-invocation`).

**Trùng lặp**
- `launch-checklist` ≈ `release-checklist`; `changelog` ≈ `patch-notes`; `day-one-patch` ≈ `hotfix`.
- `milestone-review` / `retrospective` / `gate-check` cùng ra báo cáo đánh giá (mô tả mới đã tách vai trò).
- `tech-debt` scan ≈ `ponytail` debt mode; `grill-with-docs` = `grilling` + `domain-modeling`.
- `skill-improve` ≈ `superpowers:writing-skills`.
- **Gọn rule và docs luôn nạp (2026-10-23)**: 5 rule C# chỉ nạp khi sửa `Assets/**/*.cs`; bỏ `ccgs-studio.md` (trùng `CLAUDE.md` và `unity-dev-guide.md`); thay đoạn trùng trong `unity-dev-guide.md` và `coding-standards.md` bằng dòng trỏ tới rule; viết gọn `context-management.md` và `coordination-rules.md` (bỏ tên model cũ, sửa danh sách tier cho khớp frontmatter thật); sửa mâu thuẫn "DI thay cho singleton" với `AAMonoSingleton`. Nạp sẵn mỗi phiên: 45,6KB xuống 22,3KB. Đo bằng `tools/measure_always_loaded.sh`.
- **Rule `aa-base-classes.md` (2026-10-23)**: thứ tự gọi hook của `AAMonoBehaviour` và các lỗi hay gặp; cách dùng `AAMonoSingleton<T>` (2 phiên bản giữa các dự án, bản trùng, persistent, `OnApplicationQuit`); reset static khi tắt domain reload. Lấy từ mã nguồn trong các dự án `D:\ProjectUnity` (chỉ đọc). Sửa luôn dòng sai trong `unity-dev-guide.md` (`UnregisterEvent` không chạy trong `OnDestroy`).
- **Rule `aa-base-classes.md` mở rộng (2026-10-23)**: thêm `AAPanel` (cấu trúc, đăng ký qua `FindObjectsByType` bỏ qua object tắt, `ShowPanel`/`HidePanel` và stack) và `AAPopup` (prefab qua `SOPopup`, `OpenPopup` và rollback, `OnOpened`/`OnClosed` chỉ chạy một lần). Đã đối chiếu với 7 bản `AAPanel`, 5 bản `AAPopup`, 5 bản `UIManager`.
- **Nhập từ awesome-gamedev-agent-skills (2026-10-23, Apache-2.0)**: skill mới `unity-project-check` (script `check_unity_project.py` giữ nguyên) và `game-feel` (viết lại cho Unity, DOTween, `AAMonoBehaviour`, preset ScriptableObject). Mỗi thư mục có `LICENSE` và `NOTICE`. Validator báo 1 cảnh báo "file trùng" do hai bản `LICENSE` giống nhau, chủ ý giữ vì mỗi skill được copy độc lập.
- **Nhập thêm (2026-10-23, Apache-2.0)**: `unity-input-system` (viết lại hướng cảm ứng mobile: Active Input Handling, chọn API, chặn input khi chạm UI, EnhancedTouch), `unity-animation` (chọn DOTween/Animator/Timeline, hash trong class tĩnh riêng, chờ state bằng UniTask), `puzzle` (board C# thuần + presenter + view DOTween; match-3, sokoban, merge, coloring; test EditMode). Code chưa được compile trong Unity.
- **Skill UI game (2026-10-23, Apache-2.0)**: `game-ui-ux` từ awesome-gamedev-agent-skills (viết lại cho uGUI: một chính sách `CanvasScaler`, `SafeAreaFitter`, chọn sẵn nút cho gamepad, luồng màn hình qua stack của `UIManager`/`AAPanel`/`AAPopup`, HUD nhận dữ liệu qua `Render` từ event channel) và `game-ui-design` từ omer-metin/skills-for-antigravity (thiết kế và review HUD/menu; `SKILL.md` viết lại kèm bảng cấu hình Unity và checklist, giữ `patterns.md`/`sharp_edges.md`, bỏ `validations.md` vì là regex CSS/JSX). Đã lọc 10 skill UI cộng đồng, 8 skill còn lại bị loại (trùng `unity:ui-*`, tham chiếu file không tồn tại, phụ thuộc REST server riêng hoặc rỗng). Code chưa được compile trong Unity.
