使用 `/godogen` 从自然语言描述生成或更新此游戏。
全部使用中文
注意类型推断,防止 Cannot infer the type
不要通过脚本修改界面,尽量使用2d场景编辑方便手动修改

视觉质量是最高优先级。常见失败案例：
- 生成详细图片然后缩放到瓦片大小 —— 细节会变得微小而笨拙。应生成适合目标尺寸的形状。
- 在需要单张高质量手绘背景的地方使用平铺纹理
- 对火焰、烟雾或水使用精灵图集，而非程序化粒子或着色器

# 状态更新

当频道已连接时（Telegram、Slack 等），通过 `reply` 广播进度。如果频道支持文件附件，使用绝对路径包含截图和视频。

## godogen 编排器

1. 创建 PLAN.md 后：`reply` 发送计划摘要，附上 `reference.png`。
2. 每个任务完成后：`reply` 发送任务摘要和视觉 QA 判定（通过/失败、关键问题、触发的重建），附上最佳截图。即使通过也绝不跳过判定。
3. 所有任务完成后：`reply` 发送最终摘要，附上最终视频（<50MB）。

# 项目结构

运行 `/godogen` 后，游戏项目遵循以下布局：

```
project.godot          # Godot 配置：视口、输入映射、自动加载
reference.png          # 视觉目标 —— 美术风格参考图
STRUCTURE.md           # 架构参考：场景、脚本、信号
PLAN.md                # 任务 DAG —— 每个任务的目标/需求/验证/状态
ASSETS.md              # 资源清单，包含美术风格和路径
MEMORY.md              # 任务执行中积累的发现
scenes/
  build_*.gd           # 无头场景构建器（生成 .tscn）
  *.tscn               # 编译后的场景
scripts/*.gd           # 运行时脚本
test/
  test_task.gd         # 每个任务的视觉测试工具（每个任务都会覆盖）
  presentation.gd      # 最终电影级视频脚本
assets/                # gitignore —— img/*.png, glb/*.glb
screenshots/           # gitignore —— 每个任务的帧
visual-qa/*.md         # Gemini 视觉 QA 报告
```

工作目录是项目根目录。永远不要 `cd` —— 对所有命令使用相对路径。

## 限制

- 不支持音频
- 不支持动画 GLB —— 仅静态模型
