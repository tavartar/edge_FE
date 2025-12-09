//
//  MicRecorder.swift
//

import Foundation
import AVFoundation

class MicRecorder: NSObject, AVAudioRecorderDelegate {
    var recorder: AVAudioRecorder?

    func startRecording() {
        let settings = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: 48000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false
        ] as [String : Any]

        let url = URL(fileURLWithPath: "/dev/null")

        do {
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.delegate = self
            recorder?.isMeteringEnabled = true
            recorder?.record()
        } catch {
            print("Failed to start mic recording")
        }
    }

    func stopRecording() {
        recorder?.stop()
    }

    func getCurrentFrame() -> Data? {
        // Placeholder for actual audio capture
        return Data()
    }
}
