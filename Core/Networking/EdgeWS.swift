//
//  EdgeWS.swift
//

import Foundation

class EdgeWS {
    var webSocketTask: URLSessionWebSocketTask?

    func connect() {
        let url = URL(string: "ws://localhost:3001/ws")!
        webSocketTask = URLSession.shared.webSocketTask(with: url)
        webSocketTask?.resume()

        listen()
    }

    func listen() {
        webSocketTask?.receive { result in
            switch result {
            case .failure(let error):
                print("WS error: \(error)")
            case .success(let message):
                switch message {
                case .data(let data):
                    print("Received binary: \(data.count) bytes")
                case .string(let text):
                    print("Received text: \(text)")
                @unknown default:
                    break
                }
            }

            self.listen() // Recursive call to keep listening
        }
    }

    func send(data: Data) {
        let message = URLSessionWebSocketTask.Message.data(data)
        webSocketTask?.send(message) { error in
            if let error = error {
                print("Send error: \(error)")
            }
        }
    }
}
