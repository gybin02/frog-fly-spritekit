import AVFoundation

final class AudioService {
    static let shared = AudioService()

    private var player: AVAudioPlayer?
    private(set) var isPlaying = false

    private init() {}

    func toggleMusic() -> Bool {
        if isPlaying {
            stopMusic()
            return false
        }
        return startMusic()
    }

    @discardableResult
    func startMusic() -> Bool {
        guard let url = Bundle.main.url(forResource: "zzsc", withExtension: "mp3") else {
            assertionFailure("zzsc.mp3 must exist at app bundle root")
            return false
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = -1
            p.prepareToPlay()
            p.play()
            player = p
            isPlaying = true
            return true
        } catch {
            return false
        }
    }

    func stopMusic() {
        player?.stop()
        player?.currentTime = 0
        player = nil
        isPlaying = false
    }
}
