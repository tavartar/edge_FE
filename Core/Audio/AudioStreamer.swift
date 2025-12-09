//
//  AudioStreamer.swift
//

import Foundation

class AudioStreamer {
    let mic = MicRecorder()

    func streamLoop() {
        mic.startRecording()

        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            if let frame = self.mic.getCurrentFrame() {
                // Send frame over WS
                print("Streaming frame: \(frame.count) bytes")
            }
        }
    }
}
