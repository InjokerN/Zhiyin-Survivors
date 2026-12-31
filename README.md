# 只因幸存者

**当前版本 v1.14.0 · 全场安可扩充与三名新角色（本地测试版）**　[Windows 单文件版](build/只因幸存者-v1.14.0.exe) · [实现与验证](docs/v1.14.0.md)

新增火锅整活鸡（`Z`）、电音搓碟鸡（`X`）、金牌巡场鸡（`C`）及 3 套专属场地与专场演出；全维度扩充至 13 名角色、103 把武器、90 条进化、175 件饰品、112 项天赋、24 件圣物、40 项事件、39 项成就，并修复 DoT/硬直/蓄力链路与像素模式 UI 框体。未提交、未上传。

**v1.13.0 · 可切换像素画风（本地测试版）**　只因幸存者-v1.13.0.exe（历史本地构建） · [原版](build/v113-original.png) · [像素](build/v113-standard.png) · [画面设置](build/v113-settings.png) · [实现与验证](docs/v1.13.0.md)

按 `F6` 或点暂停页的「画风」按钮可切换原版与像素。右上角齿轮 → 基础设置 → 画面与反馈，可选三档颗粒和复古调色。旧存档首次打开仍是原版，选择自动保存。未提交、未上传。

**v1.12.0 · 难度调整与可破坏障碍（本地测试版）**　只因幸存者-v1.12.0.exe（历史本地构建） · [商店](build/v112-shop.png) · [暂停](build/v112-pause.png) · [数值与验证](docs/v1.12.0.md)

装备和合成涨价 20%，可购买天赋单独翻倍，升级经验增加 50%。25 关计划刷怪数逐关增加，首领按幕调整。10 张地图共 27 类障碍有隐藏生命。商店持有饰品放大 10%，天赋图标移除圆底。仅本地测试，未提交、未上传。

**v1.11.0 · EX 蔷薇女仆（本地测试版）**　只因幸存者-v1.11.0.exe（历史本地构建） · [十人阵容](build/v111-lineup.png) · [更衣室](build/v111-locker.png) · [蔷薇茶庭](build/v111-bloom.png) · [设定与验证](docs/v1.11.0.md)

更衣室按 `0` 或点选蔷薇女仆，回车确认。她可直接出战，原九人仍按 1–9 选择。蔷薇银剪升至三级后，携带蕾丝腕带可在商店进化为绯红花葬。本地共 10 名角色、10 张专属地图、79 把武器、134 件饰品和 68 条进化配方。未提交、未上传。

**v1.10.0 · 返场巡演（本地测试版）**　只因幸存者-v1.10.0.exe（历史本地构建） · [新敌人](build/v110-tour.png) · [商店](build/v110-shop.png) · [配方和测试](docs/v1.10.0.md)

四类内容增加 68 项（30.4%）。现有 51 种常规敌人、78 把武器、133 件饰品、30 种随机事件，另有固定觉醒。67 条进化配方，保留原有物品编号与 25 关流程。未上传。

**v1.9.0 · 九人专属地图（本地测试版，未提交未上传）**　只因幸存者-v1.9.0.exe（历史本地构建） · [九场地总览](build/v190-all.png) · [设定与验证](docs/v1.9.0.md)

九名角色各自拥有独立地面图案、通行路线、固定地标障碍、可击破道具、移动障碍与击破奖励，保留 25 关进度、每关随机布局和原有角色专场；第一幕按同口径难度对照做了小幅节奏微调。42 项全量测试、25,000 个布局压力测试、27 局前三关对照与独立包 90 帧启动自检均通过。

**已在 GitHub 公开发布（v1.8.3）**　[源码仓库](https://github.com/InjokerN/Zhiyin-Survivors) · [v1.8.3 Release](https://github.com/InjokerN/Zhiyin-Survivors/releases/tag/v1.8.3) · [Windows EXE](https://github.com/InjokerN/Zhiyin-Survivors/releases/download/v1.8.3/Zhiyin-v1.8.3.exe) · [源码 ZIP](https://github.com/InjokerN/Zhiyin-Survivors/releases/download/v1.8.3/Zhiyin-v1.8.3-source.zip)。远端 main、标签和两个附件的 SHA-256 均已核对，原仓库 InjokerN/Zhiyin 保持 v0.3.1 不变。v1.9.0 仅保留在本地 `build/`，未推送或发布。

当前商店和图鉴展示 79 把武器、134 件饰品的羁绊和机制标签。悬停查看单件效果、进化条件和材料。闪避率可通过升级或装备提高，上限 40%。

### 将 v1.8.3 发布到 GitHub

在项目根目录运行下列命令。使用前请保留 `build/github-v1.8.3`、Windows EXE 和 `Zhiyin-v1.8.3-source.zip`（历史本地构建）。脚本只发布经过校验的 v1.8.3 快照。

| 命令 | 作用 |
|---|---|
| `.\build\Publish-Zhiyin.cmd --check` | 离线校验 Git 提交、标签和两个附件的 SHA-256。 |
| `.\build\Publish-Zhiyin.cmd --diagnose` | 校验文件，检查网络、GitHub CLI 账号和目标仓库，不写入 GitHub。 |
| `.\build\Publish-Zhiyin.cmd --publish` | 等同于双击 `Publish-Zhiyin.cmd`（历史本地脚本），以 InjokerN 账号公开发布。 |

脚本优先使用 InjokerN/Zhiyin。该仓库已有 v0.3.1，已保留它并实际发布至 **[InjokerN/Zhiyin-Survivors](https://github.com/InjokerN/Zhiyin-Survivors)**。脚本仅向核对过的公开空仓或 main 已是本次提交的仓库推送，无强制覆盖。遇到中断可以重跑，已校验的草稿附件会跳过。两份附件均通过校验后才发布草稿。GitHub 对中文附件名进行了转换，已将远端 EXE 改为英文文件名 `Zhiyin-v1.8.3.exe` 并保留中文展示标签。

脚本依次测试 127.0.0.1:7897 上的 HTTP、SOCKS5h 代理，仅对本次运行生效。若当前会话已显式指定该端口上的 SOCKS5h 代理，则优先测试它。代理不可用时沿用默认网络。若出现 `HTTP 000`，请看相邻的 curl 错误。错误 6 表示域名解析失败，错误 28 表示超时。若提示当前终端已禁用网络，请在可联网的 Windows 会话运行。此阶段还没验证 GitHub 账号，无需重置凭据。

若 HTTPS 检查均通过，脚本会在第 2 步读取 GitHub CLI 返回的账号名及命令是否成功，并显示实际账号。脚本兼容 LF 和 CRLF 换行。账号不匹配或认证失败时停止，无自动退出登录或删除凭据。若确实登录了其他账号，可按提示在可联网的本机切换到 InjokerN。

实际推送使用已验证账号的 CLI 凭据，通过仅在当前进程中的 HTTPS 请求头传给 Git（`--config-env`），避免依赖 Git 自带 POSIX Shell 启动凭据助手。不会把令牌写入代码、Git 配置或发布日志。若默认 CLI 登录已失效，需通过 GitHub 官方设备授权重新登录；本次使用独立临时配置完成授权。

开发时可从根目录运行 `.\tools\test_publish.ps1`，以 LF 格式的模拟 GitHub 响应测试发布流程。它保留真实离线校验，不执行网络请求或 Git 推送。测试日志在 build 的独立测试目录中。

**v1.8.2 · 聚光灯重做、极简无提示与商店大图标重构**　只因幸存者-v1.8.2.exe（历史本地构建） · [旧版离线源码图鉴](docs/zhiyin-codex.html)

聚光灯改为每秒 `0.1%` 概率抽取、走出范围即消失重算，且仅在灯内压暗四周（灯外全屏保持明亮）；清除波次结束玉米收入/未拾取提示与各界面固定教学提示；天赋商店价格上调至 `18 / 28 / 42` 玉米；移除商店补血蛋与独立进化栏（可进化武器直接在武器槽金边高亮「★ 点击进化」并在武器/饰品 Tooltip 展示双向进化信息），收紧武器栏高度并将饰品图标由 `25×25` 大幅放大至 `44×44`（单页 45 格支持翻页）。

**v1.8.1 · 原始伤害回归、土豆兄弟软权重商店与全链路平衡**　只因幸存者-v1.8.1.exe（历史本地构建） · [圆桌评审与优化方案](docs/圆桌评审与优化方案-v1.8.1.md)

取消武器 `0.70` 缩放与开局 `120%` 加成，全 60 把武器恢复按 100% 原始伤害结算；商店升级为类土豆兄弟温和多维软权重（角色初期倾向随槽衰减、同名/主轴/互斥轴保底不锁死、全 102 饰品数据化分类与进化料阶梯提权、非保底格品类解耦压低满槽死货）；修复返现无限刷新、扣血权衡饰品 35 血门禁、火海/爆炸/镜球/双面扇机制超模与同羁绊进化掉层；补齐铁山功夫坤初始武器等 3 条进化（共 **49 条**）并接入专属 1:1 舞台徽章图标（`assets/icon.png` / `assets/icon.ico`）。

**v1.8.0 · 属性成长、天赋商店与本局战报**　只因幸存者-v1.8.0.exe（历史本地构建） · [战报](build/v180-details.png) · [升级](build/v180-growth.png) · [商店](build/v180-shop.png) · [拾取](build/v180-pickup.png) · [设定与验证](docs/v1.8.0-growth.md)

升级从八种通用属性里抽三选一。关后商店提供 8 个装备位与 3 个天赋位，刷新时一起更换。两把同名同级武器合成，武器品级随关卡提高。加强初始伤害和篮球射程，减少第一幕常规敌人，更新战报及拾取反馈。

**v1.7.0 · 舞台奇遇与结算改版**　只因幸存者-v1.7.0.exe（历史本地构建） · [首页](build/v170-title.png) · [专属互动](build/v170-hoop.png) · [结算](build/v170-lost.png) · [设定与验证](docs/v1.7.0-stage.md)

过关时未拾取的玉米作废。三种稀有补给每个战斗秒共用一次 3% 抽取。每局随机安排 2～3 关角色专场，进圈停留 2 秒即可演出。障碍物逐关随机布置，受伤红光跟随当前视野消退。首页、收藏册和结算页使用统一的舞台布景与票券按钮。

**v1.6.1 · 随机聚光灯与难度调整**　只因幸存者-v1.6.1.exe（历史本地构建） · [灯外实机图](build/spot-outside.png) · [设定与验证](docs/v1.6.1-balance.md)

九名角色的初始武器始终不可售。每关有 75% 概率出现随机聚光灯，站进灯内时敌人移速、远程怪出手频率与刷怪速度均乘 1.5。武器伤害下调 30%，玉米收入下调三分之一。

**v1.6.0 · 幕后组上场**　[九人后台实机图](build/r5-locker-7.png) · [设定与验收记录](docs/v1.6.0-backstage.md)

在更衣室点人物或名牌，或用 WASD、方向键和数字 1–9 选角。追光摄影鸡、铁盾场务鸡、纸翼导航鸡分别对应 7、8、9，直接可用。原有存档格式和解锁费用不变。

**v1.5.0**　[玩法变更](玩法.md) · [开发计划与验证记录](开发计划.md)。全内容一次性增量 +50%：**60 把武器（46 条超进化）、102 件饰品（含大量强增益+错位减益流派权衡饰品）、86 种天赋、18 件 Boss 顶流圣物、24 种随机事件、39 种常规敌怪（总计 41 种）+ 14 种精英词缀、30 项成就**，并内嵌 4 首原创循环 BGM、23 改良 SFX、无时限聚光灯、数值血量防御系统与 8 格递增刷新商店。

一款以**坤坤守擂抵抗小黑子围攻**并联合 **I 坤阵营**为主题的原创 2D 俯视角恶搞类土豆兄弟 Roguelite 小游戏。**v1.3.0 全网大舞台正式版**包含 25 关（1010s 新节奏）、**26 种常规小黑子** + **9 种精英词缀** + 五场独立 Boss、**舞台热搜悬赏令**、**12 件 Boss 顶流圣物（支持 5 武器槽）**、**16 种随机事件**、双结局、六角色更衣室与四态发型、**五大主题 2/4/6 件套终极羁绊**、黑转粉、**56 种天赋**、**40 把武器（30 条进化）/ 54 件饰品（24+ 流派 BD）**、版本化存档与金羽毛解锁、出道考核（危险 0–5）、图鉴与 **20 项恶搞成就**及喜剧程序化音效。见 [R6 / v1.0.0](docs/R6-v1.0.0.md) · [v1.1.0](docs/R7-v1.1.0.md) · [v1.2.0](docs/R8-v1.2.0.md) · [v1.3.0 大扩展与平衡体检](docs/R9-v1.3.0.md)。

**历史发行记录**　Windows 扩展正式版 v1.3.0（101.78 MB，已通过主工程/隔离工程双 32/32 回归、全盘数值平衡体检、25 关 60,600 帧马拉松、第 25 关极限 60fps 压测及独立 90 帧启动自检）。

## 项目基本信息

| 项目 | 说明 |
|---|---|
| 游戏名称 | 只因幸存者 |
| 当前版本 | v1.14.0（以 `project.godot` 为准，GitHub 公开发布版为 v1.8.3） |
| 开发引擎 | Godot 4.8 标准版 |
| 编程语言 | GDScript |
| 渲染方式 | 2D，GL Compatibility |
| 逻辑画布 | 1280 × 720，等比例缩放 |
| 中文显示 | 系统字体 |
| 运行平台 | 当前已配置 Windows x86_64 导出 |
| 入口场景 | `res://court.tscn` |
| 主脚本 | `res://scripts/court.gd` |
| 用户存档 | `user://save.json`（金羽毛、解锁、39 项成就、出道考核）。首次迁移旧 `user://court.cfg`，备份为 `save.json.bak`，损坏原件在下次存盘时另存为 `save.json.corrupt`，重名时追加序号。 |

玩法规则、操作说明和策划需求见 [玩法.md](玩法.md)。开始开发前查看 [开发计划.md](开发计划.md) 中的当前任务与验收条件。本文件维护项目基础信息、技术架构及开发约定。

## 目录结构

返场巡演的敌人行为和预警见 [tour_foes.gd](scripts/tour_foes.gd)，新武器行为见 [tour_weapons.gd](scripts/tour_weapons.gd)，分别由 match.gd 和 combat_weapons.gd 调用。事件由 events.gd 统一抽取，装备沿用主目录和商店。

```text
Zhiyin/
├── project.godot          # 引擎、窗口和渲染配置
├── court.tscn             # 主场景，挂载 court.gd 的 Node2D
├── export_presets.cfg      # Windows 导出配置
├── scripts/              # 运行时逻辑、绘制、动画、音效
├── assets/               # 美术资源及 Godot 导入描述
├── tests/                # 回归、模拟、界面与渲染检查脚本
├── docs/                 # 版本设定数表、测试报告、美术记录
├── tools/                # 导出模板及开发辅助文件
├── build/                # 当前与回退版 EXE、源码备份、截图和测试记录
├── README.md             # 技术架构与开发入口（本文件）
├── AGENTS.md             # AI 协作与文档同步约定
├── 开发计划.md           # 阶段任务、验收条件与工作记录
├── 玩法.md               # 当前玩法与后续策划
└── 只因.txt               # 第二阶段策划原始记录
```

`.godot/` 是引擎自动生成的缓存。tools、build、docs 通过 `.gdignore` 排除出游戏资源扫描；当前导出配置另排除 tests 和已弃用的旧场地图、角色图集。build、tools 中的生成产物默认不纳入 Git。

## 技术架构

当前项目采用轻量的单主场景架构，战斗实体和数值主要由脚本维护，而非每个敌人、弹体单独建场景。战斗模拟与画面绘制已经分层，可独立进行无头模拟测试。

```text
court.tscn
└── court.gd
    └── extends panels.gd
        └── extends theatre.gd
            └── extends field.gd
                └── extends paint.gd
                    └── extends Node2D

field.gd ──持有──> MatchSim (match.gd)
                     └── extends loadout.gd (RefCounted)

paint.gd ──> motion.gd (SpriteFrames) ──> chick_art.gd
field.gd ──> farm.gd / sound.gd
```

| 模块 | 文件 | 职责 |
|---|---|---|
| 主流程 | [court.gd](scripts/court.gd) | 游戏初始化、键鼠输入、状态切换、物理帧驱动、连接战斗信号、本地配置读写 |
| 装备目录 | [gear_catalog.gd](scripts/gear_catalog.gd) | 稳定的物品和天赋 ID、商品顺序、槽位、基础数表和进化参数 |
| 装备与属性 | [loadout.gd](scripts/loadout.gd) | 持有等级、副本、升级属性、天赋、交易和进化条件、弹射距离与天赋说明 |
| 敌人目录 | [enemy_catalog.gd](scripts/enemy_catalog.gd) | 敌人编号、基础属性、词缀与行为参数 |
| Boss | [boss_ai.gd](scripts/boss_ai.gd) · [boss_art.gd](scripts/boss_art.gd) | 独立技能状态机与绘制，总编、厨神、巨兽和黑粉王分别由 boss_editor、boss_chef、boss_paparazzi、boss_king 实现 |
| 舞台奇遇 | [stage_specials.gd](scripts/stage_specials.gd) · [special_art.gd](scripts/special_art.gd) | 专属关卡抽样、补给计时和演出奖励。拾取磁铁时调用常规拾取逻辑，只在绘制层保留飞行起点 |
| 舞台界面 | [theatre.gd](scripts/theatre.gd) | 首页与结算共用的幕布、舞台、灯光、标题、票券和徽标 |
| 场景与事件 | [stage_props.gd](scripts/stage_props.gd) · [events.gd](scripts/events.gd) · [world_art.gd](scripts/world_art.gd) | 机关、卧底、独立随机流、累计战斗时钟、事件与危险提示 |
| 保安战 | [guard.gd](scripts/guard.gd) | 登场、锁定、冲撞、召唤、横扫、暴怒和技能计时 |
| 武器与弹体 | [combat_weapons.gd](scripts/combat_weapons.gd) | 与 [tour_weapons.gd](scripts/tour_weapons.gd) 共同实现 79 把武器的攻击、弹体推进、节拍倍率、68 条进化效果、被动与持续区域结算 |
| 关卡配置 | [stage_config.gd](scripts/stage_config.gd) | 25 关 5 幕公式化时长、关名、移速/血量倍率、加权波次生成、5/10/15/20/25 Boss 配置与过关条件 |
| 随机商店状态 | [shop_state.gd](scripts/shop_state.gd) | 8 格装备与 3 项流派匹配天赋、波次品级、免费锁货、同步刷新、同级合成、折扣与返现 |
| 黑红铁三角 | [hype_system.gd](scripts/hype_system.gd) | 黑红热度三档与防崩盘铁律、随机聚光灯（灯内十角色循环 Pose，敌怪移速、远程出手频率和刷怪速度 ×1.5）、10 秒顶流觉醒、摆 Pose 主动技与热搜播报 |
| 战斗模拟 | [match.gd](scripts/match.gd) | 关卡刷怪、敌人行为、索敌、伤害与碰撞、掉落、战斗统计及结算 |
| 战斗场景表现 | [field.gd](scripts/field.gd) | 场景绘制、玩家和敌人表现、武器与拾取物显示、战斗特效 |
| 绘制基础 | [paint.gd](scripts/paint.gd) | 基础图形、文字、颜色、按钮和角色绘制工具 |
| 界面 | [panels.gd](scripts/panels.gd) | HUD、天赋卡、商店、属性及结算面板 |
| 单件装备详情 | [gear_card.gd](scripts/gear_card.gd) | 商店、暂停及战报共用，标签与闪避来源由装备目录提供 |
| 环境美术 | [farm.gd](scripts/farm.gd) | SVG 球场、环境装饰、光影和动态场景 |
| 角色美术 | [chick_art.gd](scripts/chick_art.gd) | 角色、敌人、装备、武器的 SVG 图形 |
| 角色造型 | [hero_style.gd](scripts/hero_style.gd) | 原九人造型与十人四态头饰，状态条件由战斗画面读取 |
| 人形动作 | [rose_art.gd](scripts/rose_art.gd) | 蔷薇女仆的常服、训练服、饰品、头部变换与动作，战场和更衣室共用 |
| 角色目录与被动 | [hero_catalog.gd](scripts/hero_catalog.gd) · [hero_passives.gd](scripts/hero_passives.gd) | 十角色起始武器、生命/移速/体型与专属被动、代价、应援计数及黑转粉信号预留 |
| 五大主题羁绊 | [synergy_system.gd](scripts/synergy_system.gd) | 唱跳音浪、球场冲刺刷新武器、反黑追踪律师函、黑红资本叠层、I 坤应援团（2/4/6 件套终极羁绊） |
| 悬赏与顶流圣物 | [bounty_system.gd](scripts/bounty_system.gd) · [relic_catalog.gd](scripts/relic_catalog.gd) | 每关实时舞台悬赏令与 Boss 战后 18 件顶流圣物三选一 |
| 更衣室 | [locker_room.gd](scripts/locker_room.gd) | [后台布景](scripts/backstage_set.gd) 首次打开时生成一张静态纹理，另缓存十人动作与镜中倒影。选角热区和绘制共用坐标，按空间顺序导航，右栏读取起始武器及进化材料 |
| 局外存档与成就 | [profile.gd](scripts/profile.gd) | 版本化 `save.json`、旧 `court.cfg` 迁移、备份恢复、金羽毛结算防重领、解锁池与 30 项成就 |
| 动画 | [motion.gd](scripts/motion.gd) | 公共帧共享，按角色与穿戴保留最近两组，常服预热，训练服按需生成。每组另存三张发型图，按帧记录头部变换，供 `paint.gd` 的 `player_pose` 叠加 |
| 音效 | [sound.gd](scripts/sound.gd) | 4 首原创循环立体声 BGM（平滑交叉淡入淡出/菜单降音）、23 个多层次改良 SFX、防削波节流与独立音量/静音控制（资产位于 `assets/audio/`，由 `tools/synth_audio.py` 生成） |

### 运行与数据流

- `court.gd` 创建 `MatchSim` 对象，在战斗状态中由物理帧调用 `step()` 推进模拟（60 Hz）。
- `match.gd` 继承 `loadout.gd` 的装备和属性计算能力。各类敌人、弹体、掉落分别通过内部数据类 `Chick`、`Shot`、`Kernel` 管理。
- `match.gd` 对计划波次使用独立随机流抽取精英。精英猎手悬赏开始 8 秒后仍无击杀且场上没有精英时，优先提升下一名符合条件的敌人。过关条件由 `_can_finish()` 和关卡配置控制，第 25 关按击杀或生存进入相应结局，界面与模拟均以 `won` 判断胜利。
- 战斗通过 `guard_cue`、`impact`、`hurt`、`thrown`、`dashed`、`collected`、`sweeping` 等信号向主场景传递实际结算事件，驱动画面和音效。
- 暂停、选升级属性、选圣物、商店等非战斗状态由主流程控制，不推进战斗计时。显示层读取实际战斗状态。
- `MatchSim.new(seed)` 支持传入随机种子，用于复现刷怪及战斗行为；测试可关闭图形相关逻辑和玩家配置写入。
- 装备目录保留原数字 ID。装备等级、冷却与伤害统计按 ID 分配，`SHOP_IDS` 列出全部可交易物品，`PAGES` 定义各页展示顺序。`RECIPES` 以武器 ID 索引材料、名称和效果说明。`loadout.gd` 记录进化状态与实际支出。基础数表仍按 ID 索引，新增装备时需同步更新攻击分发、外观、商店布局和模拟策略。

### 美术实现

[gear_icons.gd](scripts/gear_icons.gd) 提供扩展装备图标，商店、装备栏与进化演出共用同一套物品 ID。

遵循现有手绘卡通风格。场地、角色、武器、饰品、玉米与特效主要由代码生成和绘制；标题仍使用 `assets/logo.png`。SVG 基础图形和动画纹理应尽量复用、缓存，而不是每帧重复生成。参见 [美术记录](docs/art.md)。

## 开发与代码维护约定

以下是根据现有工程整理的维护基线，供后续开发使用；目前未设置独立的格式化器或强制代码检查配置。

- 沿用 GDScript 的 Tab 缩进、`snake_case` 函数和变量命名、`UPPER_SNAKE_CASE` 常量命名；类和枚举名称使用 PascalCase。新增接口优先补齐明确的类型、返回值以及必要注释。
- 保持战斗逻辑、属性计算、视觉表现和输入界面职责分离。新增战斗规则优先落在模拟层，而不是直接写入绘制代码。
- 数值集中维护：武器、饰品和天赋属性优先由 `loadout.gd` 统一计算，关卡及敌人配置在 `match.gd` 管理。不得让实际结算、面板和特效各自采用互不一致的公式。
- 新增武器、饰品或天赋时，检查现有数组索引、装备槽、攻击分发、图标、描述、升级与出售逻辑、实际战斗效果及测试用例是否完整同步。
- 优先让模拟复用真实计算方法，通过战斗信号传递结果；伤害显示与实际命中数据保持一致。
- 保持项目的逻辑画布和物理步进约定，明确像素、像素/秒、秒、百分比及百分点的单位。测试战斗逻辑时使用固定种子并验证实际效果，避免只检查界面文本。
- 每次开发同步维护 [开发计划.md](开发计划.md) 的任务状态、验证结果、遗留问题和下一步。架构、命令或工程结构改动同步更新本文件。规则或平衡变动同步更新 [玩法.md](玩法.md) 及对应版本的设定和测试记录，区分已发布、开发中与策划提案。
- 保留 `project.godot`、资源导入描述及脚本 `.uid` 文件；不要提交 `.godot/` 缓存、临时工具数据或生成构建产物。

## 本地运行

1. 通过 Godot 4.8 标准版打开 `project.godot`。
2. 等待资源导入完成，按 F5 运行。
3. 本地也可直接启动 [Windows 测试版 v1.14.0](build/只因幸存者-v1.14.0.exe)（build 目录产物不保证随仓库分发）。

命令行示例（在项目根目录运行，确保 `godot` 可调用）：

```powershell
godot --headless --import
godot --headless --script tests/suite.gd -- --full
godot --headless --script tests/rose.gd --quit-after 15
godot --headless --script tests/layout_stress.gd --quit-after 20 -- --rose
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/rose_preview.gd --quit-after 150
godot --headless --script tests/tour.gd --quit-after 15
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/tour_preview.gd --quit-after 90
godot --headless --script tests/gear183.gd --quit-after 30
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/gear183_preview.gd --quit-after 420
godot --headless --script tools/export_tags.gd
godot --headless --script tests/audit_fixes.gd --quit-after 20
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/motion_cache.gd --quit-after 30 -- --init-ms=3000
godot --headless --script tests/expansion_v13.gd --quit-after 20
godot --headless --script tests/balance_audit.gd --quit-after 10
godot --headless --script tests/expansion_v12.gd --quit-after 20
godot --headless --script tests/expansion_v11.gd --quit-after 20
godot --headless --script tests/perf_stress.gd --quit-after 20
godot --headless --script tests/save.gd --quit-after 10
godot --headless --script tests/extended_gear.gd --quit-after 10
godot --headless --script tests/talents36.gd --quit-after 10
godot --headless --script tests/conversion.gd --quit-after 10
godot --headless --script tests/synergies.gd --quit-after 10
godot --headless --script tests/heroes.gd --quit-after 40
godot --headless --script tests/backstage_combat.gd --quit-after 20
godot --headless --script tests/backstage_art.gd --quit-after 20 -- --preview
godot --headless --script tests/stage_specials.gd --quit-after 20
godot --headless --script tests/layout_stress.gd --quit-after 10
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/stage_preview.gd --quit-after 160
godot --headless --script tests/spotlight_balance.gd --quit-after 20
godot --rendering-driver opengl3_angle --audio-driver Dummy --script tests/spotlight_preview.gd --quit-after 90
godot --headless --script tests/early_balance.gd --quit-after 5
godot --headless --script tests/backstage_act.gd --quit-after 10
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/locker_preview.gd --quit-after 180
godot --headless --script tests/hero_art.gd --quit-after 30
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/hero_preview.gd --quit-after 240
godot --headless --script tests/audit.gd --quit-after 6
godot --headless --script tests/rules.gd --quit-after 6
godot --headless --script tests/controls.gd --quit-after 200
godot --headless --script tests/enemies.gd
godot --headless --script tests/elites.gd
godot --headless --script tests/bosses.gd
godot --headless --script tests/events.gd --quit-after 10
godot --headless --script tests/props.gd --quit-after 10
godot --headless --script tests/marathon.gd --quit-after 10
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/events_preview.gd --quit-after 180
godot --headless --script tests/guard.gd
godot --rendering-driver opengl3_angle --audio-driver Dummy --resolution 1280x720 --script tests/boss_preview.gd
godot --rendering-driver opengl3_angle --audio-driver Dummy --script tests/guard.gd -- capture
```

## 测试与回归

| 文件 | 检查内容 |
|---|---|
| `tests/enemies.gd`、`tests/enemy_preview.gd` | 八种行为、混合波次、预警与渲染 |
| `tests/elites.gd` | 词缀、上限、击败奖励及清理 |
| `tests/bosses.gd` · `tests/boss_preview.gd` | 五场 Boss 的战斗、结局和清理，后者须用图形驱动运行 |
| `tests/guard.gd` | 保安技能与加时、暂停、失败、重开，隔离配置兼容及可选截图 |
| `tests/stage_specials.gd` | 共用概率、跨帧率计时、磁铁与后续掉落、未拾取作废、十人专场与奖励 |
| `tests/layout_stress.gd` | 独立运行，检查 32 次正常开局、1,000 个种子 × 25 关的类型、边界、餐车路径与互动圈 |
| `tests/stage_preview.gd` | ANGLE 实机截图与点击区域检查，覆盖首页、收藏册、受伤闪光、磁铁、结算和九人演出 |
| `tests/progression.gd` | 25 关刷怪预算、自动索敌、属性与天赋、960 次货架抽样、合成、事件及掉落反馈 |
| `tests/progression_preview.gd` | 使用图形驱动运行，生成 v180 系列截图，验证点击、翻页和拾取飘字 |
| `tests/rose.gd` | 旧存档、银剪攻击范围与进化、腕带、冲刺及 25 关茶庭道具 |
| `tests/rose_preview.gd` | 更衣室、茶庭、点心车、银剪、进化、专场及商店实机图 |
| `scripts/pixel_stage.gd`、`scripts/pixel_style.gdshader` | 在像素模式下处理场景，文字和血条单独绘制 |
| `tests/suite.gd` | 分级总验收器（`--smoke` 10 项核心 / `--full` 46 项全量，检查退出码、报错和完成标记） |
| `tests/tour.gd`、`tests/tour_preview.gd` | 验证返场巡演的敌人、装备和事件，生成战场与商店截图 |
| `tests/gear183.gd` | 装备标签覆盖、闪避成长、武器合成、购买预览、概率和护盾顺序 |
| `tests/gear183_preview.gd` | 实际渲染全部基础装备和进化卡，输出样例到 build/v183-*.png |
| `tools/export_tags.gd` | 从游戏装备目录生成 [v1.8.3 分类表](docs/v1.8.3-gear.md) |
| `tests/audit_fixes.gd` | v1.3.1 连爆、节拍、多种收益、赠塔、状态、悬赏、成就与金冠回归 |
| `tests/stages25.gd` | 25 关 1010s 时长、5 Boss 双通道、射程饰品/天赋与 1→25 关贯通专项回归 |
| `tests/shop.gd` | 土豆兄弟 8 格随机商店、免费锁货、递增刷新、3 层智能权重、满槽二合一与买前预览回归 |
| `tests/world_camera.gd` | 6 倍大地图边界、环屏刷怪、远区弹体存活与镜头跟随钳制专项回归 |
| `tests/events.gd`、`tests/props.gd` | 事件效果、时间边界、关卡机关与卧底行为 |
| `tests/marathon.gd` | 独立运行的 25 关 60 Hz 无敌模拟，校验 60,600 帧、第 6 关觉醒、事件覆盖和实体上限 |
| `tests/events_preview.gd` | 实机渲染 5 幕、12 事件、7 张占点 / 双觉醒 / 商店截图，含暂停重开 |
| `tests/hype.gd` | 黑红热度三档、聚光灯换位、摆 Pose、占点、顶流觉醒、锁货和免费刷新回归 |
| `tests/catalog_xp.gd` | 装备战斗标签、五大羁绊映射、无上限 XP 曲线与满天赋池下的独立属性选择 |
| `tests/audit.gd` | 装备、天赋、属性、攻击、敌人及经济等专项回归 |
| `tests/rules.gd` | 基础规则、刷怪及属性抽取 |
| `tests/expansion_v114.gd` | v1.14.0 全规模、3 名新角色与场地奖励、DoT/眩晕/饰品叠加回归（47 项全量套件） |
| `tests/controls.gd` | 键鼠、界面、状态流转 |
| `tests/evolution.gd`、`tests/evolution_run.gd` | 进化规则与固定种子三关场景测试 |
| `tests/armory.gd`、`tests/recipes.gd` | 全目录交易、战斗效果、进化绑定与正常收入模拟 |
| `tests/armory_preview.gd` | 满槽、进化演出和分批武器渲染 |
| `tests/sim.gd` | 固定种子的多局无头模拟与平衡分析 |
| `tests/expansion_v13.gd` | 校验 v1.3.0 悬赏令、12 Boss 圣物、6 件套羁绊、4 事件、2 机关、6 敌/2 词缀、8 武/8 进化、12 饰品与 12 天赋 |
| `tests/balance_audit.gd` | 全盘数值体检（40 武 DPS、30 进化冲突、5 羁绊密度、200 局防稀释模拟、叠层硬顶与高阶敌等效血量） |
| `tests/expansion_v12.gd` | 校验 v1.2.0 4 种高阶敌、2 种新精英词缀、6 把新武器、6 条新进化、8 件 BD 饰品与 8 种新天赋 |
| `tests/expansion_v11.gd` | 校验 v1.1.0 4 种新机制敌、6 把新武器、4 条新进化与 8 件 BD 核心饰品联动 |
| `tests/perf_stress.gd` | 校验全部喜剧程序化音效及第 25 关 60 怪极限同屏 60fps 帧预算 |
| `tests/audio_ui.gd` | 校验 23 组改良 SFX、4 首循环 BGM 切换、首页三按钮、设置与游戏操作页及更衣室悬停/选中差异音效 |
| `tests/defense_hp.gd` | 校验十角色数值血量与基础防御、统一减伤公式、8 件新增防御饰品与铁壁中分天赋、敌怪攻防成长与暴击穿甲 |
| `tests/save.gd` | 校验版本化存档、旧 `court.cfg` 迁移、损坏原件保留、备份恢复、写入失败重试、金羽毛防重领、解锁与 20 项成就 |
| `tests/extended_gear.gd` | 校验 4 把扩展武器、4 件高梗饰品的图标、战斗效果与悬停提示 |
| `tests/talents36.gd` | 校验 36 种天赋真实生效、满层退池、连续升级与属性三选一 |
| `tests/conversion.gd` | 校验黑转粉准入、全网爆红/聚光灯连击与铁粉传单触发、自爆晕怪撒双倍玉米、防重结算与过关清理 |
| `tests/synergies.gd` | 校验五大主题羁绊 2/4 件套、同名饰品去重、进化双标签、团长自带计数与买卖跨门槛 |
| `tests/backstage_combat.gd` · `tests/backstage_art.gd` | 三名新角色开局、进化、被动、受伤代价、两档首关与四态和聚光灯动画 |
| `tests/spotlight_balance.gd` | 十人初武保护、256 个种子的灯位、灯内外压力、刷怪延续、伤害与收入 |
| `tests/spotlight_preview.gd` | ANGLE 实机截图，比较无灯、灯外、灯内和商店，检查地面与光斑亮度 |
| `tests/early_balance.gd` | 十名角色各三个种子，记录危险 0 前三关的击杀、收入和净掉血 |
| `tests/backstage_act.gd` | 独立诊断，三个新角色分别在危险 0 和 5 按真实收入直购装备，跟踪第一幕表现 |
| `tests/heroes.gd` | 校验十角色起始武器、专属被动与代价、更衣室键鼠操作、商店、暂停、原角色重开与换角 |
| `tests/locker_preview.gd` | 检查 144 帧后台动作、8 帧镜像与文案换行，输出 21 张更衣室/实战/商店/结算实机图 |
| `tests/hero_art.gd` | 校验十人双装、无饰品与三件齐戴、发型切换、受伤与冲刺及 Pose 恢复 |
| `tests/hero_preview.gd` | 生成 `build/v111-lineup.png`、`build/v111-looks.png`、`build/v111-actions.png`，最后一张含十幅战斗画面原尺寸截取 |
| `tests/motion_cache.gd` | 检查角色缓存键、复用、淘汰、训练服及重开。可选 `--init-ms=3000` 检查本机初始化耗时，完整套件默认仅断言行为与帧数 |
| `tests/animation.gd`、`tests/art.gd` | 动画帧及美术资源检查 |
| `tests/feedback.gd`、`tests/preview.gd` | 实际场景反馈和渲染截图 |

[新版开发计划](开发计划.md) 记录了定向重做与增量验收范围。历史测试结果见 [v0.3.1 实装排查与平衡记录](docs/实装排查-v0.3.1.md) 与 [v0.4.0 装备扩充记录](docs/装备扩充-v0.4.0.md)。图形测试需要显示设备。复测应查看断言、报错和退出结果，不应将超时退出视为通过。

## Windows 导出

测试套件把各子进程日志写入 build/test-*.log，保安配置回归使用独立临时目录。

使用 `export_presets.cfg` 中的 **Windows Desktop** 预设：

```powershell
godot --headless --export-release "Windows Desktop" "build/只因幸存者-v1.14.0.exe"
```

当前本机配置使用 `tools/windows_release_x86_64_zhiyin.exe`（基于官方模板注入了 6 尺寸 `assets/icon.ico`）作为自定义发布模板，PCK 资源内嵌到单个 EXE。换电脑开发时可以安装对应版本的 Godot 官方导出模板，并清空自定义发布模板路径。

本地保留 v1.13.0 当前程序以及 v1.12.0、v1.11.0、v1.10.0、v1.9.0、v1.8.3、v1.8.2、v1.8.1、v1.8.0、v1.7.0、v1.6.1 回退程序。早期版本的设定、验收记录和引用的截图见 [开发计划](开发计划.md) 及各版文档。

## 文档索引

- [v1.14.0 全场安可扩充与三名新角色](docs/v1.14.0.md) 记录 13 角色、103 武器、90 进化、175 饰品、DoT 修复与像素精修。
- [v1.13.0 可切换像素画风](docs/v1.13.0.md) 记录独立场景渲染、设置兼容及画面验证。
- [v1.12.0 难度调整与可破坏障碍](docs/v1.12.0.md) 包含价格、升级、敌人、障碍与界面验证。
- [v1.11.0 EX 蔷薇女仆](docs/v1.11.0.md) 包含第十位角色、装备数值、茶庭互动和验证记录。
- [v1.10.0 返场巡演](docs/v1.10.0.md) 包含 12 种新敌人的出场与应对、18 条新配方、31 件饰品及 7 个新随机事件。
- [v1.9.0 九人专属地图](docs/v1.9.0.md)：九套场地、专属障碍与互动对照，以及全量回归、布局压力和导出自检记录。
- [玩法.md](玩法.md)：新版统一玩法指导文档（合并旧玩法与批判提案，确立坤坤守擂/I 坤阵营/黑红铁三角/定向重做手术单）。
- [开发计划.md](开发计划.md)：新版定向重做与增量开发计划（R1–R6 / v0.6.0 → v1.0.0 及前 5 阶段历史归档）。
- [圆桌评审与优化方案 v1.8.1](docs/圆桌评审与优化方案-v1.8.1.md)：原始伤害回归后的武器数值、土豆兄弟式商店软权重、饰品/进化/羁绊全面体检与分阶段优化方案。
- [源码实测离线图鉴 HTML](docs/zhiyin-codex.html)：由 `tools/export_codex.gd` + `tools/build_codex_html.py` 自动构建并经 `tools/verify_codex.py` 校验的全量离线图鉴。
- [圆桌评审纪要 v0.5.0](docs/圆桌评审纪要-v0.5.0.md)：代码侦察后的三方圆桌讨论与总包分歧裁决记录。
- [玩法批判 v0.4.0（已归档）](docs/玩法批判-v0.4.0.md)：设计重审前的批判原稿。
- [装备扩充 v0.4.0](docs/装备扩充-v0.4.0.md) 与 [黄金篮球 preview1](docs/黄金篮球-v0.4.0-preview1.md)：v0.4 数值与验收记录。
- [游戏设定 v0.3.1](docs/游戏设定-v0.3.1.md)：重构前的规则与平衡数表。
- [实装排查 v0.3.1](docs/实装排查-v0.3.1.md)：问题修复、回归和模拟记录。
- [历史游戏设定 v0.3](docs/游戏设定-v0.3.md)、[历史平衡记录 v0.3](docs/平衡测试-v0.3.md)。
- [美术记录](docs/art.md)：现有资源及历史原画记录。

[Godot 引擎许可](https://godotengine.org/license/) · [第三方声明](https://godotengine.org/license/thirdparty/)
