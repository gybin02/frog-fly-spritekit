import SpriteKit

enum Theme: String, CaseIterable {
    case light
    case dark

    static var current: Theme {
        get { StorageService.shared.theme }
        set { StorageService.shared.theme = newValue }
    }

    var skyColor: SKColor {
        switch self {
        case .light: return SKColor(red: 0.68, green: 0.87, blue: 0.97, alpha: 1)
        case .dark: return SKColor(red: 0, green: 0, blue: 0.13, alpha: 1)
        }
    }

    var mountainColor: SKColor {
        switch self {
        case .light: return SKColor(red: 0.64, green: 0.76, blue: 0.55, alpha: 1)
        case .dark: return SKColor(red: 0.04, green: 0.04, blue: 0.16, alpha: 1)
        }
    }

    var waterColor: SKColor {
        switch self {
        case .light: return SKColor(red: 0.37, green: 0.59, blue: 0.84, alpha: 1)
        case .dark: return SKColor(red: 0.06, green: 0.06, blue: 0.18, alpha: 1)
        }
    }

    var lilyColor: SKColor {
        switch self {
        case .light: return SKColor(white: 0.47, alpha: 1)
        case .dark: return SKColor(red: 0.13, green: 0.13, blue: 0.2, alpha: 1)
        }
    }

    var frogBodyColor: SKColor {
        switch self {
        case .light: return SKColor(red: 0.62, green: 0.72, blue: 0.38, alpha: 1)
        case .dark: return SKColor(red: 0.50, green: 0.59, blue: 0.38, alpha: 1)
        }
    }

    var frogLegColor: SKColor {
        switch self {
        case .light: return SKColor(red: 0.44, green: 0.53, blue: 0.27, alpha: 1)
        case .dark: return SKColor(red: 0.32, green: 0.40, blue: 0.27, alpha: 1)
        }
    }

    var frogBellyColor: SKColor {
        SKColor(red: 0.97, green: 0.94, blue: 0.87, alpha: 1)
    }

    var tongueColor: SKColor {
        switch self {
        case .light: return SKColor(red: 0.78, green: 0.45, blue: 0.36, alpha: 1)
        case .dark: return SKColor(red: 0.66, green: 0.32, blue: 0.36, alpha: 1)
        }
    }

    var hudTextColor: SKColor {
        switch self {
        case .light: return .black
        case .dark: return .white
        }
    }

    var buttonFill: SKColor { .white }
    var buttonText: SKColor { .black }
    var buttonBorder: SKColor { SKColor(white: 0, alpha: 0.5) }

    var showsNightElements: Bool { self == .dark }
}
