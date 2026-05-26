import SpriteKit

final class FlyLaneNode: SKNode {
    let laneID: Int
    let fly = FlyNode()
    private let targetRadius: CGFloat = 36
    private var homePosition: CGPoint = .zero
    private var slideOffset: CGFloat = 0
    private(set) var isPeeping = false
    private(set) var isHiddenLane = false

    init(id: Int) {
        self.laneID = id
        super.init()
        name = "lane_\(id)"
        fly.zPosition = 10
        addChild(fly)
    }

    required init?(coder: NSCoder) { nil }

    func configure(home: CGPoint, slideOffset: CGFloat) {
        homePosition = home
        self.slideOffset = slideOffset
        fly.position = offscreenPosition()
    }

    func apply(theme: Theme) {
        // fly colors fixed
    }

    func showPeep(duration: TimeInterval, completion: @escaping () -> Void) {
        guard !isHiddenLane else {
            completion()
            return
        }
        isPeeping = true
        fly.removeAllActions()
        fly.alpha = 1
        fly.position = offscreenPosition()

        let slideIn = SKAction.move(to: peepPosition(), duration: 0.2)
        let wait = SKAction.wait(forDuration: duration)
        let slideOut = SKAction.move(to: offscreenPosition(), duration: 0.2)
        fly.run(.sequence([slideIn, wait, slideOut])) { [weak self] in
            self?.isPeeping = false
            completion()
        }
    }

    func hideLane(respawnAfter: TimeInterval) {
        isHiddenLane = true
        isPeeping = false
        fly.removeAllActions()
        fly.alpha = 0

        run(.sequence([
            .wait(forDuration: respawnAfter),
            .run { [weak self] in
                self?.isHiddenLane = false
                self?.fly.alpha = 1
                self?.fly.position = self?.offscreenPosition() ?? .zero
            }
        ]))
    }

    func containsFly(at scenePoint: CGPoint, in scene: SKScene) -> Bool {
        guard isPeeping, !isHiddenLane else { return false }
        let local = convert(scenePoint, from: scene)
        return hypot(local.x - fly.position.x, local.y - fly.position.y) < targetRadius
    }

    private func peepPosition() -> CGPoint {
        CGPoint(x: homePosition.x + slideOffset * 0.2, y: homePosition.y)
    }

    private func offscreenPosition() -> CGPoint {
        CGPoint(x: homePosition.x + slideOffset, y: homePosition.y)
    }
}
