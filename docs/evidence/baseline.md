# 核验记录 · 2026-12-25

## 范围与方法

GitHub biggameking/PLG 的 main 在本轮取样为 aec052e，独立副本初始干净。外接盘工作树拒绝读取，无法比较未推送或未跟踪文件。主线 690 次提交中按 PRD、需求、设计和常见文档扩展名检索文件名，无独立原版 PRD 命中。已有 71 份审计与复查 Markdown、84 张评审 PNG，另有美术研究。历史记录中包含草案、修订与复验，不能按文件数推算完成率。

以 94a2930 的 game.gd、net.gd 区分既存系统与 3832d99 初始阶段表新增要求，再和当前代码、[审计](../reviews/)、[商店稿](../../store/page.md)交叉核对。现有 [S128 记录](https://github.com/biggameking/PLG/blob/55d10e7/ROADMAP.md#L2035-L2049)报告 70/70，包含跳时、补给和生成目标。仓库可见加冕图，未找到同轮协约与升星两张截图。

## 本轮实跑

- 数据引用审计通过。工具解析到 120 条物种、109 条物品、57 条配方、51 条设施和 71 条科技。历史图标与渲染批次数量口径不同。数据表行数不代表可捕获数量或全部内容已验证。
- 旧词扫描通过，范围见 [check_ip.sh](../../tools/check_ip.sh)。仅证明该词表在扫描范围内没有命中。
- Godot 4.7.2 首次直接跑脚本缺少全局类缓存。使用项目指定引擎和隔离用户目录导入后可运行。外接盘编辑器配置和帮助缓存读写仍报错，未修改设备设置。
- 冒烟 1060 项、0 断言失败、1 跳过（地形放不下第二洞室）。包括普通蛋池、和平模式、提示、音频层、手柄动作绑定。另有 4 条引擎错误可追到 [smoke_test.gd](../../tools/smoke_test.gd) 第 252 行重复移除已释放对象，以及 641、649 行把数组直接用于字符串格式化。不能据此宣称日志干净。
- 平衡模拟 0 失败，经济 43 项 0 失败，战役节奏 26 项 0 失败。节奏模拟退出时报告 10 个 ObjectDB 实例以及渲染资源未释放。需单独核对探针清理逻辑，不能外推到正常游戏长时运行。
- 通过 Godot 加载当前 Game 实例，遍历 SpeciesData.SPECIES 和 SpeciesGen.SPECIES。ownable_species_count 返回 108，acquirable 为真共 94，LEGENDARY_DEN 长度 14，hatch_pool 长度 94。按 [角色骑乘入口](../../src/player.gd) 对可拥有者再判断 mountable 或鸟类体型，共 48 个候选。尚未逐种实骑。
- 存档流程 17 项、改键 19 项、经济交互 19 项，均 0 断言失败。实测包括 F1 保存、二次 F4 加载、标题续玩、备份恢复、按键冲突拒绝、买卖和科技扣费。存档损坏用例产生读取错误。存档和经济脚本在无窗口模式取不到截图纹理，截图步骤报错，不能算作视觉验收。

## 连续战役复跑 · 60/61，退出码 1

在相同代码基线用 Godot 4.7.2 运行 [playthrough.gd](../../tools/playthrough.gd)。十项任务完成，包含孵化及普通试炼。五塔均攻破、加冕、EX 第四波及通关、巢主击败均通过。传说捕获最终 **13/14**。以下是本轮失败段的关键输出。

```text
heir nibhand escaped 6 catch rounds — flagged
FAIL every legend heir caught (13/14)
==== PLAYTHROUGH 60/61 ====
```

脚本补过纤维猎物、蛋糕、零件、试炼印记、等级和球，跳过巢穴刷新等待，并生成传说目标。自然游走的 cindchew 首轮脱逃，后来在生成目标阶段入队。nibhand 六轮未入队。每轮可能没有有效出手，现有日志无法将未命中、地形遮挡、捕获概率或脚本状态逐一分离。不能由此判定该物种无法获得。

由于未满足全收集条件，后续协约与升星分支没有执行，因此本轮分母小于历史的 70。独立冒烟覆盖了缺一只不签约、三条件触发、第六席、重载保留、祭坛响应和重复召唤拒绝。**规则单测通过，连续流程未复现历史全通**。后续按[双场景复核计划](../execution-plan/roadmap.md)定位。

## 证据与产品结论的距离

|证据|可以判断|仍需补齐|
|---|---|---|
|[首局审计](../reviews/audit-30-first-session.md)与当前任务判定|首箱资源、出生环目标、首日宽限已有实现|不看攻略能否解释工位和实际收益|
|[首局导出](../reviews/s123-export-verify.md)|曾有打包和字体问题修复记录|当前三端启动、性能及续玩|
|[联机记录](../reviews/s117-net-walkthrough.md)与[祭坛回归](../reviews/audit-73-ascension.md)|双进程连接和访客结算有历史证据|不同设备、网络抖动及跨版本存档|
|[画面图览](../workbench/index.html)|历史画面可供选镜|实际输入手感、听感、首局理解和回访|

本轮没有发布、商店后台读回、用户调研或留存数据。文档结构通过仅代表入口和引用符合检查规则，不等于发行验收。

## 重现统计

在 Godot 已导入的项目中用以下临时 SceneTree 片段遍历数据，避免手工维护另一份物种名单。核实骑乘范围时还应查看玩家和访客两处入口。

```gdscript
extends SceneTree

func _initialize():
    var game = Game.new()
    var normal := 0
    var ride_candidates := 0
    for sid in SpeciesData.SPECIES.keys() + SpeciesGen.SPECIES.keys():
        if game.acquirable(sid):
            normal += 1
        if game.ownable(sid) and (SpeciesData.mountable(sid) or SpeciesData.body_of(sid) == "bird"):
            ride_candidates += 1
    print(game.ownable_species_count(), " / ", normal, " / ", ride_candidates,
        " / ", Game.LEGENDARY_DEN.size(), " / ", game.hatch_pool().size())
    game.free()
    quit()
```
