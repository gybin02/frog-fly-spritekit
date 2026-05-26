import SpriteKit

/// 青蛙身体用 PNG；舌头用 `TongueNode` 矢量（对齐 H5，避免位图拉伸）。
final class FrogNode: SKNode {
    private let frogSprite = SKSpriteNode()
    private let leftEyeClip = SKCropNode()
    private let rightEyeClip = SKCropNode()
    private let leftPupil = SKSpriteNode()
    private let rightPupil = SKSpriteNode()
    private let tonguePivot = SKNode()
    private let tongue = TongueNode()
    private let tongueFly = FlyNode()

    private var eyeRadius: CGFloat { AssetLayout.eyeRadius }
    private var pupilRadius: CGFloat { AssetLayout.pupilRadius }
    private var currentTheme: Theme = .light

    override init() {
        super.init()
        zPosition = 200

        frogSprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        addChild(frogSprite)

        setupEye(leftEyeClip, pupil: leftPupil, center: AssetLayout.leftEyeCenter)
        setupEye(rightEyeClip, pupil: rightPupil, center: AssetLayout.rightEyeCenter)

        tonguePivot.position = CGPoint(x: 0, y: AssetLayout.tongueMouthY)
        tonguePivot.zPosition = 15
        frogSprite.addChild(tonguePivot)
        tonguePivot.addChild(tongue)

        apply(theme: .light)
    }

    required init?(coder: NSCoder) { nil }

    func layout(scale: CGFloat) {
        frogSprite.setScale(scale)
        tonguePivot.position = CGPoint(x: 0, y: AssetLayout.tongueMouthY * scale)
    }

    func apply(theme: Theme) {
        currentTheme = theme
        let suffix = theme == .light ? "light" : "dark"
        let frogTex = BundledTexture.texture(named: "frog_\(suffix)")
        frogSprite.texture = frogTex
        frogSprite.size = AssetScale.pointsSize(from: frogTex)
        tongue.apply(theme: theme)
    }

    func tongueAnchor(in scene: SKScene) -> CGPoint {
        frogSprite.convert(tonguePivot.position, to: scene)
    }

    func updateEyes(lookingAt scenePoint: CGPoint, in scene: SKScene) {
        movePupil(toward: scenePoint, eyeCenter: AssetLayout.leftEyeCenter, pupil: leftPupil, in: scene)
        movePupil(toward: scenePoint, eyeCenter: AssetLayout.rightEyeCenter, pupil: rightPupil, in: scene)
    }

    func shoot(to scenePoint: CGPoint, in scene: SKScene, hitFly: Bool) {
        let anchor = tongueAnchor(in: scene)
        let dx = scenePoint.x - anchor.x
        let dy = scenePoint.y - anchor.y
        let angle = atan2(dy, dx)
        let distance = hypot(dx, dy)
        let reach = min(distance, AssetLayout.tongueMaxReach(sceneHeight: scene.size.height))

        tonguePivot.zRotation = angle - .pi / 2

        run(
            .sequence([
                .moveBy(x: 0, y: 12, duration: 0.12),
                .moveBy(x: 0, y: -12, duration: 0.13),
            ]),
            withKey: "shoot"
        )

        var flyNode: SKNode?
        if hitFly {
            tongueFly.isHidden = false
            tongueFly.alpha = 1
            flyNode = tongueFly
        }

        tongue.shoot(reach: reach, hitFly: hitFly, fly: flyNode)

        if hitFly {
            tongueFly.removeAllActions()
            tongueFly.run(.sequence([
                .wait(forDuration: 0.12),
                .fadeIn(withDuration: 0.05),
                .wait(forDuration: 0.08),
                .fadeOut(withDuration: 0.05),
                .run { [weak self] in self?.tongueFly.isHidden = true },
            ]))
        }
    }

    private func setupEye(_ clip: SKCropNode, pupil: SKSpriteNode, center: CGPoint) {
        let mask = SKShapeNode(circleOfRadius: eyeRadius)
        mask.fillColor = .white
        mask.strokeColor = .clear
        clip.maskNode = mask
        clip.position = center
        clip.zPosition = 20

        pupil.texture = BundledTexture.texture(named: "pupil")
        scalePupil(pupil)
        clip.addChild(pupil)
        frogSprite.addChild(clip)
    }

    private func scalePupil(_ pupil: SKSpriteNode) {
        guard let tex = pupil.texture else { return }
        pupil.size = AssetScale.pointsSize(from: tex)
        let target = pupilRadius * 2
        let maxDim = max(pupil.size.width, pupil.size.height)
        if maxDim > 0 {
            pupil.setScale(target / maxDim)
        }
    }

    private func movePupil(
        toward scenePoint: CGPoint,
        eyeCenter: CGPoint,
        pupil: SKNode,
        in scene: SKScene
    ) {
        let centerInScene = frogSprite.convert(eyeCenter, to: scene)
        var dx = scenePoint.x - centerInScene.x
        var dy = scenePoint.y - centerInScene.y
        let dist = hypot(dx, dy)
        let maxDist = eyeRadius - pupilRadius - 0.5

        if dist > maxDist, dist > 0 {
            dx = dx / dist * maxDist
            dy = dy / dist * maxDist
        }

        pupil.position = CGPoint(x: dx, y: dy)
    }
}
