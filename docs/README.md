# Kinbound · 项目文档

**辅助战役已走通五塔、EX、14 种子嗣、协约与升星。Web 已验证新游戏、保存和刷新续玩。** 真人首局、普通进度耗时及 Windows 与 Android 实机仍待验证。先读 [PRD](game/00_governance/game-concept-brief.md) 和[当前交接](handoff/LATEST.md)。

## Surface Status

|要解决的问题|入口|状态|
|---|---|---|
|玩家承诺、玩法、规则归谁维护|[game/ 游戏设计](game/README.md) · [架构记录](adr/0001-architecture-baseline.md)|Active|
|做到了哪一步，凭什么判断|[需求对照](execution-plan/traceability-matrix.md) · [本次核验](evidence/optimization.md)|Active|
|下一批做什么，如何判断值得继续|[开发与市场计划](execution-plan/roadmap.md) · [阶段验收](game/00_governance/stage-gates.md)|Active|
|看实际画面、定位素材|[图览](workbench/index.html) · [视觉资料](design-materials/README.md)|Active|
|如何验证候选包|[发行操作](ops/release-runbook.md) · [商店草稿](../store/page.md)|Active|
|追溯历史结论|[阶段记录](../ROADMAP.md) · [历次审计与截图](reviews/)|Frozen，按当时版本解读|
|研究不同画风|[半调档案](art-study/coo/halftone-field-dossier.md)|Isolated-Probe，未确认为全局美术规范|

## 快速核对

在项目根目录运行，完整引擎验证见[交接](handoff/LATEST.md)。

```doc-commands
data: python3 tools/audit_data.py
terms: bash tools/check_ip.sh
```

## Continuity

```doctor-continuity
truth | docs/game/00_governance/game-concept-brief.md
handoff | docs/handoff/LATEST.md
```
