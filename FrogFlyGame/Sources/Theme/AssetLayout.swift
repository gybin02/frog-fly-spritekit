import CoreGraphics

/// 由 tools/export-png.mjs 根据 DOM 自动测量生成，请勿手改。重新导出素材时会覆盖。
enum AssetLayout {
    /// 位图导出倍率（Resources 内 PNG 为逻辑尺寸 × 3 像素）
    static let exportScale: CGFloat = 3

    static let frogReferenceHeight: CGFloat = 187.14

    static let leftEyeCenter = CGPoint(x: -38.88, y: 163.30)
    static let rightEyeCenter = CGPoint(x: 38.88, y: 163.30)
    static let eyeRadius: CGFloat = 22.84
    static let pupilRadius: CGFloat = 4.22

    /// 与 H5 `.player .tongue { width: 4em }`、body `6.5em` 一致（font-size 21.1px）
    static let cssFontSize: CGFloat = 21.1
    static let tongueWidth: CGFloat = 4 * cssFontSize
    static let tongueMouthY: CGFloat = frogReferenceHeight * 0.36
    static let tongueMinHeight: CGFloat = 2
    /// 伸出上限：约屏高 36%（与 H5 实际视觉接近，避免 PNG 拉伸过大）
    static func tongueMaxReach(sceneHeight: CGFloat) -> CGFloat {
        min(sceneHeight * 0.36, frogReferenceHeight * 2.4)
    }
}
