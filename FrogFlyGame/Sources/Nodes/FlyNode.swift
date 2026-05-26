import SpriteKit

final class FlyNode: SKNode {
    override init() {
        super.init()
        name = "fly"
        let tex = BundledTexture.texture(named: "fly")
        let sprite = SKSpriteNode(texture: tex)
        sprite.size = AssetScale.pointsSize(from: tex)
        addChild(sprite)
    }

    required init?(coder: NSCoder) { nil }
}
