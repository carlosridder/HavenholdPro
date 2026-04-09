# 开发进度总结 — Cozy Harvest
> 更新日期：2026-04-10

---

## 整体进度

| 阶段 | 名称 | 状态 |
|------|------|------|
| 1 | 视觉架构与基础交互 | **进行中（约80%）** |
| 2 | 核心游戏循环与建筑系统 | **进行中（约40%）** |
| 3 | 伙伴系统与科技树 | **未开始** |
| 4 | 展示视频 | **未开始** |

---

## 已完成功能

### 地图与视觉
- 等角 2D 地图，固定 45° 视角
- 草地、水域、空地（浅棕色）三种基础地块
- 森林区域（草地 + 树木装饰）、岩石区域（空地 + 岩石装饰）
- 等角相机，缩放 0.5

### 资源点手动采集（`resource_spot.gd`）
- 水域 → 捕鱼（fish +5/tick）
- 森林 → 伐木（wood +3/tick）
- 岩石 → 采石（stone +3/tick）
- 科技台 → 科研（tech_points +1/tick）
- 点击开始/停止，互斥（同时只能一个动作）

### 建筑系统（`building_area.gd`）
- 空地点击 → 弹出建造菜单（`BuildMenu`）
- 已建建筑点击 → 弹出建筑详情（`BuildingDetail`）
- 可建建筑：住宅、农场、伐木场、矿山、渔屋、仓库、旅馆（7 种）
- 建造消耗资源（由 `BuildMenu` 校验）
- 建筑自动生产（每 tick）：
  - 农场 → wheat/rice/corn +4×等级
  - 伐木场 → wood +5×等级
  - 矿山 → stone +4×等级
  - 渔屋 → fish +5×等级
- 一次性效果（建造/升级触发，拆除撤销）：
  - 住宅 → population_max +2/级
  - 仓库 → 所有资源上限 +50/级
- 升级与拆除功能（`BuildingDetail` 面板操作）
- 建筑贴图正确显示在地块中央（基于碰撞多边形质心定位）

### 建筑场景（`scenes/buildings/`）
| 建筑 | 场景文件 |
|------|----------|
| 住宅 | house.tscn |
| 农场 | farm.tscn |
| 伐木场 | lumber_camp.tscn |
| 矿山 | mine.tscn |
| 渔屋 | fishing_hut.tscn |
| 仓库 | warehouse.tscn |
| 旅馆 | inn.tscn |

### UI 面板
- **HUD**（左上角，可拖动）：天数时间、食物总量（可展开明细）、木材、石料、科技点、人口/人口上限、状态栏、交易所按钮
- **BuildMenu**：建造菜单，资源不足时按钮变灰
- **BuildingDetail**：建筑详情，含升级/拆除
- **TradePanel**（交易面板）：12 种双向交易选项，资源不足时变灰，点击即时交易
- **RecruitPanel**（招募面板）：点击旅馆弹出，展示 4 个招募槽，每槽包含：
  - 头像占位框（96×96，"?" 标签）
  - 名字标签（"旅客 N"）
  - 角色介绍占位框（"介绍待完善..."）
  - 招募按钮（功能待接入）
- **Tooltip**：悬停提示

### 资源系统（`resource_manager.gd`）
- 所有初始资源：40
- 食物消耗：每 tick 按人口数量消耗，优先级 bread > meat > fish > corn > rice > wheat
- 仓库动态上限调整
- 初始资源：wood/stone/wheat/rice/corn/cotton/meat/fish/planks/bread = 40，tech_points = 0，population = 1，population_max = 2

### Autoloads（全局单例）
| 名称 | 路径 |
|------|------|
| GameManager | scripts/game_manager.gd |
| ResourceManager | scripts/resource_manager.gd |
| Tooltip | scenes/ui/tooltip.tscn |
| TimeManager | scripts/time_manager.gd |
| HUD | scenes/ui/hud.tscn |
| BuildMenu | scenes/ui/build_menu.tscn |
| BuildingDetail | scenes/ui/building_detail.tscn |
| TradePanel | scenes/ui/trade_panel.tscn |
| RecruitPanel | scenes/ui/recruit_panel.tscn |

---

## 待完成功能

### 阶段 1 尾项
- [ ] 地图视觉完善（水域/森林边界过渡等细节）

### 阶段 2（核心游戏循环）
- [ ] **农田系统**：选择作物种植 → 生长计时 → 点击收获（目前农场为自动生产，未实现种植/收获交互）
- [ ] **资源加工**：厨房（食材→面包）、工坊（木材→木板）配方系统
- [ ] **建筑双轨发展**：升级（品质/效率）已有框架，扩建（增加容量）未实现
- [ ] **研究台交互**：点击产出科技点（已有采集系统，但研究台建筑未专门区分）

### 阶段 3（伙伴系统）
- [ ] **旅馆定时刷新旅客**：目前招募面板为静态占位，刷新逻辑未实现
- [ ] **招募功能**：`_on_recruit()` 为占位打印，需接入角色/伙伴数据系统
- [ ] **伙伴属性系统**：名字、等级、饱食度(0-100)、技能
- [ ] **伙伴工作分配**：在建筑详情面板中将伙伴分配到建筑
- [ ] **饱食度机制**：伙伴定期消耗食物，饱食度影响工作效率
- [ ] **伙伴管理界面**：查看所有伙伴、调整工作、解雇
- [ ] **科技树界面**：消耗科技点解锁，解锁新建筑/加成

---

## 关键文件速查

| 文件 | 作用 |
|------|------|
| `scripts/building_area.gd` | 空地与已建建筑的核心逻辑（建造/生产/效果/拆除） |
| `scripts/resource_spot.gd` | 手动采集资源点（水/森/岩/科技） |
| `scripts/resource_manager.gd` | 所有资源的增减、上限、食物消耗 |
| `scripts/hud.gd` | HUD 刷新逻辑、交易按钮 |
| `scripts/build_menu.gd` | 建造菜单，建筑列表与资源校验 |
| `scripts/building_detail.gd` | 建筑详情面板，升级/拆除操作 |
| `scripts/trade_panel.gd` | 交易面板，12 种交易配置 |
| `scripts/recruit_panel.gd` | 招募面板，4 槽位占位UI |
| `scripts/game_manager.gd` | 游戏状态机，当前动作管理 |
| `scripts/time_manager.gd` | 游戏时间与 tick 信号 |
| `scenes/main.tscn` | 主场景，含所有 BuildingArea 节点 |

---

## 已知问题 / 注意事项

- 旅馆招募面板（`RecruitPanel`）的招募按钮目前只打印日志，功能待完善
- 建筑贴图定位基于碰撞多边形质心 + Sprite2D offset(0,-219)（1k 图）/ (0,-439)（2k 图），scale=0.41/0.205
- `building_area.gd` extends Area2D，不能挂载到 Node2D 根节点（历史 bug：fishing_hut 曾因此崩溃）
- 各建筑场景（`scenes/buildings/*.tscn`）是纯视觉节点（Node2D + Sprite2D），不含脚本，由 `building_area.gd` 动态实例化
