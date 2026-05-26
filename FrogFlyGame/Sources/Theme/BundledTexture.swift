import SpriteKit

/// 从 App bundle 根目录加载 PNG（与 `project.yml` resources 配置一致）。
enum BundledTexture {
    static func texture(named name: String) -> SKTexture {
        guard Bundle.main.path(forResource: name, ofType: "png") != nil else {
            fatalError("Missing \(name).png at app bundle root")
        }
        let texture = SKTexture(imageNamed: name)
        // 高清缩放时使用线性过滤，避免块状锯齿
        texture.filteringMode = .linear
        return texture
    }
}
