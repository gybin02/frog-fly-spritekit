import SpriteKit
import UIKit

enum ScenePresenter {
    static weak var skView: SKView?

    static func present(_ scene: SKScene, transition: SKTransition? = nil) {
        guard let view = skView else { return }
        scene.scaleMode = .resizeFill
        if let transition {
            view.presentScene(scene, transition: transition)
        } else {
            view.presentScene(scene)
        }
    }

    static func menu(size: CGSize) {
        present(MenuScene(size: size))
    }

    static func game(size: CGSize) {
        present(GameScene(size: size), transition: .fade(withDuration: 0.25))
    }

    static func win(size: CGSize, score: Int, isNewHighScore: Bool) {
        present(WinScene(size: size, score: score, isNewHighScore: isNewHighScore), transition: .fade(withDuration: 0.25))
    }

    static func settings(size: CGSize) {
        present(SettingsScene(size: size), transition: .push(with: .down, duration: 0.25))
    }

    static func scoreboard(size: CGSize) {
        present(ScoreboardScene(size: size), transition: .push(with: .down, duration: 0.25))
    }
}
