import CoreGraphics
import SpriteKit

/// 与 `tools/export-png.mjs` 中 `PIXEL_SCALE` 一致：素材为 @3x 像素图，显示时换算为点。
enum AssetScale {
    static let pixel: CGFloat = 3

    static func pointsSize(from texture: SKTexture) -> CGSize {
        let px = texture.size()
        return CGSize(width: px.width / pixel, height: px.height / pixel)
    }

    static func sprite(named name: String, sizeInPoints: CGSize? = nil) -> SKSpriteNode {
        let texture = BundledTexture.texture(named: name)
        let node = SKSpriteNode(texture: texture)
        node.size = sizeInPoints ?? pointsSize(from: texture)
        return node
    }
}
