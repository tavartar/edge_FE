// edge_FE/Core/WebSocketClient.swift
import Foundation

final class WebSocketClient: NSObject {
    private var ws: URLSessionWebSocketTask?
    private let url: URL

    var onConnected: (() -> Void)?
    var onDisconnected: (() -> Void)?
    var onEvent: (([String: Any]) -> Void)?

    init(url: URL) {
        self.url = url
    }

    func connect() {
        let session = URLSession(configuration: .default, delegate: self, delegateQueue: .main)
        ws = session.webSocketTask(with: url)
        ws?.resume()
        listen()
    }

    func disconnect() {
        ws?.cancel(with: .goingAway, reason: nil)
    }

    func send(json: [String: Any]) {
        guard let ws = ws else { return }
        if let data = try? JSONSerialization.data(withJSONObject: json) {
            let msg = URLSessionWebSocketTask.Message.data(data)
            ws.send(msg) { error in
                if let error = error {
                    print("WS Send error: \(error)")
                }
            }
        }
    }

    private func listen() {
        ws?.receive { [weak self] result in
            switch result {
            case .failure(let err):
                print("WS Receive error: \(err)")
                self?.onDisconnected?()
            case .success(let msg):
                switch msg {
                case .data(let data):
                    if let obj = try? JSONSerialization.jsonObject(with: data),
                       let dict = obj as? [String: Any] {
                        self?.onEvent?(dict)
                    }
                case .string(let text):
                    if let data = text.data(using: .utf8),
                       let obj = try? JSONSerialization.jsonObject(with: data),
                       let dict = obj as? [String: Any] {
                        self?.onEvent?(dict)
                    }
                @unknown default:
                    break
                }
                self?.listen()
            }
        }
    }
}

extension WebSocketClient: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession,
                    webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        print("[WS] Connected")
        onConnected?()
    }

    func urlSession(_ session: URLSession,
                    webSocketTask: URLSessionWebSocketTask,
                    didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
                    reason: Data?) {
        print("[WS] Disconnected")
        onDisconnected?()
    }
}
