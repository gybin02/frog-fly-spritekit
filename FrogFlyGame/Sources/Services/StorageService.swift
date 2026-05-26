import Foundation

final class StorageService {
    static let shared = StorageService()

    private let defaults = UserDefaults.standard
    private let themeKey = "theme"
    private let scoresKey = "scores"

    var theme: Theme {
        get {
            let raw = defaults.string(forKey: themeKey) ?? Theme.light.rawValue
            return Theme(rawValue: raw) ?? .light
        }
        set { defaults.set(newValue.rawValue, forKey: themeKey) }
    }

    var scores: [Int] {
        get {
            guard let data = defaults.array(forKey: scoresKey) as? [Int] else { return [] }
            return data
        }
        set {
            let trimmed = Array(newValue.sorted(by: >).prefix(10))
            defaults.set(trimmed, forKey: scoresKey)
        }
    }

    var bestScore: Int { scores.first ?? 0 }

    func addScore(_ value: Int) -> Bool {
        let previousBest = bestScore
        var list = scores
        list.append(value)
        list.sort(by: >)
        if list.count > 10 { list = Array(list.prefix(10)) }
        scores = list
        return value > previousBest
    }

    func scoreboardLines() -> [String] {
        var lines: [String] = []
        for i in 0..<10 {
            if i < scores.count {
                lines.append("\(scores[i])")
            } else {
                lines.append("-")
            }
        }
        return lines
    }
}
