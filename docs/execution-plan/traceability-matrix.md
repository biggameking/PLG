---
doc_id: TRACE-MATRIX-001
status: Active
owner: product
updated: 2026-12-26
---

# 需求、实现与证据对照

范围以 [3832d99 的 S1–S6](https://github.com/biggameking/PLG/blob/3832d99/ROADMAP.md) 为界。对照上一提交 94a2930，捕获、生产、委托、商人、试炼、图鉴、巢穴和直连都已有实现。下表 Done 表示该行所述实现存在，未声称所有平台均已实测。In-Progress 表示有明确验收缺口。命令是复核入口，实际运行结果见[本轮记录](../evidence/optimization.md)。

| Req ID | Requirement Summary | Code Entry | Verification Command | L4 Evidence Path | Status |
| --- | --- | --- | --- | --- | --- |
| REQ-001 | 存量 · 饥饿、冷暖、天气、采集、垂钓、战斗与捕获 | src/game.gd | godot --headless --path . -s tools/smoke_test.gd | docs/evidence/baseline.md | Done |
| REQ-002 | 存量 · 工作匹配、搬运、建造、制作、牧场、孵化、凝聚与派遣 | src/kin.gd | godot --headless --path . -s tools/playthrough.gd | docs/reviews/audit-78-s125-playthrough.md | Done |
| REQ-003 | 存量 · 科技、买卖、告示板、基地和前哨 | src/game.gd | godot --headless --path . -s tools/sim_economy.gd | docs/reviews/audit-65-econ-audio.md | Done |
| REQ-004 | S1 命名替换及旧 ID 迁移 | src/data/migrate.gd | sh tools/check_ip.sh | docs/reviews/s1-ip-derisk.md | Done |
| REQ-005 | S2 标题、暂停、设置、保存、续玩、退出确认 | src/hud.gd | godot --headless --path . -s tools/save_walkthrough.gd | docs/reviews/audit-69-launch-readiness.md | Done |
| REQ-006 | S3 普通蛋池排除传说、和平模式、投球前显示首领免疫 | src/game.gd | godot --headless --path . -s tools/smoke_test.gd | docs/evidence/baseline.md | Done |
| REQ-007 | S4 任务追踪、条件提示、同屏上限三条与退场 | src/game.gd | godot --headless --path . -s tools/smoke_test.gd | docs/reviews/audit-30-first-session.md | Done |
| REQ-008 | S5 混音、昼夜、危险层、事件音已接入，天气变奏及听感待核 | src/sfx.gd | godot --headless --path . -s tools/smoke_test.gd | docs/reviews/audit-65-econ-audio.md | In-Progress |
| REQ-009 | S6 手柄绑定、菜单导航、振动已接入，纯手柄全流程待验 | src/hud.gd | godot --headless --path . -s tools/smoke_test.gd | docs/evidence/baseline.md | In-Progress |
| REQ-010 | 扩展 · 二阶段首领、预警、五塔、加冕与 EX | src/game.gd | godot --headless --path . -s tools/playthrough.gd | docs/reviews/audit-78-s125-playthrough.md | Done |
| REQ-011 | 扩展 · 巢穴子嗣、协约第六席、图鉴奖励和升星祭坛，辅助战役已通 | src/game.gd | godot --headless --path . --fixed-fps 120 -s tools/playthrough.gd | docs/evidence/optimization.md | Done |
| REQ-012 | 扩展 · 访客骑乘、重连归属、费用结算与返还 | src/net.gd | godot --headless --path . -s tools/smoke_test.gd | docs/reviews/audit-73-ascension.md | Done |
| REQ-013 | 扩展 · 中文界面、数据名称、双语手册、字体回退 | locale/zh.csv | godot --headless --path . -s tools/smoke_test.gd | docs/reviews/audit-44-localization.md | Done |
| REQ-014 | 扩展 · 触控、文本输入、窗口尺寸、键盘改键与备份恢复 | src/hud.gd | godot --headless --path . -s tools/rebind_walkthrough.gd | docs/reviews/audit-72-bind-semantics.md | Done |
| REQ-015 | 扩展 · 生物模型渲染、环境和设施精灵、图标与商店素材 | src/world_drawer.gd | python3 tools/audit_data.py | docs/reviews/audit-74-kin-render.md | Done |
| REQ-016 | 扩展 · 三端已导出，Web 可刷新续玩，Windows 和 Android 实机及正式签名待验 | tools/package.sh | bash tools/package.sh all | docs/evidence/optimization.md | In-Progress |
| REQ-017 | 扩展 · 伙伴交付与工位状态、双语任务显示 | src/hud.gd | godot --path . -s tools/crew_walkthrough.gd | docs/evidence/optimization.md | Done |
| REQ-018 | 扩展 · 投球目标、失败反馈与建造落点 | src/game.gd | godot --headless --path . -s tools/smoke_test.gd | docs/evidence/optimization.md | Done |

## 如何处理历史分歧

- S6 的早期记录为进行中，后续 S17、S119 和实际输入绑定已有推进。商店稿的全导航仍需实机验证。S5 实际由运行时建总线，日夜与危险切换可查，单独的天气音乐层未确认。
- 早期明确排除的八项里，生物美术、首领阶段、本地化、商店素材、触控已进入实现。NPC 定居点、Steam Deck 认证、专用服务器仍无交付证据。商人与告示板、虚拟键盘、房主开服各自只覆盖部分相关行为。
- 历史审计的 HOLD 需结合修复段阅读。首日物资软锁见 audit-30，存档中断见 audit-69，均有后续修复。新一轮应复验，避免重复立项。
- 美术要查[画面](../workbench/index.html)与[素材来源](../../tools/art/PROVENANCE.md)，数据检查不判定视觉质量。发行必须另走[候选包验收](../ops/release-runbook.md)，关键词检查不能代替导出。
