import SpriteKit

enum UIHelpers {
    static func titleLabel(_ text: String, size: CGFloat = 36) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "Arial-BoldMT")
        label.text = text
        label.fontSize = size
        label.fontColor = Theme.current.hudTextColor
        label.horizontalAlignmentMode = .center
        return label
    }

    static func bodyLabel(_ text: String, size: CGFloat = 18) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "Arial")
        label.text = text
        label.fontSize = size
        label.fontColor = Theme.current.hudTextColor
        label.horizontalAlignmentMode = .center
        return label
    }

    static func button(title: String, name: String, width: CGFloat = 280, height: CGFloat = 52) -> SKNode {
        let container = SKNode()
        container.name = name

        let bg = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: 6)
        bg.fillColor = Theme.current.buttonFill
        bg.strokeColor = Theme.current.buttonBorder
        bg.lineWidth = 1
        bg.name = name
        container.addChild(bg)

        let label = SKLabelNode(fontNamed: "Arial-BoldMT")
        label.text = title
        label.fontSize = 18
        label.fontColor = Theme.current.buttonText
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.name = name
        container.addChild(label)

        return container
    }

    static func tappedButton(at point: CGPoint, in scene: SKScene) -> String? {
        let nodes = scene.nodes(at: point)
        for node in nodes {
            if let name = node.name, !name.isEmpty, name.hasPrefix("btn_") {
                return name
            }
        }
        return nil
    }
}
