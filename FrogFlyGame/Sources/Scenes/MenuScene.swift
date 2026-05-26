import SpriteKit

final class MenuScene: SKScene {
    private var bestLabel: SKLabelNode!

    override func didMove(to view: SKView) {
        backgroundColor = Theme.current.skyColor
        removeAllChildren()

        let env = EnvironmentNode()
        env.layout(in: size)
        addChild(env) // bg_light / bg_dark PNG 全屏背景

        let title = UIHelpers.titleLabel("青蛙吃苍蝇")
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        addChild(title)

        bestLabel = UIHelpers.bodyLabel("最好成绩: \(StorageService.shared.bestScore)")
        bestLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.64)
        addChild(bestLabel)

        let play = UIHelpers.button(title: "开始游戏", name: "btn_play")
        play.position = CGPoint(x: size.width / 2, y: size.height * 0.48)
        addChild(play)

        let settings = UIHelpers.button(title: "游戏设置", name: "btn_settings")
        settings.position = CGPoint(x: size.width / 2, y: size.height * 0.38)
        addChild(settings)

        let scoreboard = UIHelpers.button(title: "记分牌", name: "btn_scoreboard")
        scoreboard.position = CGPoint(x: size.width / 2, y: size.height * 0.28)
        addChild(scoreboard)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        guard let name = UIHelpers.tappedButton(at: point, in: self) else { return }

        switch name {
        case "btn_play":
            ScenePresenter.game(size: size)
        case "btn_settings":
            ScenePresenter.settings(size: size)
        case "btn_scoreboard":
            ScenePresenter.scoreboard(size: size)
        default:
            break
        }
    }
}
