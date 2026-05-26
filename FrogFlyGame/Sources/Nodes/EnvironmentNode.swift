import SpriteKit

final class EnvironmentNode: SKNode {
    private let background = SKSpriteNode()

    override init() {
        super.init()
        zPosition = -100
        addChild(background)
    }

    required init?(coder: NSCoder) { nil }

    func layout(in size: CGSize) {
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.size = size
        apply(theme: Theme.current)
    }

    func apply(theme: Theme) {
        let name = theme == .light ? "bg_light" : "bg_dark"
        let tex = BundledTexture.texture(named: name)
        background.texture = tex
        // 背景铺满场景（逻辑点），纹理为 @3x 像素
        background.size = background.parent?.scene?.size
            ?? AssetScale.pointsSize(from: tex)
    }
}
