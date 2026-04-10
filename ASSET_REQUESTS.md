# Asset Requests for Cozy Harvest

## 美术风格关键词（所有资产共用）

**⚠️ 重要：生成每个资产时，必须将此风格前缀加在 prompt 最前面：**

```
Cute cartoon game art, Animal Crossing inspired, cozy warm aesthetic, soft pastel colors, rounded shapes, smooth gradients, no harsh outlines, isometric 45-degree perspective, clean digital illustration, warm golden hour lighting, no anti-aliasing, sharp crisp edges.
```

**色调**: Warm color palette - soft yellows, gentle oranges, warm greens, cozy browns, sky blues

---

## Task 1: 视觉架构与基础交互

### 等角地块贴图 (Isometric Tiles)
格式: PNG 透明背景  
**生成尺寸**: 统一 1024x1024 像素，我会在 Godot 中自动缩放和对齐

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| T01 | tile_grass.png | 绿色草地，柔和色调 | Isometric grass tile, flat lighting no shadows, soft green color #7CB342, uniform color across entire tile, subtle grass texture, seamless edges for tiling, no border lines, consistent brightness throughout, pure white background #FFFFFF |
| T02 | tile_water.png | 蓝色水域，可有些波纹 | Isometric water tile, flat lighting no shadows, calm blue water #4FC3F7, subtle wave pattern that tiles seamlessly, uniform brightness, no border lines, consistent water texture across entire tile, pure white background #FFFFFF |
| T03 | tile_empty_lot.png | 浅棕色空地 | Isometric empty building lot, flat lighting no shadows, light brown dirt #D7CCC8, scattered small pebbles, seamless edges for tiling, uniform texture, no border lines, consistent brightness throughout, pure white background #FFFFFF |

### 装饰物贴图 (Decorations - 放置在基础地块上的对象)
格式: PNG 透明背景  
**存放位置**: `assets/img/decorations/`  
**生成尺寸**: 统一 1024x1024 像素，我会在 Godot 中自动缩放和对齐

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| D01 | deco_tree_1.png | 圆形树冠的树 | Isometric cartoon tree, round lush green foliage #66BB6A with soft shading, brown trunk #8D6E63, simple cute shape, no ground shadow, centered in frame, Animal Crossing style, pure white background #FFFFFF |
| D02 | deco_tree_2.png | 深绿色松树/针叶树 | Isometric cartoon pine tree, dark green layered foliage #43A047, brown trunk, conical shape, simple cute style, no ground shadow, centered in frame, Animal Crossing style, pure white background #FFFFFF |
| D03 | deco_rock_1.png | 灰色大岩石 | Isometric cartoon rock, gray boulder #9E9E9E with subtle texture, simple rounded shape, no ground shadow, centered in frame, cute style, pure white background #FFFFFF |
| D04 | deco_rock_2.png | 棕色岩石堆 | Isometric pile of rocks, brown-gray stones #8D6E63, 2-3 rocks grouped together, simple cute style, no ground shadow, centered in frame, pure white background #FFFFFF |

### 建筑贴图 (Buildings)
格式: PNG 透明背景  
**生成尺寸**: 统一 1024x1024 像素，我会在 Godot 中自动缩放和对齐

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| B01 | building_house.png | 温馨小屋，茅草屋顶 | Cozy cottage house in isometric view, warm yellow walls #FFCC80, thatched brown roof #8D6E63, wooden door with small window, chimney with subtle smoke, flower boxes under windows, rounded cartoon shapes, soft shading, warm golden hour lighting, Animal Crossing style, pure white background #FFFFFF |
| B02 | building_farm.png | 农田/农场建筑 | Farm building in isometric view, red barn-style roof #EF5350, white walls #FFF3E0, wooden fences around, small hay bale nearby, farming tools leaning against wall, warm cozy colors, rounded cartoon shapes, soft shadows, pure white background #FFFFFF |
| B03 | building_research.png | 研究台/书桌 | Research desk/study table in isometric view, wooden desk #8D6E63 with scrolls and books, ink bottle and quill, small cauldron or beaker, open book with visible pages, warm wood tones, soft lighting, scholarly but cozy feel, rounded cartoon style, pure white background #FFFFFF |
| B04 | building_lumber.png | 伐木场，木柴堆 | Lumber camp in isometric view, wooden structure with thatched roof, stacks of cut logs #8D6E63, axe stuck in stump, wood chips scattered, saw tool, warm brown and tan colors, rustic cozy feel, rounded cartoon shapes, pure white background #FFFFFF |
| B05 | building_mine.png | 矿场入口 | Mine entrance in isometric view, dark tunnel opening with wooden support beams, cart tracks leading in, pile of rocks and gems nearby, pickaxe leaning against wall, warm browns and grays, subtle glow from inside, cute cartoon style, pure white background #FFFFFF |
| B06 | building_hunter.png | 猎人营地，帐篷 | Hunter camp in isometric view, small tent #5D4037 with rolled-up flap, campfire with stones ring, bow and arrows, animal pelt hanging to dry, camping supplies, forest camouflage colors, cozy outdoor feel, rounded cartoon style, pure white background #FFFFFF |
| B07 | building_fishing.png | 捕鱼小屋，码头 | Fishing hut in isometric view, small wooden cabin on stilts over water #81D4FA, fishing rod leaning, wooden dock extending out, small boat tied up, fishing net hanging, buoys and buckets, warm wood and blue colors, peaceful lakeside feel, pure white background #FFFFFF |
| B08 | building_inn.png | 旅馆/客栈 | Cozy inn/tavern in isometric view, two-story building with warm yellow walls, red-orange roof #FF8A65, hanging signboard, welcoming entrance with steps, potted plants, lantern hanging, smoke from chimney, warm inviting atmosphere, Animal Crossing style, pure white background #FFFFFF |
| B09 | building_kitchen.png | 厨房，烟囱冒烟 | Kitchen building in isometric view, stone oven with chimney #795548, wooden counters, hanging pots and pans, bread on windowsill, vegetable basket, warm cozy interior visible through window, soft lighting, rounded cartoon shapes, pure white background #FFFFFF |
| B10 | building_workshop.png | 工坊，工具 | Workshop in isometric view, sturdy wooden building, workbench with tools #607D8B, anvil and hammer, saw and chisel, wood planks stacked, blueprint on table, warm industrious feel, soft colors, rounded cartoon style, pure white background #FFFFFF |
| B11 | building_warehouse.png | 仓库/大房子 | Large warehouse in isometric view, big barn-like structure, wide double doors, many crates and barrels stacked outside #8D6E63, hay on roof, storage feel but cute, warm browns and tans, rounded cartoon shapes, pure white background #FFFFFF |

### UI 图标 (UI Icons)
格式: PNG 透明背景  
**生成尺寸**: 统一 512x512 像素，我会在 Godot 中显示为合适大小

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| I01 | icon_wood.png | 木材图标 | Game UI icon of wood logs, three stacked logs #8D6E63 with wood grain texture, cute cartoon style, warm brown colors, soft shading, rounded edges, simple clean design, pure white background #FFFFFF |
| I02 | icon_stone.png | 石料图标 | Game UI icon of stone/rock, gray boulder #9E9E9E with subtle cracks, small pebbles beside it, cute cartoon style, soft shading, rounded shape, simple clean design, pure white background #FFFFFF |
| I03 | icon_food.png | 食物图标（苹果/面包） | Game UI icon of food, loaf of bread #D7CCC8 with wheat stalks beside it, warm cozy colors, cute cartoon style, soft shading, rounded shapes, appetizing look, pure white background #FFFFFF |
| I04 | icon_tech.png | 科技点图标（烧瓶/齿轮） | Game UI icon of research/technology, glass flask with blue liquid #29B6F6, small bubbles inside, scientific but cute, warm lighting, soft colors, rounded cartoon style, pure white background #FFFFFF |
| I05 | icon_population.png | 人口图标（人头） | Game UI icon of population/person, simple cute character head with smile, warm skin tone #FFCC80, rounded friendly face, soft shading, welcoming feel, cartoon style, pure white background #FFFFFF |

---

## Task 2: 核心游戏循环

### 作物贴图 (Crops)
格式: PNG 透明背景  
**生成尺寸**: 统一 1024x1024 像素，我会在 Godot 中自动缩放和对齐

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| C01_W1 | crop_wheat_1.png | 小麦 - 种子阶段 | Wheat crop stage 1 (seed), small green sprout just emerging from soil #81C784, tiny seedling with 2 leaves, isometric view, cute cartoon style, soft colors, pure white background #FFFFFF |
| C01_W2 | crop_wheat_2.png | 小麦 - 生长中 | Wheat crop stage 2 (growing), medium height green wheat #AED581, multiple stalks developing, not yet mature, isometric view, cute cartoon style, soft shading, pure white background #FFFFFF |
| C01_W3 | crop_wheat_3.png | 小麦 - 成熟 | Wheat crop stage 3 (mature), golden wheat ready to harvest #FFD54F, full height with heavy grain heads, swaying slightly, warm golden colors, isometric view, cute cartoon style, pure white background #FFFFFF |
| C02_R1 | crop_rice_1.png | 水稻 - 种子阶段 | Rice crop stage 1 (seed), tiny green shoot in water #4DB6AC, small submerged seedling, isometric view, water puddle around base, cute cartoon style, pure white background #FFFFFF |
| C02_R2 | crop_rice_2.png | 水稻 - 生长中 | Rice crop stage 2 (growing), medium green rice plants #80CBC4, upright stalks, water reflection visible, isometric view, soft colors, pure white background #FFFFFF |
| C02_R3 | crop_rice_3.png | 水稻 - 成熟 | Rice crop stage 3 (mature), golden rice stalks heavy with grains #FFB74D, ready for harvest, warm golden colors, isometric view, cute cartoon style, pure white background #FFFFFF |
| C03_C1 | crop_corn_1.png | 玉米 - 种子阶段 | Corn crop stage 1 (seed), small green sprout #66BB6A, just emerging from ground, tiny leaves, isometric view, cute cartoon style, pure white background #FFFFFF |
| C03_C2 | crop_corn_2.png | 玉米 - 生长中 | Corn crop stage 2 (growing), medium corn stalk #AED581, visible leaves and developing stem, not yet with cob, isometric view, soft green colors, pure white background #FFFFFF |
| C03_C3 | crop_corn_3.png | 玉米 - 成熟 | Corn crop stage 3 (mature), tall corn plant with ripe yellow cob #FFCA28 peeking through husks, green leaves, ready to harvest, isometric view, cute cartoon style, pure white background #FFFFFF |
| C04_CT1 | crop_cotton_1.png | 棉花 - 种子阶段 | Cotton crop stage 1 (seed), tiny green sprout #81C784, small delicate seedling, isometric view, cute cartoon style, pure white background #FFFFFF |
| C04_CT2 | crop_cotton_2.png | 棉花 - 生长中 | Cotton crop stage 2 (growing), cotton plant with green bolls developing #A5D6A7, medium height, white flowers blooming, isometric view, soft colors, pure white background #FFFFFF |
| C04_CT3 | crop_cotton_3.png | 棉花 - 成熟 | Cotton crop stage 3 (mature), cotton plant with fluffy white cotton bolls #FAFAFA ready to harvest, green leaves, soft fluffy texture, isometric view, cute cartoon style, pure white background #FFFFFF |

### 加工品图标
格式: PNG 透明背景  
**生成尺寸**: 统一 512x512 像素，我会在 Godot 中显示为合适大小

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| I06 | icon_bread.png | 面包 | Game UI icon of freshly baked bread loaf, golden brown crust #D7CCC8, sliced showing soft interior, warm steam rising, cute cartoon style, appetizing, soft shading, pure white background #FFFFFF |
| I07 | icon_planks.png | 木板 | Game UI icon of wooden planks, stack of 3 cut wooden boards #8D6E63 with visible grain, nails in corners, carpentry feel, cute cartoon style, warm brown colors, pure white background #FFFFFF |

---

## Task 3: 伙伴系统

### 角色/伙伴
格式: PNG 透明背景  
**生成尺寸**: 统一 1024x1024 像素，我会在 Godot 中自动缩放和对齐  
风格提示: 每个角色应该有独特的外观特征（不同发型、衣服颜色、配饰）

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| P01 | partner_01.png | 穿绿色束腰外衣的年轻村民 | Cute villager character, young person with short brown hair, wearing green tunic #66BB6A and brown pants, friendly smile, small backpack, standing pose, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P02 | partner_02.png | 穿蓝色连衣裙的金发女性 | Cute villager character, person with long blonde hair in ponytail, wearing blue dress #64B5F6 and white apron, holding basket, cheerful expression, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P03 | partner_03.png | 戴帽子的老者，智者形象 | Cute villager character, elderly person with gray beard and hat, wearing brown vest #8D6E63 and cream shirt, holding walking stick, wise gentle expression, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P04 | partner_04.png | 穿橙色工装的红卷发青年 | Cute villager character, young person with red curly hair, wearing orange overalls #FF8A65 and striped shirt, holding tool, energetic smile, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P05 | partner_05.png | 穿紫色长袍的学者 | Cute villager character, person with black hair in bun, wearing purple robe #BA68C8, holding scroll or book, studious look, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P06 | partner_06.png | 森林护林员形象 | Cute villager character, person with green cap covering hair, wearing tan tunic #D7CCC8 and green scarf, forest ranger look, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P07 | partner_07.png | 矿工/铁匠形象 | Cute villager character, muscular person with short dark hair, wearing gray work shirt #B0BEC5 and tool belt, miner/blacksmith look, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P08 | partner_08.png | 穿黄色雨衣的渔夫 | Cute villager character, young person with braided hair, wearing yellow raincoat #FFD54F and boots, holding fishing rod, outdoor adventurer, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P09 | partner_09.png | 厨师形象，戴厨师帽 | Cute villager character, person with chef hat and white uniform #FFFFFF, red neckerchief, holding spoon, cook character, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |
| P10 | partner_10.png | 商人/交易员形象 | Cute villager character, person with fancy hat and colorful clothes #AB47BC, merchant/trader look, holding small bag, friendly expression, isometric view, Animal Crossing style, warm soft colors, pure white background #FFFFFF |

### 伙伴头像（UI用）
格式: PNG 透明背景（圆形或方形均可）  
**生成尺寸**: 统一 512x512 像素，我会在 Godot 中显示为合适大小

| ID | 文件名 | 中文描述 | AI生成Prompt（**注意：每个prompt前必须加上面的【风格前缀】**） |
|----|--------|----------|--------------|
| PH01-PH10 | partner_head_01.png to partner_head_10.png | 对应10个伙伴的头像 | Same characters as above but bust/portrait view, head and shoulders only, friendly expressions, circular frame optional, warm soft colors, Animal Crossing style, pure white background #FFFFFF |

---

## 生成参数建议

**推荐工具**: Midjourney / DALL-E / Stable Diffusion

**通用参数模板**:
```
[上面的prompt] --no text, watermark, signature, ugly, deformed --ar 1:1 --v 6
```

**注意事项**:
1. **统一生成高分辨率**（1024x1024 或 512x512），我会用代码处理缩放和对齐
2. 生成后需要**去除背景**（保留透明 PNG）
3. 等角视角的贴图需要角度一致（45度）
4. 色彩风格要统一（参考动物森友会的柔和暖色调）
5. 不需要手动缩放，保持原始生成的高清质量

---

## 文件放置位置

所有资产放入 `assets/img/` 目录，使用上表中的文件名。
