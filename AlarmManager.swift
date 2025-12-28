import Foundation
import AVFoundation

class AlarmManager: ObservableObject {
    @Published var isAlarmActive: Bool = false

    private var audioPlayer: AVAudioPlayer?
    private var fadeTimer: Timer?
    private var targetVolume: Float = 1.0
    private let fadeDuration: TimeInterval = 10.0 // 10 seconds fade-in

    init() {
        setupAudioSession()
        setupAudioPlayer()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    private func setupAudioPlayer() {
        guard let url = Bundle.main.url(forResource: "alarm", withExtension: "mp3") else {
            print("alarm.mp3 not found in bundle")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1 // Infinite loop
            audioPlayer?.prepareToPlay()
        } catch {
            print("Failed to initialize audio player: \(error)")
        }
    }

    func startAlarm() {
        guard let player = audioPlayer else { return }

        player.volume = 0.0
        player.play()
        isAlarmActive = true

        // Fade in over 10 seconds
        let fadeSteps = 50
        let fadeInterval = fadeDuration / Double(fadeSteps)
        let volumeIncrement = targetVolume / Float(fadeSteps)

        var currentStep = 0
        fadeTimer = Timer.scheduledTimer(withTimeInterval: fadeInterval, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }

            currentStep += 1
            self.audioPlayer?.volume = min(volumeIncrement * Float(currentStep), self.targetVolume)

            if currentStep >= fadeSteps {
                timer.invalidate()
            }
        }
    }

    func stopAlarm() {
        fadeTimer?.invalidate()
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        isAlarmActive = false
    }

    func emergencyStop() {
        stopAlarm()
    }
}
