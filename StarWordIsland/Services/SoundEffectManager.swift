import AVFoundation
import UIKit

@MainActor
final class SoundEffectManager {
    private var engine: AVAudioEngine?
    private var player: AVAudioPlayerNode?
    private let sampleRate: Double = 44100.0
    private var format: AVAudioFormat?

    init() {
        let audioFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
        self.format = audioFormat
    }

    private func ensureEngineRunning() -> (AVAudioPlayerNode, AVAudioFormat)? {
        guard let format else { return nil }
        if engine == nil {
            let newEngine = AVAudioEngine()
            let newPlayer = AVAudioPlayerNode()
            newEngine.attach(newPlayer)
            newEngine.connect(newPlayer, to: newEngine.mainMixerNode, format: format)
            engine = newEngine
            player = newPlayer
        }
        guard let engine, let player else { return nil }
        if !engine.isRunning {
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
                try engine.start()
            } catch {
                return nil
            }
        }
        if !player.isPlaying {
            player.play()
        }
        return (player, format)
    }

    private func playNotes(_ notes: [(freq: Double, duration: Double, delay: Double, volume: Float)]) {
        guard let (player, format) = ensureEngineRunning() else { return }

        let totalDuration = notes.map { $0.delay + $0.duration }.max() ?? 0.2
        let totalFrames = AVAudioFrameCount(totalDuration * sampleRate) + 1
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames) else { return }
        buffer.frameLength = totalFrames

        guard let samples = buffer.floatChannelData?[0] else { return }
        for i in 0..<Int(totalFrames) {
            samples[i] = 0
        }

        for note in notes {
            let startFrame = Int(note.delay * sampleRate)
            let count = Int(note.duration * sampleRate)
            for i in 0..<count {
                let idx = startFrame + i
                guard idx < Int(totalFrames) else { break }
                let t = Double(i) / sampleRate
                let progress = Double(i) / Double(max(1, count))
                // Smooth attack & exponential decay envelope for warm chime sound
                let attack = min(1.0, progress / 0.08)
                let decay = pow(1.0 - progress, 1.8)
                let wave = sin(2.0 * .pi * note.freq * t) + 0.25 * sin(4.0 * .pi * note.freq * t)
                samples[idx] += Float(wave * attack * decay) * note.volume
            }
        }

        player.scheduleBuffer(buffer, completionHandler: nil)
    }

    func playTap(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        guard soundEnabled else { return }
        playNotes([(freq: 660, duration: 0.07, delay: 0.0, volume: 0.14)])
    }

    func playCorrect(combo: Int, soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        guard soundEnabled else { return }
        let semitoneOffset = Double(min(combo, 8))
        let base = 523.25 * pow(2.0, semitoneOffset / 12.0)
        playNotes([
            (freq: base, duration: 0.12, delay: 0.0, volume: 0.20),
            (freq: base * 1.25, duration: 0.18, delay: 0.07, volume: 0.22)
        ])
    }

    func playWrong(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
        guard soundEnabled else { return }
        playNotes([
            (freq: 290, duration: 0.13, delay: 0.0, volume: 0.16),
            (freq: 235, duration: 0.18, delay: 0.09, volume: 0.14)
        ])
    }

    func playVictory(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        guard soundEnabled else { return }
        playNotes([
            (freq: 523.25, duration: 0.14, delay: 0.00, volume: 0.20),
            (freq: 659.25, duration: 0.14, delay: 0.09, volume: 0.20),
            (freq: 783.99, duration: 0.14, delay: 0.18, volume: 0.22),
            (freq: 1046.50, duration: 0.36, delay: 0.27, volume: 0.24)
        ])
    }

    func playPetHappy(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
        guard soundEnabled else { return }
        playNotes([
            (freq: 783.99, duration: 0.10, delay: 0.00, volume: 0.18),
            (freq: 987.77, duration: 0.10, delay: 0.08, volume: 0.18),
            (freq: 1174.66, duration: 0.18, delay: 0.16, volume: 0.20)
        ])
    }
}
