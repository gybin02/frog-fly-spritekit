import SpriteKit

/// 复刻 H5 `.tongue` + `.tongue-inner`：裁剪盒增高 + 矢量舌体（非位图拉伸）。
///
/// H5 要点：
/// - 外层 `overflow:hidden`，`height` = 触距
/// - 内层圆角矩形随容器拉高（CSS 矢量）
/// - `@keyframes shoot`：`translateY(105%) → 0 → 105%`
final class TongueNode: SKNode {
    private let clip = SKCropNode()
    private let maskBar = SKSpriteNode(color: .white, size: .zero)
    private let innerRoot = SKNode()
    private let body = SKShapeNode()
    private let tip = SKShapeNode()
    private let flyHolder = SKNode()

    private var theme: Theme = .light
    private var currentReach: CGFloat = 0

    override init() {
        super.init()

        maskBar.anchorPoint = CGPoint(x: 0.5, y: 0)
        clip.maskNode = maskBar
        clip.addChild(innerRoot)
        addChild(clip)

        body.strokeColor = .black
        body.lineWidth = 1
        innerRoot.addChild(body)

        tip.strokeColor = .black
        tip.lineWidth = 1
        innerRoot.addChild(tip)

        innerRoot.addChild(flyHolder)
        isHidden = true
    }

    required init?(coder: NSCoder) { nil }

    func apply(theme: Theme) {
        self.theme = theme
        body.fillColor = theme.tongueColor
        tip.fillColor = theme.tongueColor
    }

    func reset() {
        isHidden = true
        currentReach = 0
        maskBar.size = CGSize(width: AssetLayout.tongueWidth, height: 0)
        innerRoot.position = .zero
        rebuildShapes(height: 0)
    }

  /// `reach`：舌头伸出长度（点），与 H5 `tongue.style.height` 一致
    func shoot(reach: CGFloat, hitFly: Bool, fly: SKNode?) {
        let height = max(reach, AssetLayout.tongueMinHeight)
        currentReach = height
        isHidden = false

        rebuildShapes(height: height)

        maskBar.size = CGSize(width: AssetLayout.tongueWidth, height: 0)
        let slideOffset = height * 1.05
        innerRoot.position = CGPoint(x: 0, y: -slideOffset)

        flyHolder.removeAllChildren()
        if hitFly, let fly {
            fly.position = CGPoint(x: 0, y: height - 10)
            flyHolder.addChild(fly)
        }

        clip.removeAllActions()
        innerRoot.removeAllActions()

        let growMask = SKAction.customAction(withDuration: 0.12) { [height] node, elapsed in
            guard let crop = node as? SKCropNode,
                  let bar = crop.maskNode as? SKSpriteNode else { return }
            let t = min(elapsed / 0.12, 1)
            bar.size.height = height * t
        }

        let slideOut = SKAction.move(to: .zero, duration: 0.12)
        slideOut.timingMode = .easeOut

        let slideIn = SKAction.move(to: CGPoint(x: 0, y: -slideOffset), duration: 0.13)
        slideIn.timingMode = .easeIn

        let finish = SKAction.run { [weak self] in
            self?.reset()
        }

        clip.run(growMask)
        innerRoot.run(.sequence([slideOut, slideIn, finish]))
    }

    private func rebuildShapes(height: CGFloat) {
        let w = AssetLayout.tongueWidth
        guard height > 1 else {
            body.path = nil
            tip.path = nil
            return
        }

        let bodyRect = CGRect(x: -w / 2, y: 0, width: w, height: height)
        body.path = CGPath(
            roundedRect: bodyRect,
            cornerWidth: w * 0.45,
            cornerHeight: min(w * 0.35, height * 0.35),
            transform: nil
        )

        let tipR = min(w * 0.22, height * 0.22)
        tip.path = CGPath(ellipseIn: CGRect(x: -tipR, y: height - tipR * 0.5, width: tipR * 2, height: tipR * 2), transform: nil)
    }
}
