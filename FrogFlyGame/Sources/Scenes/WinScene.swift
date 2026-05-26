import SpriteKit

final class WinScene: SKScene {
    private let finalScore: Int
    private let isNewHighScore: Bool

    init(size: CGSize, score: Int, isNewHighScore: Bool) {
        self.finalScore = score
        self.isNewHighScore = isNewHighScore
        super.init(size: size)
    }

    required init?(coder: NSCoder) { nil }

    override func didMove(to view: SKView) {
        backgroundColor = Theme.current.skyColor
        removeAllChildren()

        let title = UIHelpers.titleLabel("完成")
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        addChild(title)

        if isNewHighScore {
            let hs = UIHelpers.bodyLabel("新高分！", size: 24)
            hs.fontColor = SKColor(red: 1, green: 0.55, blue: 0, alpha: 1)
            hs.position = CGPoint(x: size.width / 2, y: size.height * 0.64)
            addChild(hs)
        }

        let scoreLabel = UIHelpers.bodyLabel("分数: \(finalScore)", size: 28)
        scoreLabel.position = CGPoint(x: size.width / 2 - 60, y: size.height * 0.52)
        addChild(scoreLabel)

        let bestLabel = UIHelpers.bodyLabel("最好成绩: \(StorageService.shared.bestScore)", size: 28)
        bestLabel.position = CGPoint(x: size.width / 2 + 60, y: size.height * 0.52)
        addChild(bestLabel)

        let again = UIHelpers.button(title: "再玩一次", name: "btn_play")
        again.position = CGPoint(x: size.width / 2, y: size.height * 0.36)
        addChild(again)

        let menu = UIHelpers.button(title: "返回菜单", name: "btn_menu")
        menu.position = CGPoint(x: size.width / 2, y: size.height * 0.26)
        addChild(menu)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        switch UIHelpers.tappedButton(at: touch.location(in: self), in: self) {
        case "btn_play":
            ScenePresenter.game(size: size)
        case "btn_menu":
            ScenePresenter.menu(size: size)
        default:
            break
        }
    }
}
