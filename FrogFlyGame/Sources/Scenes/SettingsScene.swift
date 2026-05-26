import SpriteKit

final class SettingsScene: SKScene {
    private var musicButtonLabel: SKLabelNode!

    override func didMove(to view: SKView) {
        backgroundColor = Theme.current.skyColor
        removeAllChildren()

        let title = UIHelpers.titleLabel("设置")
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.78)
        addChild(title)

        let light = UIHelpers.button(title: Theme.current == .light ? "● 白天" : "白天", name: "btn_light")
        light.position = CGPoint(x: size.width / 2 - 80, y: size.height * 0.58)
        addChild(light)

        let dark = UIHelpers.button(title: Theme.current == .dark ? "● 晚上" : "晚上", name: "btn_dark")
        dark.position = CGPoint(x: size.width / 2 + 80, y: size.height * 0.58)
        addChild(dark)

        let musicBtn = UIHelpers.button(title: musicTitle(), name: "btn_music")
        musicBtn.position = CGPoint(x: size.width / 2, y: size.height * 0.44)
        addChild(musicBtn)
        musicButtonLabel = musicBtn.children.compactMap { $0 as? SKLabelNode }.first

        let back = UIHelpers.button(title: "返回", name: "btn_back")
        back.position = CGPoint(x: size.width / 2, y: size.height * 0.28)
        addChild(back)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)

        switch UIHelpers.tappedButton(at: point, in: self) {
        case "btn_light":
            Theme.current = .light
            didMove(to: view!)
        case "btn_dark":
            Theme.current = .dark
            didMove(to: view!)
        case "btn_music":
            _ = AudioService.shared.toggleMusic()
            musicButtonLabel?.text = musicTitle()
        case "btn_back":
            ScenePresenter.menu(size: size)
        default:
            break
        }
    }

    private func musicTitle() -> String {
        AudioService.shared.isPlaying ? "关闭音乐" : "打开音乐"
    }
}
