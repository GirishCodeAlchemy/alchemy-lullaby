import AVFoundation
import Foundation

final class NoiseEngine: ObservableObject {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
    private var pinkState: [Float] = Array(repeating: 0, count: 7)
    private var brownState: Float = 0

    @Published private(set) var isPlaying = false
    @Published var volume: Float = 0.5 {
        didSet { engine.mainMixerNode.outputVolume = volume }
    }
    @Published var currentKind: SoundKind = .white

    init() {
        setupSession()
    }

    func play(kind: SoundKind) {
        if isPlaying && currentKind == kind { return }
        stop()
        currentKind = kind
        let node = makeSourceNode(kind: kind)
        sourceNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = volume
        do {
            try engine.start()
            isPlaying = true
        } catch {
            isPlaying = false
        }
    }

    func stop() {
        guard isPlaying else { return }
        engine.stop()
        if let node = sourceNode {
            engine.detach(node)
        }
        sourceNode = nil
        isPlaying = false
    }

    func toggle(kind: SoundKind) {
        if isPlaying && currentKind == kind {
            stop()
        } else {
            play(kind: kind)
        }
    }

    private func setupSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
            try session.setActive(true)
        } catch {}
    }

    private func makeSourceNode(kind: SoundKind) -> AVAudioSourceNode {
        let kind = kind
        return AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self = self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let value: Float
                switch kind {
                case .white:
                    value = Float.random(in: -0.25...0.25)
                case .softWhite:
                    value = Float.random(in: -0.12...0.12)
                case .pink:
                    value = self.nextPinkSample()
                case .brown:
                    value = self.nextBrownSample()
                case .rain:
                    value = self.nextRainSample()
                }
                for buffer in ablPointer {
                    if let channelData = buffer.mData {
                        let buf = channelData.assumingMemoryBound(to: Float.self)
                        buf[frame] = value
                    }
                }
            }
            return noErr
        }
    }

    private func nextPinkSample() -> Float {
        let white = Float.random(in: -1...1)
        pinkState[0] = 0.99886 * pinkState[0] + white * 0.0555179
        pinkState[1] = 0.99332 * pinkState[1] + white * 0.0750759
        pinkState[2] = 0.96900 * pinkState[2] + white * 0.1538520
        pinkState[3] = 0.86650 * pinkState[3] + white * 0.3104856
        pinkState[4] = 0.55000 * pinkState[4] + white * 0.5329522
        pinkState[5] = -0.7616 * pinkState[5] - white * 0.0168980
        let pink = pinkState[0] + pinkState[1] + pinkState[2] + pinkState[3] + pinkState[4] + pinkState[5] + pinkState[6] + white * 0.5362
        pinkState[6] = white * 0.115926
        return (pink * 0.11).clamped(to: -1...1)
    }

    private func nextBrownSample() -> Float {
        let white = Float.random(in: -0.5...0.5)
        brownState = brownState * 0.96 + white * 0.04
        return (brownState * 0.4).clamped(to: -1...1)
    }

    private func nextRainSample() -> Float {
        let drop = Float.random(in: 0...1) < 0.03 ? Float.random(in: -0.15...0.15) : 0.0
        return (nextPinkSample() * 0.3 + drop).clamped(to: -1...1)
    }
}

extension Float {
    func clamped(to range: ClosedRange<Float>) -> Float {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
