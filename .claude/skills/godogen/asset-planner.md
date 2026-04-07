# Asset Planner

Analyze a game, decide what assets it needs, prepare detailed production requests for the user, and generate placeholders when final art is not yet available.

## Input

The caller provides:
- For fresh runs: the completed `PLAN.md` and `STRUCTURE.md`
- For iterations: a specific task description (e.g. "add car model" or "add explosion sprite")

The game description is in `PLAN.md` under **Game Description**.

## Setup

Read `${CLAUDE_SKILL_DIR}/asset-gen.md` for prompt templates and size guidance.  
You will also need `${CLAUDE_SKILL_DIR}/tools/placeholder_gen.py` for fallback generation.

## Workflow

### 1. Analyze inputs → identify visual elements

Read `reference.png` — understand the visual composition: what objects are visible, their proportions, the environment, foreground vs background layers. Use this to inform what assets are needed and at what scale.

Read `STRUCTURE.md` (especially **Asset Hints**) and `PLAN.md` (especially **Assets needed** per task). Cross-reference both with the reference image to build the complete asset list:
- **3D models**: characters, vehicles, key props, buildings — anything that needs geometry
- **Textures**: ground surfaces, walls, UI backgrounds — flat materials that tile
- **Backgrounds**: sky panoramas, parallax layers, title screens, large scenic images
- **Animated sprites**: characters or objects with multiple actions (walk, attack, idle) — plan the motion graph

The scaffold's Asset Hints describe what the architecture needs. The decomposer's Assets needed fields describe what each task needs. Reconcile both — they may overlap or one may mention assets the other missed.

### 2. Prioritize assets

If a `budget_cents` was provided, prioritize by visual impact and cost. If no budget was provided, still prioritize by visual impact so that critical assets are listed first in `ASSET_REQUESTS.md`.

Cut low-impact assets if the list becomes unmanageably long, but never cut assets that are required to verify a high-priority task.

### 3. Understand art direction

Read the **Art direction** from `ASSETS.md` (written by visual-target). Use it as context when crafting each asset description and prompt.

### 4. Write `ASSET_REQUESTS.md`

For every asset identified, craft an **AI production prompt** using the templates in `asset-gen.md`. Then write `ASSET_REQUESTS.md` to the project root. This document tells the user exactly what assets would have been auto-generated, and with what prompts.

**Each asset gets a unique ID and lifecycle tracking.**

```markdown
# Asset Requests

**Art direction:** {the art direction string}
**Created:** {ISO 8601 timestamp}
**Updated:** {ISO 8601 timestamp}

## Status Legend

- `pending` — Awaiting user action (provide asset or confirm placeholder)
- `placeholder` — Using generated placeholder (user can still provide final asset)
- `provided` — User has provided final asset, verified and integrated

## 3D Models

| ID | Name | Description | Target Size | Requested Path | AI Prompt | Status | Submitted At |
|----|------|-------------|-------------|----------------|-----------|--------|--------------|
| ASSET_001 | car | 带尾翼的轿车，红色金属漆 | 4m长 | assets/img/car.png, assets/glb/car.glb | 3D model reference of a sedan with spoiler. 3/4 front elevated camera angle, solid white background, soft diffused studio lighting, matte material finish, single centered subject, no shadows on background. Any windows or glass should be solid tinted (opaque). | pending | 2026-04-02T10:30:00Z |

## Textures

| ID | Name | Description | Target Size | Requested Path | AI Prompt | Status | Submitted At |
|----|------|-------------|-------------|----------------|-----------|--------|--------------|
| ASSET_002 | grass | 绿色草地纹理，用于地面 | 2m平铺 | assets/img/grass.png | grass, green meadow. Top-down view, uniform lighting, no shadows, seamless tileable texture, suitable for game engine tiling, clean edges. | pending | 2026-04-02T10:30:00Z |

## Backgrounds

| ID | Name | Description | Target Size | Requested Path | AI Prompt | Status | Submitted At |
|----|------|-------------|-------------|----------------|-----------|--------|--------------|
| ASSET_003 | forest_bg | 黄昏森林全景背景 | 1920x1080全屏 | assets/img/forest_bg.png | dense forest panorama at golden hour, layered silhouettes of pine trees, soft atmospheric perspective, warm orange and green color palette, clean digital rendering. --model pro --size 2K --aspect-ratio 16:9 | pending | 2026-04-02T10:30:00Z |

## Sprites

| ID | Name | Description | Target Size | Requested Path | AI Prompt | Status | Submitted At |
|----|------|-------------|-------------|----------------|-----------|--------|--------------|
| ASSET_004 | coin | 旋转的金币，带十字浮雕图案 | 64x64像素 | assets/img/coin.png | gold coin, metallic sheen with embossed cross pattern, centered on a solid magenta background. | pending | 2026-04-02T10:30:00Z |

## Animated Sprites

### knight (ID: ASSET_005)

**描述:** 铠甲骑士角色，带剑，侧面视角
**Reference prompt:** `knight in armor, neutral standing pose, facing right, solid dark-green background`
**Transitions:** idle ↔ walk, walk → attack → idle

| Action ID | Action | 描述 | Type | Size | Duration | Start From | Frames Dir | Prompt | Status | Submitted At |
|-----------|--------|------|------|------|----------|------------|------------|--------|--------|--------------|
| ASSET_005a | idle | 呼吸待机动画 | loop | 128x128 px | 2s | ref | assets/img/knight_idle/ | idle animation, breathing stance, solid dark-green background | pending | 2026-04-02T10:30:00Z |
| ASSET_005b | walk | 向右行走循环动画 | loop | 128x128 px | 3s | ref | assets/img/knight_walk/ | walking to the right, smooth walk cycle, solid dark-green background | pending | 2026-04-02T10:30:00Z |
| ASSET_005c | attack | 挥剑攻击动画（一次性） | one-shot | 128x128 px | 2s | walk | assets/img/knight_attack/ | sword slash to the right, solid dark-green background | pending | 2026-04-02T10:30:00Z |
```

#### Asset ID Format

- Format: `ASSET_{NNN}` for main assets, `ASSET_{NNN}{suffix}` for sub-assets (e.g., animation actions)
- Sequential numbering starting from 001
- ID is permanent — once assigned, it follows the asset through its entire lifecycle

#### Language Guidelines

| Column | Language | Reason |
|--------|----------|--------|
| **Description** | **中文** (或用户偏好语言) | 给用户阅读，描述资源内容 |
| **AI Prompt** | **英文** | 发送给 xAI Grok/Tripo3D 等生成服务 |
| **Name** | 英文（无空格） | 代码中使用的标识符 |
| **其他列** | 英文 | 保持格式一致性 |

#### 表格列说明

- **Name** — 代码中使用的短标识符 (`load("res://assets/img/{name}.png")`)
- **Description** — 资源描绘的内容（使用中文/用户偏好语言）
- **Target Size** — 游戏内尺寸（3D用米，2D用像素，纹理用平铺尺寸）
- **Requested Path** — 最终资源应放置的位置
- **AI Prompt** — 将发送给图像/视频/3D生成管道的完整提示词。这是文档的关键价值：如果用户后续想委托或自行生成资源，可直接复制此提示词。

### 5. 询问用户提供资源

写入 `ASSET_REQUESTS.md` 后，向用户展示简洁摘要并询问他们想要提供哪些资源。

向用户展示的示例消息：

> 我已分析游戏需求，生成了 **ASSET_REQUESTS.md**，共 {N} 项资源：
>
> **待提供 ({N})：** `ASSET_001` 汽车, `ASSET_002` 草地, `ASSET_003` 森林背景, ...
>
> 你可以选择：
> 1. **立即提供特定资源** — 告诉我资源 ID（例如"我有 ASSET_001 和 ASSET_003"）
> 2. **提供全部资源** — 将文件放到指定路径，然后告诉我"全部准备好了"
> 3. **使用占位符** — 我为待提供的资源生成占位符，开发继续推进
> 4. **混合方式** — 指定现在提供哪些，其余使用占位符
>
> 之后你可以随时说 **"提供资源 {ID}"** 或 **"我有 ASSET_001"** 来补交资源。

使用 `AskUserQuestion` 或暂停等待用户输入。

**在 `ASSET_REQUESTS.md` 中记录用户意图**：
```markdown
## User Intent

- `ASSET_001`: 用户将提供（优先级：高）
- `ASSET_002`: 使用占位符
- `ASSET_003`: 用户将提供（稍后提供）
```

### 6. 处理用户响应

#### 选项 A — 用户提供资源（初始）

如果用户表示已提供文件：
1. 将提供的资源匹配到 `ASSET_REQUESTS.md` 中的 ID
2. 验证文件是否存在于预期路径
3. 如果文件名不同，移动或复制到 `Requested Path`
4. 运行 `timeout 60 godot --headless --import` 使 Godot 生成 `.import` 元数据
5. **更新 `ASSET_REQUESTS.md`：**
   - 将 `Status` 改为 `provided`
   - 更新 `Updated At` 时间戳
   - 在资源下添加注释：`**Provided by user on {date}**`

#### 选项 B — 用户拒绝 / 无响应 / 未提供全部资源

For every missing asset:
1. Generate a placeholder using `placeholder_gen.py`
2. **Update `ASSET_REQUESTS.md`** — change `Status` to `placeholder`, update `Updated At` timestamp

**2D image placeholders (PNG):**

```bash
python3 ${CLAUDE_SKILL_DIR}/tools/placeholder_gen.py \
  --size {width}x{height} --bg "#{hex_color}" --label "{NAME}" \
  -o assets/img/{name}.png
```

Choose a distinct, recognizable background color per asset type so placeholders are easy to distinguish during development:
- **Characters / sprites:** warm colors (`#ff6b6b`, `#feca57`, `#ff9ff3`)
- **Environment / textures:** greens and browns (`#1dd1a1`, `#10ac84`, `#ee5a24`)
- **UI / backgrounds:** blues and purples (`#54a0ff`, `#5f27cd`, `#341f97`)
- **Items / collectibles:** yellows and oranges (`#feca57`, `#ff9f43`)

**3D model placeholders:**

Since `placeholder_gen.py` only outputs PNG, a 3D reference image is still generated as a placeholder PNG into `assets/img/{name}.png`. For the GLB file, there is **no automatic GLB placeholder**. Instead:
- In `ASSET_REQUESTS.md`: change `Status` to `placeholder`, add note `(placeholder: use CSG primitive {dimensions})`
- In `ASSETS.md` mark the GLB entry with **(placeholder: use CSG primitive)** so that scene builders know to insert a `CSGBox3D` / `CSGSphere3D` of the correct dimensions instead of `load("res://assets/glb/{name}.glb")`.

Animated sprite placeholders follow the static sprite rule: a single PNG placeholder is generated. In both `ASSET_REQUESTS.md` and `ASSETS.md` mark the frames directory as **(placeholder)**. The coding agent will use the single static placeholder wherever the animated sprite is referenced, which is sufficient for functional verification.

#### 选项 C — 部分提供（现在提供部分资源，其余使用占位符）

1. 按照 **选项 A** 处理已提供的资源
2. 按照 **选项 B** 为剩余资源生成占位符
3. 使用混合状态更新 `ASSET_REQUESTS.md`

### 7. 写入 `ASSETS.md`

所有资源（真实或占位符）就位后，写入 `ASSETS.md`。这是下游代理读取的权威注册表。

```markdown
# 资源清单

**美术方向:** <美术方向描述>

## 3D 模型

| 名称 | 描述 | 尺寸 | 图片 | GLB |
|------|------|------|------|-----|
| car | 带尾翼的轿车，红色金属漆 | 4m长 | assets/img/car.png | assets/glb/car.glb (placeholder: use CSG primitive 4x2x1.5m) |

## 纹理

| 名称 | 描述 | 尺寸 | 图片 |
|------|------|------|------|
| grass | 绿色草地纹理，用于地面 | 2m平铺 | assets/img/grass.png |

## 背景

| 名称 | 描述 | 尺寸 | 图片 |
|------|------|------|------|
| forest_bg | 黄昏森林全景背景 | 1920x1080全屏 | assets/img/forest_bg.png |

## 精灵图

| 名称 | 描述 | 尺寸 | 图片 |
|------|------|------|------|
| coin (placeholder) | 旋转的金币，带十字浮雕图案 | 64x64像素 | assets/img/coin.png |

## 动画精灵

### knight (placeholder)

**参考图:** `assets/img/knight_ref.png`
**过渡:** idle ↔ walk, walk → attack → idle

| 动作 | 类型 | 尺寸 | 时长 | 起始帧 | 帧目录 |
|------|------|------|------|--------|--------|
| idle | 循环 | 128x128 px | 2s | ref | assets/img/knight_idle/ |
| walk | 循环 | 128x128 px | 3s | ref | assets/img/knight_walk/ |
| attack | 一次性 | 128x128 px | 2s | walk | assets/img/knight_attack/ |
```

**占位符标记规则:**
- 2D精灵和背景的占位符在**Name**字段后添加 `(placeholder)`。
- 3D模型的占位符在**GLB**字段后添加 `(placeholder: use CSG primitive <尺寸>)`。
- 动画精灵集的占位符在角色标题后添加 `(placeholder)`（如 `### knight (placeholder)`）。

这些标记至关重要，因为它们告诉 Visual QA 代理不要将其标记为"未完成的占位符残留"。

### 8. 更新 `PLAN.md` 的资源分配

创建 `ASSETS.md` 后，读取 `PLAN.md` 并为每个需要资源的任务添加具体的资源分配。对于有 **Assets needed** 字段的任务，替换或补充为 **Assets:** 字段列出实际文件：

```markdown
- **Assets:**
  - `car` GLB 模型 (`assets/glb/car.glb`) — 缩放到4米长 *(placeholder: use CSG primitive)*
  - `grass` 纹理 (`assets/img/grass.png`) — 通过UV缩放每2米平铺
  - `coin` 精灵图 (`assets/img/coin.png`) — 64x64像素 *(placeholder)*
```

这确保了资源不会丢失 — 每个文件都分配给了使用它的任务。一个资源可能出现在多个任务中。

---

## 资产补交流程（主动提交）

用户可以在**任何时候主动提交资源** — 不仅限于初始设置阶段。此流程处理项目中期的资源更新和新增。

### 触发：用户发起提交

用户可以说：
- `"我有 ASSET_001"`
- `"提供资源 ASSET_003"`
- `"我更新了汽车模型"`
- `"这是最终的骑士精灵图"`
- `"/provide-asset ASSET_005"` (如果启用了斜杠命令)

### 补交流程

```
用户: "提供资源 ASSET_001"
    |
    +- 1. 读取 ASSET_REQUESTS.md，定位 ASSET_001
    |
    +- 2. 检查 Requested Path 是否存在文件
    |   +- 如不存在：询问用户文件位置
    |   +- 如存在但名称不同：移动/复制到 Requested Path
    |
    +- 3. 验证文件格式
    |   +- 如无效：报告问题，保持状态不变
    |
    +- 4. 运行 `timeout 60 godot --headless --import`
    |
    +- 5. 更新 ASSET_REQUESTS.md
    |   - Status: provided
    |   - Updated At: {timestamp}
    |   - 添加注释: "**Provided by user on {date}**"
    |
    +- 6. 更新 ASSETS.md (如存在)
    |   - 替换占位符标记为实际路径
    |   - 更新 PLAN.md 中受影响的任务分配
    |
    +- 7. 在受影响场景上运行 Visual QA
    |   - 验证资源正确加载
    |   - 验证尺寸/外观符合预期
    |
    +- 8. 向用户报告
        - "ASSET_001 (汽车) 已集成。验证截图：screenshots/{task}/"
```

### 状态转换

| 原状态 | 新状态 | 触发条件 | 操作 |
|--------|--------|----------|------|
| `pending` | `provided` | 用户提交资源 | 导入、更新文档、验证 |
| `placeholder` | `provided` | 用户提交资源 | 替换占位符、重新导入场景、验证 |
| `pending` | `placeholder` | 用户选择占位符 / 无响应 | 生成占位符、继续开发 |
| `provided` | `provided` | 用户提交更新版本 | 覆盖文件、重新导入、重新验证 |

### 批量补交

用户可以一次性提供多个资源：
- `"我有 ASSET_001, ASSET_003 和 ASSET_005"`
- `"全部资源都准备好了"` (处理所有 Status ≠ provided 的资源)

依次处理，报告累计结果。

### 重新提供（更新资源）

如果用户想要替换已提供的资源：
1. 接受新文件（同一路径或允许覆盖）
2. 在 `ASSET_REQUESTS.md` 添加注释：`**Updated by user on {date}**`
3. 重新运行 Godot 导入
4. 在受影响场景上重新运行 Visual QA
5. 报告检测到的任何视觉变化

### 检测模式（被动扫描）

会话启动时或定期扫描 `ASSET_REQUESTS.md`：
```
对于每个 Status = pending/placeholder 的资源：
    如果 Requested Path 存在文件 且 修改时间晚于 Submitted At：
        视为用户提交 → 从步骤4开始运行补交流程
```

这会捕获用户放置文件但未明确告知的情况。

---

## 增量资产规划

当新任务添加到 PLAN.md 时（项目中期扩展）：

1. 重新运行 Asset Planner 分析
2. **分配新 ID**（从现有最大序号继续）
3. **追加到现有 ASSET_REQUESTS.md** — 不要删除已有条目
4. 保留现有 Status 值
5. 向用户展示：`新增资源请求: ASSET_012, ASSET_013, ASSET_014`

示例:
```markdown
# Asset Requests

**Created:** 2026-04-01T09:00:00Z
**Updated:** 2026-04-05T14:30:00Z  ← 新增批次时更新

## 3D Models

| ID | Name | ... | Status | ... |
|----|------|-----|--------|-----|
| ASSET_001 | car | ... | provided | ... |  ← 初始批次
| ASSET_012 | truck | ... | pending | ... |  ← 扩展新增
```
