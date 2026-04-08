# Game Plan: Cozy Harvest

## Game Description

2D种田建造管理游戏，经营发展自己的领土。

**游戏视角**: 斜45°固定视角，不是星露谷物语那种俯视视角。

**美术风格**: 卡通、明亮、暖色，美术风格参考动物森友会、星砂岛

**核心玩法**: 游戏初期玩家通过手动点击的方式获取初级资源，点击森林伐木/狩猎，点击岩石采石，点击水域捕鱼，点击农田播种，点击庄稼收获，点击研究台进行研究。建造旅馆之后，旅馆会定时刷新一些旅客，玩家可以招募旅客成为伙伴，伙伴可以安排在建筑中进行自动生产。

## 1. 视觉架构与基础交互
- **Status:** in_progress
- **Depends on:** (none)
- **Goal:** 建立等角视角的游戏世界，实现基础点击交互和UI框架
- **Requirements:**
  - 创建等角TileMap地图系统，包含草地、水域、浅棕色空地三种基础地块类型
  - 森林区域使用"草地+树木装饰物"组合实现，山脉区域使用"空地+岩石装饰物"组合实现
  - 预设建筑位置网格，区分普通地块和特殊资源地块（森林/山脉/水域附近）
  - 主场景等角相机设置，固定45°视角
  - 右侧边栏UI显示：食物余量、木材、石料、科技点、人口/人口上限
  - 点击空地弹出建造菜单，点击建筑弹出详情面板
  - 实现基础资源点击采集：点击森林伐木、水域捕鱼、岩石采石
- **Assets needed:** 
  - 等角地块贴图：草地、水域、空地（3种基础地块）
  - 装饰物贴图：树木（2种）、岩石（2种）用于组合成森林/山脉区域
  - 建筑贴图：住宅、农田、研究台、伐木场、矿场、猎人营地、捕鱼小屋、旅馆、厨房、工坊、仓库
  - UI图标：木材、石料、食物、科技点、人口图标
- **Verify:** 
  - 截图显示完整的等角地图，有草地、水域区域，以及草地+树木组成的森林区域、空地+岩石组成的山脉区域
  - 右侧资源面板显示各项资源数值
  - 点击空地显示建造菜单，有建筑选项
  - 点击已有建筑显示详情面板，有升级/扩建按钮

## 2. 核心游戏循环与建筑系统
- **Depends on:** 1
- **Goal:** 实现完整的建筑、资源生产和伙伴工作循环
- **Requirements:**
  - 建筑建造：消耗资源建造，检查地块限制（如伐木场必须靠近森林）
  - 建筑双轨发展：升级（提升品质/效率）和扩建（增加容量）
  - 农田系统：选择作物种植，生长计时，点击收获
  - 研究台：点击产出科技点，升级后变为科研所可分配伙伴
  - 资源采集互斥：同一时间只能进行一种手动生产
  - 资源上限系统：仓库建筑提升资源存储上限
  - 资源加工：厨房和工坊可选择配方加工材料
- **Assets needed:**
  - 作物贴图：小麦、水稻、玉米、棉花（不同生长阶段）
  - 加工品图标：面包、木板等
- **Verify:**
  - 截图显示建造新建筑后的场景
  - 显示农田种植和生长过程
  - 显示建筑详情面板中的升级/扩建选项
  - 显示研究台点击产出科技点

## 3. 伙伴系统与科技树
- **Depends on:** 2
- **Goal:** 实现伙伴招募、工作分配、饱食度管理，以及科技树解锁
- **Requirements:**
  - 旅馆系统：定时刷新旅客，招募为伙伴
  - 伙伴属性：名字、等级、饱食度(0-100)、分配建筑
  - 伙伴工作分配：在建筑详情面板中分配伙伴至建筑自动生产
  - 饱食度系统：伙伴定期消耗食物，不同饱食度影响效率（>80%效率100%, 50-80%效率80%, 20-50%效率50%, <20%停止工作）
  - 食物消耗优先级：高级食物>普通粮食
  - 伙伴管理界面：显示所有伙伴列表，查看详情、调整工作、解雇
  - 科技树界面：科技树可视化，消耗科技点解锁，解锁新建筑/资源/加成
  - 资源详情界面：显示所有资源种类及数量、库存上限
- **Assets needed:**
  - 伙伴/角色头像和形象
  - 科技树节点图标
- **Verify:**
  - 截图显示旅馆招募界面
  - 显示伙伴分配在建筑中工作
  - 显示饱食度变化和工作效率
  - 显示科技树界面，可解锁新科技
  - 显示伙伴管理和资源详情界面

## 4. Presentation Video
- **Depends on:** 1, 2, 3
- **Goal:** Create a ~30-second cinematic video showcasing the completed game.
- **Requirements:**
  - Write test/presentation.gd — a SceneTree script (extends SceneTree)
  - Showcase representative gameplay via simulated input or scripted animations:
    - 展示等角地图和建筑布局
    - 展示点击采集资源
    - 展示建造建筑和升级
    - 展示伙伴招募和工作
    - 展示科技树解锁
  - ~900 frames at 30 FPS (30 seconds)
  - Use Video Capture from godot-capture (AVI via --write-movie, convert to MP4 with ffmpeg)
  - Output: screenshots/presentation/gameplay.mp4
  - 2D games: camera pans and smooth scrolling, zoom transitions between overview and close-up, trigger representative gameplay sequences, tight viewport framing
- **Verify:** A smooth MP4 video showing polished gameplay with no visual glitches.
