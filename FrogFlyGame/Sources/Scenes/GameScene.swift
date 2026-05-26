import SpriteKit

final class GameScene: SKScene {
    private var state = GameState()
    private let environment = EnvironmentNode()
    private let frog = FrogNode()
    private var lanes: [FlyLaneNode] = []
    private let peepScheduler = PeepScheduler()

    private var timeLabel: SKLabelNode!
    private var scoreLabel: SKLabelNode!
    private var timeLabelCaption: SKLabelNode!
    private var scoreLabelCaption: SKLabelNode!

    private var lastUpdateTime: TimeInterval = 0
    private var timerAccumulator: TimeInterval = 0
    private var playing = false
    private var alternateDeadFly = false

    override func didMove(to view: SKView) {
        backgroundColor = Theme.current.skyColor
        removeAllChildren()
        state.reset()
        playing = true
        lastUpdateTime = 0
        timerAccumulator = 0

        environment.layout(in: size)
        addChild(environment)

        setupLanes()
        setupHUD()

        frog.apply(theme: Theme.current)
        frog.layout(scale: min(size.width, size.height) / 390)
        frog.position = CGPoint(x: size.width / 2, y: size.height * 0.14)
        addChild(frog)

        peepScheduler.configure { [weak self] in self?.lanes ?? [] }
        peepScheduler.startBurst(count: 4)
    }

    override func update(_ currentTime: TimeInterval) {
        guard playing else { return }
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let dt = currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        timerAccumulator += dt
        if timerAccumulator >= 1 {
            timerAccumulator -= 1
            state.timeRemaining -= 1
            timeLabel.text = "\(state.timeRemaining)"
            if state.timeRemaining <= 0 {
                endGame()
            }
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        frog.updateEyes(lookingAt: touch.location(in: self), in: self)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        frog.updateEyes(lookingAt: touch.location(in: self), in: self)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard playing, let touch = touches.first else { return }
        let point = touch.location(in: self)
        frog.updateEyes(lookingAt: point, in: self)

        var hitLane: FlyLaneNode?
        for lane in lanes where lane.containsFly(at: point, in: self) {
            hitLane = lane
            break
        }

        if let lane = hitLane {
            registerHit(on: lane)
        }

        frog.shoot(to: point, in: self, hitFly: hitLane != nil)
    }

    private func setupHUD() {
        let color = Theme.current.hudTextColor

        timeLabelCaption = UIHelpers.bodyLabel("时间", size: 14)
        timeLabelCaption.fontColor = color
        timeLabelCaption.horizontalAlignmentMode = .left
        timeLabelCaption.position = CGPoint(x: 24, y: size.height - 56)
        addChild(timeLabelCaption)

        timeLabel = UIHelpers.titleLabel("\(state.timeRemaining)", size: 32)
        timeLabel.fontColor = color
        timeLabel.horizontalAlignmentMode = .left
        timeLabel.position = CGPoint(x: 24, y: size.height - 92)
        addChild(timeLabel)

        scoreLabelCaption = UIHelpers.bodyLabel("分数", size: 14)
        scoreLabelCaption.fontColor = color
        scoreLabelCaption.horizontalAlignmentMode = .right
        scoreLabelCaption.position = CGPoint(x: size.width - 24, y: size.height - 56)
        addChild(scoreLabelCaption)

        scoreLabel = UIHelpers.titleLabel("\(state.score)", size: 32)
        scoreLabel.fontColor = color
        scoreLabel.horizontalAlignmentMode = .right
        scoreLabel.position = CGPoint(x: size.width - 24, y: size.height - 92)
        addChild(scoreLabel)
    }

    private func setupLanes() {
        lanes.removeAll()
        let cols = 2
        let rows = 3
        let cellW = size.width / CGFloat(cols)
        let top = size.height * 0.72
        let rowH = size.height * 0.12

        for i in 0..<6 {
            let col = i % cols
            let row = i / cols
            let lane = FlyLaneNode(id: i)
            let homeX = cellW * (CGFloat(col) + 0.5)
            let homeY = top - CGFloat(row) * rowH
            let offset: CGFloat = col == 0 ? -size.width * 0.55 : size.width * 0.55
            lane.configure(home: CGPoint(x: homeX, y: homeY), slideOffset: offset)
            lane.apply(theme: Theme.current)
            addChild(lane)
            lanes.append(lane)
        }
    }

    private func registerHit(on lane: FlyLaneNode) {
        state.addScore()
        scoreLabel.text = "\(state.score)"
        lane.hideLane(respawnAfter: 1)
        alternateDeadFly.toggle()
    }

    private func endGame() {
        playing = false
        peepScheduler.stop()
        let isNew = StorageService.shared.addScore(state.score)
        ScenePresenter.win(size: size, score: state.score, isNewHighScore: isNew)
    }
}
