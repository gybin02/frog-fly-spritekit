import Foundation

struct GameState {
    var timeRemaining: Int = 30
    var score: Int = 0

    mutating func reset() {
        timeRemaining = 30
        score = 0
    }

    mutating func addScore(_ value: Int = 1) {
        score += value
    }
}
