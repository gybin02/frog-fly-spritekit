import Foundation

final class PeepScheduler {
    private var lanesProvider: (() -> [FlyLaneNode])?
    private var lastLaneID: Int?
    private var playing = false

    func configure(lanes: @escaping () -> [FlyLaneNode]) {
        lanesProvider = lanes
    }

    func startBurst(count: Int = 4) {
        playing = true
        for _ in 0..<count { scheduleNextPeep() }
    }

    func stop() {
        playing = false
    }

    private func scheduleNextPeep() {
        guard playing, let lanes = lanesProvider?() else { return }
        guard let lane = pickLane(from: lanes) else { return }

        let duration = TimeInterval.random(in: 0.6...1.2)
        lastLaneID = lane.laneID

        lane.showPeep(duration: duration) { [weak self] in
            guard let self, self.playing else { return }
            self.scheduleNextPeep()
        }
    }

    private func pickLane(from lanes: [FlyLaneNode]) -> FlyLaneNode? {
        let available = lanes.filter { !$0.isHiddenLane }
        guard !available.isEmpty else { return nil }

        var candidates = available
        if candidates.count > 1, let last = lastLaneID {
            candidates = candidates.filter { $0.laneID != last }
            if candidates.isEmpty { candidates = available }
        }

        return candidates.randomElement()
    }
}
