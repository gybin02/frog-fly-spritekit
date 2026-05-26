# 青蛙吃苍蝇 (SpriteKit)

![游戏效果图](docs/game-preview.png)

*展示图由 **`replicate-image`** CLI 生成（AI 概念图，非实机截图）。*

基于同级目录 H5 原版（`../index.html` + `js/index.js`）用 Swift + SpriteKit 重写的 iOS 版本。

## 原项目说明

- 原版为纯 H5，**非 Cocos**；视觉由 **CSS 绘制**，逻辑在 `js/index.js`
- 音频：`zzsc.mp3`（须位于 App bundle **根目录**）

## 渲染策略总览（PNG + 矢量）

| 元素 | iOS 实现 | 原因 |
|------|----------|------|
| 背景、青蛙身体、苍蝇、瞳孔 | **PNG**（`SKSpriteNode`） | 形状固定，适合位图 |
| **舌头** | **`TongueNode` 矢量**（`SKShapeNode` + `SKCropNode`） | H5 舌头是 CSS 圆角矢量 + 裁剪，**拉伸 PNG 会变形** |
| HUD / 按钮 | `SKLabelNode` + 简单形状 | 文字清晰 |

### 为什么舌头不用 PNG？

H5 吐舌**不是**把一张图片拉高，而是：

1. 外层 `.tongue`：`overflow: hidden`，`height = 触点到嘴的距离`
2. 内层 `.tongue-inner`：`border-radius` 圆角矩形，随容器高度变化（**矢量**）
3. 动画 `@keyframes shoot`：`translateY(105%) → 0 → 105%`（在裁剪盒内滑出）

若 iOS 用 `tongue_*.png` 并改 `size.height`，整张位图会被拉伸，舌尖变椭圆、边缘模糊。

**当前方案**：`TongueNode.swift` 复刻上述三层逻辑；`Resources/tongue_*.png` 仅作导出参考，**运行时不用**。

---

## 精准还原 UI（位图部分）

### 1. 高清导出 @3x

`../tools/export-png.mjs` 使用 Playwright：

| 设置 | 作用 |
|------|------|
| `deviceScaleFactor: 3` | Retina 像素（如青蛙 378×567px → 显示 126×189pt） |
| 固定 `font-size: 21.1px` | 等同 `2.5vh @ 844px` |
| 视口 `390×844` | 与 iOS 逻辑分辨率一致 |
| 隐藏 `.pupil` 再导青蛙 | 瞳孔由 iOS 叠加 |

```bash
cd ../tools && npm install && node export-png.mjs
```

### 2. 显示尺寸（`AssetScale`）

bundle 内 PNG **无 `@3x` 后缀**时，需手动换算：

```swift
sprite.size = AssetScale.pointsSize(from: texture) // 像素 ÷ 3
```

### 3. 眼眶坐标（`AssetLayout`）

导出脚本测量 DOM，生成 `Sources/Theme/AssetLayout.swift`（勿手改）。瞳孔叠加在 `frog_*.png` 上，由 `FrogNode.updateEyes` 驱动。

### 4. 运行时使用的位图

| 文件 | 用途 |
|------|------|
| `bg_light/dark.png` | 全屏背景 |
| `frog_light/dark.png` | 青蛙（无瞳孔） |
| `fly.png` | 苍蝇 |
| `pupil.png` | 可动瞳孔 |
| `zzsc.mp3` | 背景音乐 |
| `tongue_*.png` | **仅导出参考，运行时不加载** |

---

## 环境要求

- macOS + Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.x

## 生成与运行

```bash
cd FrogFlyGame
xcodegen generate
open FrogFlyGame.xcodeproj
```

## 命令行构建

```bash
xcodegen generate
xcodebuild -scheme FrogFlyGame \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

## 验证 bundle 资源

```bash
./scripts/verify_bundle_resources.sh
```

所有 PNG/mp3 须在 `FrogFlyGame.app/` **根目录**，不可嵌套在 `Resources/` 子文件夹。

## 项目结构

```
Sources/
  App/           # AppDelegate、GameViewController、ScenePresenter
  Scenes/        # Menu / Game / Win / Settings / Scoreboard
  Nodes/
    EnvironmentNode.swift   # 背景 PNG
    FrogNode.swift          # 青蛙 PNG + 瞳孔 + 调用 TongueNode
    TongueNode.swift        # 舌头矢量（对齐 H5 CSS）
    FlyNode.swift / FlyLaneNode.swift
  Systems/       # GameState、PeepScheduler
  Services/      # StorageService、AudioService
  Theme/         # Theme、AssetScale、AssetLayout、BundledTexture
Resources/       # 打包至 .app 根目录
scripts/         # verify_bundle_resources.sh
../tools/export-png.mjs
```

---

## 实现逻辑

### 架构

```
GameViewController (SKView)
  └── ScenePresenter
        ├── MenuScene / GameScene / WinScene
        ├── SettingsScene / ScoreboardScene
```

- **数据**：`StorageService` ← H5 `localStorage`
- **游戏循环**：`GameScene` + `PeepScheduler` + `FrogNode`

### H5 → iOS 对照

| H5 | iOS |
|----|-----|
| `play()` / `peep()` | `GameScene` + `PeepScheduler` |
| `shoot(e)` | `FrogNode.shoot` → `TongueNode.shoot` |
| `hit(e)` | `GameScene.registerHit` |
| `moveEye` | `FrogNode.updateEyes` + `pupil.png` |
| `toggleTheme` | `Theme` + 换 `bg_*` / `frog_*` |
| `toggleMusic` | `AudioService` |

### 吐舌 — `TongueNode`（对齐 H5 CSS）

| H5 | iOS |
|----|-----|
| `.tongue { height: Npx; overflow:hidden }` | `SKCropNode` + `maskBar` 高度 0 → reach |
| `.tongue-inner` 圆角矩形 | `SKShapeNode` `body`，按 reach 重绘 path |
| `:before` 舌尖圆 | `SKShapeNode` `tip` |
| `@keyframes shoot` translateY | `innerRoot` 自 `-reach×1.05` 滑到 0 再收回 |
| `tongue.style.transform rotate` | `tonguePivot.zRotation` |

伸出长度：`min(触距, 屏高×36%, 蛙高×2.4)`，宽度固定 `4em`（`AssetLayout.tongueWidth`）。

### 眼睛跟随

- `frog_*.png` 不含瞳孔
- `pupil.png` 置于 `SKCropNode` 圆遮罩内
- 坐标来自 `AssetLayout`（DOM 测量）

### 资源打包（XcodeGen）

```yaml
sources:
  - path: Sources
  - path: Resources/zzsc.mp3
    buildPhase: resources
  - path: Resources/frog_light.png
    buildPhase: resources
  # 每个文件单独列出，禁止 folder reference
```

---

## 玩法

- 30 秒倒计时，点击吐舌击中苍蝇得分
- 6 轨随机苍蝇，出现 0.6–1.2 秒
- 白天/晚上主题、背景音乐、Top 10 本地榜

## 关键源文件

| 文件 | 职责 |
|------|------|
| `GameScene.swift` | 主循环、触摸、HUD |
| `TongueNode.swift` | 舌头矢量与 H5 动画 |
| `FrogNode.swift` | 青蛙 PNG、瞳孔、吐舌入口 |
| `PeepScheduler.swift` | 苍蝇调度 |
| `AssetLayout.swift` | 眼眶/舌头布局常量（自动生成） |
| `export-png.mjs` | 位图导出与布局测量 |

进度见 [`progress.md`](progress.md)，计划见 [`../docs/plans/2026-05-26-spritekit-frog-game.md`](../docs/plans/2026-05-26-spritekit-frog-game.md).

---

## AI 效果图（`replicate-image`）

本仓库 README 展示图与后续 **AI 图片** 统一使用 CLI **`replicate-image`**（非 `replicate-cli`）：

```bash
export REPLICATE_API_TOKEN='r8_...'
# 安装：在 screenshot_cli 仓库执行 pip install -e .

./scripts/generate_readme_image.sh
# 或手动：
replicate-image "提示词" medium docs/game-preview.png --aspect-ratio 2:3
```

| 参数 | 说明 |
|------|------|
| `quality` | `low` / `medium`（默认脚本用 `medium`） |
| `--aspect-ratio` | 竖屏游戏推荐 `2:3` |
| 输出 | `docs/game-preview.png`（已纳入 Git，供 GitHub README 显示） |
