import Foundation
import AVFoundation
import QuartzCore

@MainActor
final class AudioAtmosphere {
    static let shared = AudioAtmosphere()

    private let sampleRate: Double = 44100.0
    private let format: AVAudioFormat
    private let engine = AVAudioEngine()
    private let ambienceNode = AVAudioPlayerNode()
    private var sfxPlayers: [AVAudioPlayerNode] = []
    private var nextIdx: Int = 0
    private var isEnabled: Bool = true
    private var isConfigured: Bool = false
    private var isInterrupted: Bool = false
    private var needsRestart: Bool = false
    private var ambienceStarted: Bool = false

    // Buffers
    private var ambienceBuf: AVAudioPCMBuffer?
    private var clickBuf: AVAudioPCMBuffer?
    private var creakBuf: AVAudioPCMBuffer?
    private var lockedBuf: AVAudioPCMBuffer?
    private var pickupBuf: AVAudioPCMBuffer?
    private var paperBuf: AVAudioPCMBuffer?
    private var waterBuf: AVAudioPCMBuffer?
    private var fireBuf: AVAudioPCMBuffer?
    private var discoveryBuf: AVAudioPCMBuffer?
    private var morseDotBuf: AVAudioPCMBuffer?
    private var morseDashBuf: AVAudioPCMBuffer?
    private var ravenBuf: AVAudioPCMBuffer?
    private var noteBufs: [AVAudioPCMBuffer] = [] // 12 chromatic clavichord notes C4..B4

    private static let chromaticFreqs: [Double] = [
        261.63, 277.18, 293.66, 311.13, 329.63, 349.23,
        369.99, 392.00, 415.30, 440.00, 466.16, 493.88
    ]

    private init() {
        self.format = AVAudioFormat(standardFormatWithSampleRate: 44100.0, channels: 1)!
        synthesizeBuffers()
        setupEngine()
        observeNotifications()
    }

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        engine.mainMixerNode.outputVolume = enabled ? 0.72 : 0.0
        if enabled && !ambienceStarted {
            startAmbience()
        }
    }

    private func setupEngine() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Non-fatal
        }

        engine.attach(ambienceNode)
        engine.connect(ambienceNode, to: engine.mainMixerNode, format: format)

        for _ in 0..<8 {
            let p = AVAudioPlayerNode()
            engine.attach(p)
            engine.connect(p, to: engine.mainMixerNode, format: format)
            sfxPlayers.append(p)
        }

        engine.mainMixerNode.outputVolume = 0.72
        engine.prepare()
        do {
            try engine.start()
        } catch {
            needsRestart = true
        }
        isConfigured = true
    }

    private func observeNotifications() {
        let center = NotificationCenter.default
        center.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.needsRestart = true
                self?.ambienceStarted = false
            }
        }
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let typeRaw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            Task { @MainActor in
                guard let self = self else { return }
                if typeRaw == AVAudioSession.InterruptionType.began.rawValue {
                    self.isInterrupted = true
                    self.needsRestart = true
                } else if typeRaw == AVAudioSession.InterruptionType.ended.rawValue {
                    self.isInterrupted = false
                    self.needsRestart = true
                    self.ambienceStarted = false
                }
            }
        }
    }

    private func ensureRunning() -> Bool {
        guard isEnabled, isConfigured, !isInterrupted else { return false }
        if needsRestart || !engine.isRunning {
            needsRestart = false
            do {
                try AVAudioSession.sharedInstance().setActive(true)
                engine.prepare()
                try engine.start()
            } catch {
                needsRestart = true
                return false
            }
        }
        return engine.isRunning
    }

    func startAmbience() {
        guard let buf = ambienceBuf, ensureRunning() else { return }
        guard ambienceNode.engine === engine, engine.isRunning else { return }
        if !ambienceStarted || !ambienceNode.isPlaying {
            ambienceStarted = true
            ambienceNode.volume = 0.24
            ambienceNode.scheduleBuffer(buf, at: nil, options: .loops, completionHandler: nil)
            if !ambienceNode.isPlaying {
                ambienceNode.play()
            }
        }
    }

    private func play(_ buf: AVAudioPCMBuffer?, volume: Float = 0.85) {
        guard let buf = buf, ensureRunning(), !sfxPlayers.isEmpty else { return }
        let p = sfxPlayers[nextIdx]
        nextIdx = (nextIdx + 1) % sfxPlayers.count
        guard p.engine === engine, engine.isRunning else {
            needsRestart = true
            return
        }
        p.volume = volume
        p.scheduleBuffer(buf, at: nil, options: .interrupts, completionHandler: nil)
        if !p.isPlaying {
            p.play()
        }
    }

    // MARK: - Public SFX

    func playClick() { play(clickBuf, volume: 0.60) }
    func playWoodCreak() { play(creakBuf, volume: 0.50) }
    func playLocked() { play(lockedBuf, volume: 0.72) }
    func playPickup() { play(pickupBuf, volume: 0.78) }
    func playPaper() { play(paperBuf, volume: 0.65) }
    func playWaterPour() { play(waterBuf, volume: 0.72) }
    func playFire() { play(fireBuf, volume: 0.75) }
    func playDiscovery() { play(discoveryBuf, volume: 0.90) }
    func playMorseDot() { play(morseDotBuf, volume: 0.50) }
    func playMorseDash() { play(morseDashBuf, volume: 0.50) }
    func playRavenCaw() { play(ravenBuf, volume: 0.75) }

    func playClavichordNote(_ index: Int) {
        guard index >= 0 && index < noteBufs.count else { return }
        play(noteBufs[index], volume: 0.88)
    }

    // MARK: - Procedural Synthesis

    private func makeBuffer(duration: Double, generator: (Double, Double) -> Double) -> AVAudioPCMBuffer {
        let count = max(1, Int(duration * sampleRate))
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count))!
        buf.frameLength = AVAudioFrameCount(count)
        guard let ptr = buf.floatChannelData?[0] else { return buf }

        var seed: UInt64 = 0x1927A0B0C0D0E0F1
        func nextNoise() -> Double {
            seed = seed &* 6364136223846793005 &+ 1
            return (Double((seed >> 33) & 0x7FFFFFFF) / Double(0x7FFFFFFF)) * 2.0 - 1.0
        }

        for i in 0..<count {
            let t = Double(i) / sampleRate
            ptr[i] = Float(max(-0.96, min(0.96, generator(t, nextNoise()))))
        }
        return buf
    }

    private func synthesizeBuffers() {
        let twoPi = Double.pi * 2.0

        // Seamless 4-second nocturnal rain + dark D-minor cello drone
        var rainLp = 0.0
        let ambDur = 4.0
        ambienceBuf = makeBuffer(duration: ambDur) { t, noise in
            rainLp += 0.045 * (noise - rainLp)
            // Seamless fade cross-envelope on harmonics
            let drone = sin(twoPi * 73.42 * t) * 0.14
                + sin(twoPi * 110.0 * t) * 0.09
                + sin(twoPi * 146.83 * t) * 0.06
                + sin(twoPi * 174.61 * t) * 0.035 * (0.5 + 0.5 * sin(twoPi * 0.25 * t))
            return rainLp * 0.42 + drone
        }

        // Crisp brass lock click
        clickBuf = makeBuffer(duration: 0.06) { t, noise in
            let env = exp(-t * 72.0)
            return (sin(twoPi * 1180.0 * t) * 0.45 + noise * 0.35) * env * 0.5
        }

        // Wood door / floor creak
        creakBuf = makeBuffer(duration: 0.28) { t, noise in
            let env = sin(min(1.0, t / 0.06) * Double.pi * 0.5) * exp(-t * 6.5)
            let f = 145.0 + sin(t * 24.0) * 32.0
            return (sin(twoPi * f * t) * 0.42 + sin(twoPi * f * 2.1 * t) * 0.22 + noise * 0.08) * env * 0.55
        }

        // Dull iron locked thud
        lockedBuf = makeBuffer(duration: 0.18) { t, _ in
            let env = exp(-t * 22.0)
            let f = 130.0 * pow(0.55, t / 0.18)
            return (sin(twoPi * f * t) * 0.7 + sin(twoPi * f * 1.5 * t) * 0.25) * env * 0.6
        }

        // Antique pickup chime (minor 3rd shimmer)
        pickupBuf = makeBuffer(duration: 0.42) { t, _ in
            let env1 = exp(-t * 9.5)
            let dt2 = max(0, t - 0.06)
            let env2 = t > 0.06 ? exp(-dt2 * 8.5) : 0.0
            return (sin(twoPi * 587.33 * t) * env1 * 0.35 + sin(twoPi * 880.0 * dt2) * env2 * 0.32)
        }

        // Parchment rustle
        var pLp = 0.0
        paperBuf = makeBuffer(duration: 0.22) { t, noise in
            let env = sin((t / 0.22) * Double.pi) * exp(-t * 5.0)
            pLp += 0.35 * (noise - pLp)
            return (noise - pLp * 0.6) * env * 0.42
        }

        // Water pour
        var wLp = 0.0
        waterBuf = makeBuffer(duration: 0.40) { t, noise in
            let env = sin((t / 0.40) * Double.pi)
            wLp += 0.14 * (noise - wLp)
            let bubble = sin(twoPi * (320.0 + sin(t * 36.0) * 140.0) * t) * 0.18
            return (wLp * 0.65 + bubble) * env * 0.6
        }

        // Match & hearth ignite
        var fLp = 0.0
        fireBuf = makeBuffer(duration: 0.45) { t, noise in
            let strike = t < 0.09 ? noise * exp(-t * 18.0) * 0.55 : 0.0
            let whoosh = t >= 0.07 ? sin(min(1.0, (t - 0.07) / 0.08) * Double.pi * 0.5) * exp(-(t - 0.07) * 6.0) : 0.0
            fLp += 0.12 * (noise - fLp)
            return strike + fLp * whoosh * 0.85
        }

        // Haunting Rusty Lake style music-box discovery chord (D minor 9 arpeggio)
        let notes = [293.66, 349.23, 440.00, 523.25, 659.25]
        discoveryBuf = makeBuffer(duration: 1.15) { t, _ in
            var sum = 0.0
            for (idx, f) in notes.enumerated() {
                let dt = t - Double(idx) * 0.085
                if dt > 0 {
                    let env = min(1.0, dt / 0.012) * exp(-dt * 3.8)
                    sum += (sin(twoPi * f * dt) * 0.6 + sin(twoPi * f * 2.0 * dt) * 0.22) * env * 0.28
                }
            }
            return sum
        }

        // Morse code beeps (660 Hz)
        morseDotBuf = makeBuffer(duration: 0.10) { t, _ in
            let env = sin(min(1.0, t / 0.01) * Double.pi * 0.5) * sin(min(1.0, (0.10 - t) / 0.01) * Double.pi * 0.5)
            return sin(twoPi * 660.0 * t) * env * 0.42
        }
        morseDashBuf = makeBuffer(duration: 0.26) { t, _ in
            let env = sin(min(1.0, t / 0.012) * Double.pi * 0.5) * sin(min(1.0, (0.26 - t) / 0.012) * Double.pi * 0.5)
            return sin(twoPi * 660.0 * t) * env * 0.42
        }

        // Eerie mechanical raven caw
        ravenBuf = makeBuffer(duration: 0.42) { t, noise in
            let env = sin((t / 0.42) * Double.pi)
            let f = 540.0 - t * 380.0 + sin(t * 75.0) * 42.0
            return tanh((sin(twoPi * f * t) * 0.55 + sin(twoPi * f * 2.03 * t) * 0.35 + noise * 0.12) * 1.6) * env * 0.45
        }

        // 12 Harpsichord / Clavichord plucked string notes
        noteBufs = Self.chromaticFreqs.map { freq in
            makeBuffer(duration: 0.85) { t, _ in
                let attack = min(1.0, t / 0.008)
                let env = attack * exp(-t * 3.8)
                let h1 = sin(twoPi * freq * t) * 0.48
                let h2 = sin(twoPi * freq * 2.0 * t) * 0.30 * exp(-t * 1.5)
                let h3 = sin(twoPi * freq * 3.0 * t) * 0.18 * exp(-t * 3.0)
                let h4 = sin(twoPi * freq * 4.0 * t) * 0.10 * exp(-t * 5.0)
                return (h1 + h2 + h3 + h4) * env * 0.72
            }
        }
    }
}
