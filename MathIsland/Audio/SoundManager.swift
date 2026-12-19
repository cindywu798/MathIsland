import AVFoundation
import Foundation

/// Procedural audio synthesizer using AVAudioEngine (zero external audio files required).
final class SoundManager {
    static let shared = SoundManager()

    var isMuted: Bool {
        get { UserDefaults.standard.bool(forKey: "MathIsland.soundMuted") }
        set { UserDefaults.standard.set(newValue, forKey: "MathIsland.soundMuted") }
    }

    private let engine = AVAudioEngine()
    private let playerNodes: [AVAudioPlayerNode]
    private var nextNodeIndex = 0
    private let audioFormat: AVAudioFormat
    private var isEngineConfigured = false

    private init() {
        self.audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        self.playerNodes = (0..<6).map { _ in AVAudioPlayerNode() }
        configureEngineIfNeeded()
    }

    private func configureEngineIfNeeded() {
        guard !isEngineConfigured else { return }

        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif

        for node in playerNodes {
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: audioFormat)
        }

        engine.prepare()
        do {
            try engine.start()
            isEngineConfigured = true
        } catch {
            isEngineConfigured = false
        }
    }

    private func ensureRunning() -> Bool {
        guard !isMuted else { return false }
        if !isEngineConfigured {
            configureEngineIfNeeded()
        }
        if !engine.isRunning {
            try? engine.start()
        }
        return engine.isRunning
    }

    private func playTone(
        startFreq: Double,
        endFreq: Double,
        duration: Double,
        volume: Float = 0.24,
        harmonicMix: Double = 0.22
    ) {
        guard ensureRunning() else { return }

        let sampleRate = audioFormat.sampleRate
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * duration)))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData?[0] else {
            return
        }
        buffer.frameLength = frameCount

        var phase: Double = 0.0
        for i in 0..<Int(frameCount) {
            let t = Double(i) / Double(frameCount)
            let freq = startFreq + (endFreq - startFreq) * t
            phase += (2.0 * Double.pi * freq) / sampleRate

            let attack = min(1.0, t * 24.0)
            let decay = pow(1.0 - t, 1.8)
            let env = attack * decay

            let fundamental = sin(phase)
            let overtone = sin(phase * 2.0) * harmonicMix
            channelData[i] = Float((fundamental + overtone) * env) * volume
        }

        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !node.isPlaying {
            node.play()
        }
    }

    /// Crisp tactile tap sound for buttons & keypad.
    func playTap() {
        playTone(startFreq: 480, endFreq: 660, duration: 0.055, volume: 0.18, harmonicMix: 0.14)
    }

    /// Bright ascending chime when answering correctly; rises slightly with combo.
    func playCorrect(combo: Int = 1) {
        let boost = 1.0 + Double(min(max(combo - 1, 0), 6)) * 0.06
        playTone(startFreq: 523.25 * boost, endFreq: 659.25 * boost, duration: 0.11, volume: 0.24)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.065) { [weak self] in
            self?.playTone(startFreq: 783.99 * boost, endFreq: 987.77 * boost, duration: 0.16, volume: 0.26)
        }
    }

    /// Soft friendly descending boop for wrong answers.
    func playWrong() {
        playTone(startFreq: 310, endFreq: 215, duration: 0.18, volume: 0.20, harmonicMix: 0.12)
    }

    /// Cheerful major arpeggio fanfare when clearing a stage.
    func playVictory() {
        let notes: [Double] = [523.25, 659.25, 783.99, 1046.5]
        for (idx, freq) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.09) { [weak self] in
                self?.playTone(startFreq: freq, endFreq: freq * 1.01, duration: 0.24, volume: 0.26)
            }
        }
    }

    /// Sparkly coin / pet feed sound.
    func playCoin() {
        playTone(startFreq: 880, endFreq: 1320, duration: 0.09, volume: 0.22, harmonicMix: 0.28)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) { [weak self] in
            self?.playTone(startFreq: 1174, endFreq: 1568, duration: 0.14, volume: 0.22, harmonicMix: 0.28)
        }
    }

    /// Playful chirp when petting or feeding the fox.
    func playPetHappy() {
        playTone(startFreq: 640, endFreq: 920, duration: 0.09, volume: 0.22, harmonicMix: 0.25)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.085) { [weak self] in
            self?.playTone(startFreq: 780, endFreq: 1120, duration: 0.11, volume: 0.22, harmonicMix: 0.25)
        }
    }
}
