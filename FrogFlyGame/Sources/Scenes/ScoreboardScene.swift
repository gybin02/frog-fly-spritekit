import SpriteKit

final class ScoreboardScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = Theme.current.skyColor
        removeAllChildren()

        let title = UIHelpers.titleLabel("记分牌")
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.78)
        addChild(title)

        let lines = StorageService.shared.scoreboardLines()
        for (index, line) in lines.enumerated() {
            let row = UIHelpers.bodyLabel("\(index + 1).  \(line)", size: 22)
            row.horizontalAlignmentMode = .left
            row.position = CGPoint(x: size.width * 0.25, y: size.height * 0.68 - CGFloat(index) * 28)
            addChild(row)
        }

        let back = UIHelpers.button(title: "返回", name: "btn_back")
        back.position = CGPoint(x: size.width / 2, y: size.height * 0.22)
        addChild(back)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if UIHelpers.tappedButton(at: touch.location(in: self), in: self) == "btn_back" {
            ScenePresenter.menu(size: size)
        }
    }
}
