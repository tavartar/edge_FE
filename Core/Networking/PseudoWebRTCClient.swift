//
//  PseudoWebRTCClient.swift
//

import Foundation

class PseudoWebRTCClient {
    func send(frame: Data) {
        // In real case, encode and send via WebRTC
        print("Sending frame over WebRTC (mock): \(frame.count) bytes")
    }
}
