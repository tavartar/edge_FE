// edge_FE/Audio/MicrophoneCapture.swift
import AVFoundation

final class MicrophoneCapture: NSObject {
    private let engine = AVAudioEngine()
    private let callback: ([Float], Float) -> Void
    private var isRunning = false

    init(callback: @escaping ([Float], Float) -> Void) {
        self.callback = callback
    }

    func start() {
        // Prevent double-start issues
        guard !isRunning else { return }
        isRunning = true

        // ---------------------------
        // 1. Configure Audio Session
        // ---------------------------
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker])
            try session.setActive(true)
        } catch {
            print("❌ Failed to configure AVAudioSession: \(error)")
            isRunning = false
            return
        }

        // ---------------------------
        // 2. Prepare audio engine
        // ---------------------------
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)

        // Remove any previous taps (safety)
        input.removeTap(onBus: 0)

        input.installTap(onBus: 0,
                         bufferSize: 1024,
                         format: format) { [weak self] (buffer, _) in
            guard let self = self else { return }
            guard let channel = buffer.floatChannelData?[0] else { return }

            let frameCount = Int(buffer.frameLength)
            let samples = Array(UnsafeBufferPointer(start: channel, count: frameCount))

            // RMS calculation for UI meter
            let rms = sqrt(samples.map { $0 * $0 }.reduce(0, +) / Float(frameCount))

            self.callback(samples, rms)
        }

        // ---------------------------
        // 3. Start audio engine
        // ---------------------------
        do {
            try engine.start()
            print("🎙 MicrophoneCapture started.")
        } catch {
            print("❌ Failed to start AVAudioEngine: \(error)")
            isRunning = false
        }
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false

        engine.inputNode.removeTap(onBus: 0)
        engine.stop()

        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            print("⚠️ Failed to deactivate AVAudioSession: \(error)")
        }

        print("🛑 MicrophoneCapture stopped.")
    }
}

