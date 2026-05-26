# 青蛙吃苍蝇 — SpriteKit iOS 重写实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 `yxmb/6` 的 H5「青蛙吃苍蝇」小游戏，用 Swift + SpriteKit 在 iOS 上完整复刻玩法、主题与持久化，并通过 XcodeGen 管理工程，保证资源在 `.app` bundle 根目录可访问。

**Architecture:** 单 App、多 `SKScene` 对应原 HTML 各 `.screen`；核心玩法集中在 `GameScene`；青蛙/苍蝇/背景用 `SKNode` 组合（首版以 `SKShapeNode` + 色值复刻 CSS，音频用 bundle 根目录 `zzsc.mp3`）；持久化用 `UserDefaults` 替代 `localStorage`。

**Tech Stack:** Swift 5.9+, SpriteKit, UIKit (`SKView` host), XcodeGen, xcodebuild 验证

---

## 0. 源码分析结论（必读）

### 0.1 技术栈澄清

| 用户描述 | 实际情况 |
|---------|---------|
| Cocos 小游戏 | **否**。本项目为 **HTML5 + 内联 CSS + 原生 JS**，无 Cocos 引擎、无图集、无 `.plist` 场景文件。 |
| 位图素材 | **几乎无**。视觉全部由 CSS 绘制；唯一二进制资源为根目录 **`zzsc.mp3`**。 |
| 逻辑入口 | `js/index.js`（约 387 行）+ `index.html`（结构 + 样式 + 屏幕 DOM） |

实现时应「复刻逻辑与视觉语义」，而非寻找 Cocos API 对应物。

### 0.2 文件结构

```
yxmb/6/
├── index.html          # DOM 结构、内联 CSS 动画、屏幕切换
├── js/
│   ├── index.js        # 全部游戏逻辑
│   └── prefixfree.min.js  # CSS 前缀兼容（iOS 不需要）
└── zzsc.mp3            # 背景音乐
```

### 0.3 屏幕与导航（`toggleScreen`）

| 原 class | 功能 | JS 入口 |
|---------|------|--------|
| `.screen.menu` | 主菜单：开始、设置、显示最高分 | `menu()`, `play()`, `settings()` |
| `.screen.game` | 游戏：HUD + 6 条苍蝇轨道 | `play()` |
| `.screen.win` | 结束：分数、最高分、新高分提示 | `win()`（倒计时为 0 触发） |
| `.screen.settings` | 白天/晚上主题、音乐开关 | `settings()`, `toggleTheme()`, `toggleMusic()` |
| `.screen.scoreboard` | Top 10 排行榜 | `scoreboard()`（HTML 有，菜单未链入，建议 iOS 设置页或菜单增加入口） |

### 0.4 游戏状态

```javascript
state = { time: 30, score: 0 }  // play() 时重置
```

- **计时器：** `setInterval` 每秒 `time--`，`time <= 0` → `win()`（非「吃完所有苍蝇」胜利）。
- **计分：** 击中苍蝇 `score()` 默认 +1。
- **持久化（localStorage）：**
  - `theme`: `"light"` | `"dark"`（默认 light）
  - `scores`: JSON 数组，最多保留 10 条，降序

### 0.5 核心玩法 — 苍蝇出现（`peep`）

- 6 个 `.path`（`data-id` 0–5），初始在屏幕左右外侧（CSS `translateX(±100%)`）。
- `peep()`：
  1. `getRandomTime(600, 1200)` ms 停留时间
  2. `getRandomPath()` 随机选轨，**避开** `lastPath` 与 `is-hidden` 轨道
  3. 添加 `is-active` → 苍蝇滑入可视区（odd 轨 `-20%`，even 轨 `+20%`）
  4. 超时移除 `is-active`；若 `playing` 则递归 `peep()`
- `play()` 启动时连续调用 **4 次** `peep()`，并行多轨。

### 0.6 核心玩法 — 吐舌（`shoot`）

- 全局 `click` / `touchstart` 触发（非仅苍蝇区域）。
- 流程：
  1. `eyesFollow` 更新瞳孔
  2. 舌根坐标 + 触点 → `getAngle` + `getHeight`（欧氏距离）
  3. `angle` 在 (0°, 180°) 时加 `is-shooting-down`（嘴/舌 z-order 变化）
  4. 设置 `tongue` 的 `height` 与 `rotate(angle + 90 deg)`
  5. `player` 加 `is-active` 触发 CSS 动画（身体、腿、嘴、舌、死苍蝇显隐）

**SpriteKit 映射：** 舌为 `SKNode` 锚点在蛙嘴，用 `zRotation` + `yScale` 或子节点 `position.y` 拉伸；动画用 `SKAction` 序列替代 CSS keyframes。

### 0.7 核心玩法 — 击中（`hit`）

- 绑定在 `.target`（苍蝇热区）上。
- 条件：`e.isTrusted` 且轨道 id 不在 `hidden`。
- 效果：
  - 舌上死苍蝇动画（`is-active` / `is-active2` 交替）
  - 轨道 `is-hidden`，id 入 `hidden` 队列
  - **1 秒后** `shift` 最早 hidden id，恢复轨道
  - `score()`

**碰撞实现建议：** `GameScene` 中在 `shoot` 动画峰值帧用 `CGRect` 或 `SKPhysicsBody` 检测舌端与活跃 `FlyNode`；或保留「点中苍蝇节点」逻辑（`nodes(at:)` 含 `FlyNode` 且轨道 `isActive`）。

### 0.8 眼睛跟随（`eyesFollow` / `moveEye`）

- 瞳孔在眼眶内，超出半径则钳制在圆边缘（`atan2`）。
- 每帧/每次触摸更新即可。

### 0.9 主题（`toggleTheme`）

- `body.light` / `body.dark` 切换大量 CSS 颜色（天空、山、水、蛙、苍蝇等）。
- iOS：定义 `Theme` enum + `ThemeColors` 结构体，切换时递归更新场景节点 `fillColor` / `texture` / 子节点。

### 0.10 音频

- `<audio id="music" src="zzsc.mp3">`，`toggleMusic` 播放/暂停并重置进度。
- iOS：`AVAudioPlayer` 或 `SKAction.playSoundFileNamed`，路径 **`Bundle.main.url(forResource: "zzsc", withExtension: "mp3")`**（要求文件在 bundle **根目录**）。

---

## 1. 目标 iOS 工程结构

```
FrogFlyGame/                    # 新建 iOS 工程根目录（可与 H5 同级或子目录 ios/）
├── project.yml                 # XcodeGen
├── README.md
├── progress.md
├── Sources/
│   ├── App/
│   │   ├── AppDelegate.swift
│   │   └── GameViewController.swift    # SKView + 首场景 MenuScene
│   ├── Scenes/
│   │   ├── MenuScene.swift
│   │   ├── GameScene.swift
│   │   ├── WinScene.swift
│   │   ├── SettingsScene.swift
│   │   └── ScoreboardScene.swift
│   ├── Nodes/
│   │   ├── FrogNode.swift
│   │   ├── FlyNode.swift
│   │   ├── FlyLaneNode.swift
│   │   └── EnvironmentNode.swift
│   ├── Systems/
│   │   ├── GameState.swift
│   │   ├── PeepScheduler.swift
│   │   ├── TongueController.swift
│   │   └── EyeController.swift
│   ├── Services/
│   │   ├── StorageService.swift        # UserDefaults
│   │   └── AudioService.swift
│   └── Theme/
│       └── Theme.swift
├── Resources/                  # 仅作 XcodeGen 输入目录；打包后文件须在 bundle 根
│   └── zzsc.mp3
└── scripts/
    └── verify_bundle_resources.sh
```

---

## 2. XcodeGen 与 bundle 根目录资源（关键约束）

### 2.1 `project.yml` 要点

```yaml
name: FrogFlyGame
options:
  bundleIdPrefix: com.yxmb
  deploymentTarget:
    iOS: "15.0"
targets:
  FrogFlyGame:
    type: application
    platform: iOS
    sources:
      - path: Sources
    resources:
      # 逐个列出文件，禁止使用 folder reference / folder type
      - path: Resources/zzsc.mp3
        buildPhase: resources
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.yxmb.frogfly
        SWIFT_VERSION: "5.0"
        TARGETED_DEVICE_FAMILY: "1,2"
        INFOPLIST_KEY_UILaunchStoryboardName: ""
        GENERATE_INFOPLIST_FILE: YES
```

**禁止：** `resources: - path: Resources` 且 `type: folder`（会在 `.app/Resources/` 或子目录嵌套）。

**若后续增加 PNG：** 每个文件单独 `- path: Resources/foo.png`，保持扁平。

### 2.2 资源加载约定

```swift
// AudioService.swift
guard let url = Bundle.main.url(forResource: "zzsc", withExtension: "mp3") else {
    assertionFailure("zzsc.mp3 must exist at bundle root")
    return
}
```

### 2.3 构建后验证（每个资源相关 Task 必须执行）

```bash
cd FrogFlyGame
xcodegen generate
xcodebuild -scheme FrogFlyGame -destination 'platform=iOS Simulator,name=iPhone 16' -configuration Debug build

APP=$(find ~/Library/Developer/Xcode/DerivedData -name 'FrogFlyGame.app' -path '*/Build/Products/*' | head -1)
echo "APP=$APP"
ls -la "$APP" | grep -E 'zzsc\.mp3|\.png'
# 期望：$APP/zzsc.mp3 存在，且不存在 $APP/Resources/zzsc.mp3

test -f "$APP/zzsc.mp3" && echo "OK: mp3 at bundle root" || echo "FAIL: wrong path"
```

可将上述逻辑写入 `scripts/verify_bundle_resources.sh` 并在 README 中引用。

---

## 3. 逻辑 → SpriteKit 映射表

| 原 JS | SpriteKit 实现 |
|-------|----------------|
| `paths` / `is-active` | `FlyLaneNode` × 6，`show()`/`hide()` 用 `SKAction.moveBy` |
| `peep()` | `PeepScheduler`：`DispatchWorkItem` 或 `SKAction.sequence` |
| `shoot()` | `TongueController.shoot(to: CGPoint)` |
| `hit()` | 苍蝇节点 `isUserInteractionEnabled` 或物理检测 + `GameState` |
| `hidden` 队列 | `[Int]` + 1s 后 `respawnLane(id:)` |
| `startTimer()` | `Timer` 或 `update(_:)` 累计 `dt` |
| `toggleTheme()` | `ThemeManager.apply(.light/.dark)` |
| `localStorage` | `StorageService` → `UserDefaults` |
| CSS 青蛙/苍蝇 | `FrogNode` / `FlyNode` 组合 `SKShapeNode`（颜色见 `index.html` `.light`/`.dark`） |

### 3.1 颜色常量（从 CSS 提取，实现时照抄）

| 元素 | light | dark |
|------|-------|------|
| 天空 | `#aedef7` | `#002` |
| 山 | `#a4c18b` | `#0a0a2a` |
| 水 | `#5f96d5` | `#0f0f2f` |
| 蛙身 | `#9fb761` | `#7f9761` |
| 蛙腿 | `#718644` | `#516644` |
| 苍蝇身 | `#000` | `#000` |

### 3.2 布局比例

- 原游戏使用 `vh`/`em` 响应式；iOS 以 `scene.size` 为基准，蛙在 **底部中央**（原 `bottom: 2em`），6 轨为 **上半屏 2×3 网格**（原 `.flies` flex 50% 宽）。

### 3.3 坐标系注意

- Web：`getAngle` 使用屏幕坐标，`rotate(angle + 90)`。
- SpriteKit：Y 轴向上，舌旋转需 **测试后校准** `angle + π/2` 符号。

---

## 4. 分步实现任务

### Task 1: 文档与工程脚手架

**Files:**
- Create: `FrogFlyGame/README.md`
- Create: `FrogFlyGame/progress.md`
- Create: `FrogFlyGame/project.yml`
- Create: `FrogFlyGame/scripts/verify_bundle_resources.sh`

- [ ] **Step 1:** 复制 `zzsc.mp3` 到 `FrogFlyGame/Resources/zzsc.mp3`
- [ ] **Step 2:** 编写 `README.md`（含：原 H5 说明、XcodeGen 生成步骤、运行、资源验证命令）
- [ ] **Step 3:** 编写 `progress.md` 初始模板（阶段 checklist，见文末模板）
- [ ] **Step 4:** 编写 `project.yml`（见 §2.1）
- [ ] **Step 5:** 运行 `xcodegen generate` 确认无报错

---

### Task 2: App 壳与场景路由

**Files:**
- Create: `Sources/App/AppDelegate.swift`
- Create: `Sources/App/GameViewController.swift`
- Create: `Sources/Scenes/MenuScene.swift`

- [ ] **Step 1:** `GameViewController` 全屏 `SKView`，`presentScene(MenuScene(size: view.bounds.size))`
- [ ] **Step 2:** `MenuScene` 显示标题、「开始游戏」「游戏设置」、`SKLabelNode` 显示 `StorageService.bestScore`
- [ ] **Step 3:** 按钮用 `SKSpriteNode(color:size:)` 或 `SKLabelNode` + `touchBegan` 命中测试
- [ ] **Step 4:** `xcodebuild` 编译通过

---

### Task 3: 持久化与主题

**Files:**
- Create: `Sources/Services/StorageService.swift`
- Create: `Sources/Theme/Theme.swift`
- Create: `Sources/Scenes/SettingsScene.swift`

- [ ] **Step 1:** `StorageService` 实现 `theme`、`scores`（最多 10，降序插入）、`saveScore(_:)`
- [ ] **Step 2:** `SettingsScene`：白天/晚上切换写回 `UserDefaults`
- [ ] **Step 3:** 音乐按钮占位，Task 8 接 `AudioService`
- [ ] **Step 4:** 更新 `progress.md` — 标记「持久化/设置」完成

---

### Task 4: 背景环境

**Files:**
- Create: `Sources/Nodes/EnvironmentNode.swift`

- [ ] **Step 1:** 天空矩形 + 渐变可用两层 `SKSpriteNode` 近似
- [ ] **Step 2:** 山、水、月亮/星星（dark 主题显示）
- [ ] **Step 3:** `EnvironmentNode.apply(theme:)` 切换配色
- [ ] **Step 4:** 点击天空不拦截游戏（`isUserInteractionEnabled = false`）

---

### Task 5: 青蛙节点（静态 + 眼动）

**Files:**
- Create: `Sources/Nodes/FrogNode.swift`
- Create: `Sources/Systems/EyeController.swift`

- [ ] **Step 1:** 身体、腿、眼、嘴、舌（舌 `zPosition` 分层，`is-shooting-down` 时调整）
- [ ] **Step 2:** `EyeController.update(lookAt: CGPoint)` 移植 `moveEye` 数学
- [ ] **Step 3:** 在 `GameScene` 中 `touchesMoved` / `touchesBegan` 驱动眼动

---

### Task 6: 苍蝇轨道与 Peep 调度

**Files:**
- Create: `Sources/Nodes/FlyNode.swift`
- Create: `Sources/Nodes/FlyLaneNode.swift`
- Create: `Sources/Systems/PeepScheduler.swift`
- Create: `Sources/Systems/GameState.swift`

- [ ] **Step 1:** 6 条 `FlyLaneNode` 布局（id 0–5）
- [ ] **Step 2:** `PeepScheduler` 实现 `getRandomPath` 排除逻辑 + 600–1200ms
- [ ] **Step 3:** `GameScene.startGame()` 重置 state 并 **连续 schedule 4 次** peep
- [ ] **Step 4:** 苍蝇飞入/飞出 `SKAction` 对应 CSS `translateX`

---

### Task 7: 吐舌、击中、计分

**Files:**
- Create: `Sources/Systems/TongueController.swift`
- Modify: `Sources/Scenes/GameScene.swift`

- [ ] **Step 1:** `TongueController.shoot(to:)` 计算角度、长度、下射标志
- [ ] **Step 2:** 舌动画 `SKAction` 序列（伸出/缩回），时长约 0.25s 对齐 CSS
- [ ] **Step 3:** 击中：隐藏轨道、分数 +1、1s 后 `respawnLane`
- [ ] **Step 4:** 舌上死苍蝇短暂显示（交替两种动画可选做简化为一种）
- [ ] **Step 5:** HUD：`SKLabelNode` 显示 time / score

---

### Task 8: 计时、结束场景、音频

**Files:**
- Create: `Sources/Scenes/WinScene.swift`
- Create: `Sources/Services/AudioService.swift`
- Modify: `Sources/Scenes/GameScene.swift`

- [ ] **Step 1:** 1s 计时器递减，`time <= 0` → 转 `WinScene` 并传入 `score`
- [ ] **Step 2:** `WinScene` 保存分数、新高分提示、「再玩一次」「返回菜单」
- [ ] **Step 3:** `AudioService` 从 bundle 根加载 `zzsc.mp3`，设置页开关
- [ ] **Step 4:** 运行 `scripts/verify_bundle_resources.sh` **必须通过**

---

### Task 9: 记分牌与打磨

**Files:**
- Create: `Sources/Scenes/ScoreboardScene.swift`

- [ ] **Step 1:** 展示 Top 10（不足补 `-`）
- [ ] **Step 2:** 菜单或设置增加「记分牌」入口（补齐原 HTML 未链接功能）
- [ ] **Step 3:** 安全区 / 横竖屏：建议仅竖屏 `UISupportedInterfaceOrientations`
- [ ] **Step 4:** 真机测试触摸与舌角度
- [ ] **Step 5:** 更新 `progress.md` 为 100%，README 补充截图占位说明

---

### Task 10: 验收清单

- [ ] 30 秒倒计时结束进入结算
- [ ] 随机轨道、不重复 `lastPath`、hidden 1s 复活
- [ ] 击中加分，排行榜最多 10 条
- [ ] 白天/晚上主题切换生效
- [ ] 音乐可开关
- [ ] `zzsc.mp3` 在 `.app` **根目录**，`Bundle.main.url(forResource:withExtension:)` 成功
- [ ] `xcodebuild` Debug 构建无错误

---

## 5. `progress.md` 初始模板（复制到 `FrogFlyGame/progress.md`）

```markdown
# 青蛙吃苍蝇 — SpriteKit 改造进度

| 阶段 | 状态 | 说明 |
|------|------|------|
| 工程脚手架 / XcodeGen | ⬜ | project.yml、xcodegen |
| App 壳 / MenuScene | ⬜ | |
| Storage + Settings | ⬜ | UserDefaults、主题 |
| EnvironmentNode | ⬜ | 背景 |
| FrogNode + 眼动 | ⬜ | |
| FlyLane + Peep | ⬜ | |
| 吐舌 + 击中 + HUD | ⬜ | |
| 计时 + WinScene | ⬜ | |
| 音频 + bundle 验证 | ⬜ | zzsc.mp3 根目录 |
| Scoreboard + 打磨 | ⬜ | |

## 变更日志
- YYYY-MM-DD: 项目启动
```

---

## 6. 风险与决策

| 项 | 说明 | 建议 |
|----|------|------|
| 无位图素材 | CSS 绘制 | 首版 `SKShapeNode`；后续可导出 PNG 仍放 bundle 根 |
| 非 Cocos | 用户认知偏差 | README 注明来源为 H5，避免找错引擎 API |
| 舌碰撞精度 | CSS 动画与点击分离 | 以苍蝇节点 hitTest 为主，舌动画为辅 |
| 资源子目录 | XcodeGen folder reference | 仅逐文件 `resources` 列表 |

---

## 7. 预估工期

| 阶段 | 时间 |
|------|------|
| Task 1–3 脚手架 + 菜单 + 存储 | 0.5–1 天 |
| Task 4–7 场景 + 玩法核心 | 2–3 天 |
| Task 8–10 音频 + 验收打磨 | 1 天 |
| **合计** | **约 4–5 人天** |

---

## Spec 自检

| 要求 | 对应 Task |
|------|-----------|
| 参考原素材与逻辑 | §0 分析 + Task 4–7 映射 |
| XcodeGen | Task 1 |
| bundle 根目录资源 + 验证 | §2 + Task 8 Step 4 |
| README.md | Task 1 |
| progress.md | Task 1 + 各 Task 更新 |
