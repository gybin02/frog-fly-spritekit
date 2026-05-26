# 青蛙吃苍蝇 — SpriteKit 改造进度

| 阶段 | 状态 | 说明 |
|------|------|------|
| 工程脚手架 / XcodeGen | ✅ | project.yml、xcodegen |
| App 壳 / MenuScene | ✅ | |
| Storage + Settings | ✅ | UserDefaults、主题 |
| EnvironmentNode | ✅ | 背景 |
| FrogNode + 眼动 | ✅ | |
| FlyLane + Peep | ✅ | |
| 吐舌 + 击中 + HUD | ✅ | |
| 计时 + WinScene | ✅ | |
| 音频 + bundle 验证 | ✅ | zzsc.mp3 在 bundle 根目录 |
| Scoreboard + 打磨 | ✅ | |

## 变更日志

- 2026-05-26: 完成 SpriteKit 初版实现，xcodebuild 通过，bundle 资源验证通过
- 2026-05-26: H5 CSS 导出 PNG（`tools/export-png.mjs`），iOS 改用 SKSpriteNode 贴图 UI
- 2026-05-26: 舌头改为 `TongueNode` 矢量（对齐 H5 CSS，避免 PNG 拉伸）；README 更新
