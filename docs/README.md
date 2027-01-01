# Kinbound · 项目文档

2026-12-26 的交接记录显示，**辅助战役已走通五塔、EX、14 种子嗣、协约与升星（70/70）。Web 已验证视口铺满、新游戏、保存与刷新续玩（`ea61efa`），PRD/商店稿/首局研究已对齐证据（`d928063`）。** 真人首局、普通进度耗时及 Windows 与 Android 实机仍待验证。

## 60 秒冷启动阅读顺序

1. [项目真相](../devrules/memory/project-truth.md)（L0 有日期的项目记录与约束）
2. [当前交接](handoff/LATEST.md)（L3 核对版本、历史验证矩阵 与下一项原子工作）
3. [PRD 现状重建版](game/00_governance/game-concept-brief.md)（L1 玩家承诺、范围与非目标）
4. [开发与市场路线图](execution-plan/roadmap.md)（L3 P0–P2 阶段与验收门槛）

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

## 按改动范围读取工程规则

[项目入口](../AGENTS.md)保留提交前检查和第 1–24 条规则。第 25–126 条按原编号分为[运行与交互](ops/runtime-guardrails.md)、[联机与状态](ops/network-guardrails.md)、[资源、模拟与验证](ops/delivery-guardrails.md)。跨范围的工作要合并读取相应章节。

## 快速核对

在项目根目录运行，完整引擎验证见[交接](handoff/LATEST.md)。

```doc-commands
data: python3 tools/audit_data.py
terms: bash tools/check_ip.sh
```

## Continuity

```doctor-continuity
truth | devrules/memory/project-truth.md
intent | docs/game/00_governance/game-concept-brief.md
plan | docs/execution-plan/roadmap.md
handoff | docs/handoff/LATEST.md
```
