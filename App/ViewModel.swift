// ViewModel.swift
import Foundation
import SwiftUI

class ViewModel: ObservableObject {
    @Published var isConnected: Bool = false
    @Published var currentUserID: String = ""
    @Published var userDisplayName: String = ""
    @Published var karaokeScore: karaoke_scoring_updatePayload? = nil
    @Published var bauCuaResult: [String: Int] = [:]
    @Published var outroMessage: String? = nil
    @Published var currentPhase: SessionPhase = .pre

    var sessionID: String = ""
    var ws: WebSocketClient?

    func connectWS() {
        ws = WebSocketClient()
        ws?.connect()

        ws?.onConnected = {
            DispatchQueue.main.async {
                self.isConnected = true
            }
        }

        ws?.onDisconnected = {
            DispatchQueue.main.async {
                self.isConnected = false
            }
        }

        ws?.onEventData = { data in
            do {
                let event = try JSONDecoder().decode(ProtocolEvent.self, from: data)
                switch (event.namespace, event.event) {

                case ("phone", PhoneEvent.phone_user_registered.rawValue):
                    if let payload = PayloadRegistry.decode(namespace: "phone", event: "phone_user_registered", payload: event.payload.rawValue) as? phone_user_registeredPayload {
                        DispatchQueue.main.async {
                            self.currentUserID = payload.user_id
                            self.userDisplayName = payload.user_name
                            print("Registered as \(payload.user_name) in group \(payload.group_id)")
                        }
                    }

                case ("karaoke", KaraokeEvent.karaoke_song_registration_accepted.rawValue):
                    if let payload = PayloadRegistry.decode(namespace: "karaoke", event: "karaoke_song_registration_accepted", payload: event.payload.rawValue) as? karaoke_song_registration_acceptedPayload {
                        print("✅ Song accepted: \(payload.song_title) for \(payload.member_name)")
                    }

                // 🎤 Karaoke scoring update
                case ("karaoke", KaraokeEvent.karaoke_scoring_update.rawValue):
                    if let payload = PayloadRegistry.decode(namespace: "karaoke", event: "karaoke_scoring_update", payload: event.payload.rawValue) as? karaoke_scoring_updatePayload {
                        DispatchQueue.main.async {
                            self.karaokeScore = payload
                        }
                    }

                case ("bccc", BcccEvent.bccc_session_configured.rawValue):
                    if let payload = PayloadRegistry.decode(namespace: "bccc", event: "bccc_session_configured", payload: event.payload.rawValue) as? bccc_session_configuredPayload {
                        print("✅ Bầu Cua session created: \(payload.session_name) by host \(payload.host_id)")
                    }

                // 🎲 Bầu Cua results
                case ("bccc", BcccEvent.bccc_vote_results.rawValue):
                    if let payload = PayloadRegistry.decode(namespace: "bccc", event: "bccc_vote_results", payload: event.payload.rawValue) as? bccc_vote_resultsPayload {
                        if let decoded = payload.results.mapValues({ ($0.value as? Int) ?? 0 }) as? [String: Int] {
                            DispatchQueue.main.async {
                                self.bauCuaResult = decoded
                            }
                        }
                    }

                // 🔄 System phase change
                case ("system", "system_phase_changed"):
                    if let payload = event.payload.rawValue as? [String: Any],
                       let phaseRaw = payload["phase"] as? String,
                       let newPhase = SessionPhase(rawValue: phaseRaw) {
                        DispatchQueue.main.async {
                            self.currentPhase = newPhase
                            print("🔄 Phase changed to: \(newPhase)")
                        }
                    }

                // 💬 Outro message from AI
                case ("system", "system_outro_message"):
                    if let payload = event.payload.rawValue as? [String: Any],
                       let msg = payload["message"] as? String {
                        DispatchQueue.main.async {
                            self.outroMessage = msg
                        }
                    }

                default:
                    print("Unhandled event: \(event.namespace).\(event.event)")
                }
            } catch {
                print("❌ Failed to decode protocol event: \(error)")
            }
        }
    }

    func requestOutroMessage() {
        let event = ProtocolEvent(
            namespace: "system",
            event: "system_generate_outro",
            direction: "c→s",
            phase: "post",
            payload: try! AnyCodable(["session_id": sessionID])
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }

    // MARK: - USER REGISTRATION
    func sendJoinRoom(userName: String, groupCode: String) {
        let payload = phone_join_roomPayload(
            user_name: userName,
            room_code: groupCode,
            device_id: UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
        )

        let event = ProtocolEvent(
            namespace: "phone",
            event: PhoneEvent.phone_join_room.rawValue,
            direction: "c→s",
            phase: "pre_session",
            payload: try! AnyCodable(payload)
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }

    // MARK: - KARAOKE REGISTRATION
    func submitKaraokeSong(title: String, youtubeURL: String, tone: String, producer: String) {
        let payload = karaoke_song_registeredPayload(
            user_id: currentUserID,
            member_name: userDisplayName,
            song_title: title,
            youtube_id: youtubeURL.isEmpty ? nil : youtubeURL,
            tone: tone,
            producer: producer
        )

        let event = ProtocolEvent(
            namespace: "karaoke",
            event: KaraokeEvent.karaoke_song_registered.rawValue,
            direction: "c→s",
            phase: "pre_session",
            payload: try! AnyCodable(payload)
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }

    // MARK: - BCCC SESSION SETUP
    func submitBauCuaSetup(sessionName: String, minBet: String, maxBet: String, rounds: String, currency: String) {
        guard let min = Int(minBet), let max = Int(maxBet), let roundCount = Int(rounds) else {
            print("Invalid number input")
            return
        }

        let payload = bccc_session_setupPayload(
            session_name: sessionName,
            min_bet: Double(min),
            max_bet: Double(max),
            rounds: Double(roundCount),
            currency: currency
        )

        let event = ProtocolEvent(
            namespace: "bccc",
            event: BcccEvent.bccc_session_setup.rawValue,
            direction: "c→s",
            phase: "pre_session",
            payload: try! AnyCodable(payload)
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }

    func startKaraokeSong(singerID: String) {
        let payload = karaoke_song_startedPayload(song_id: singerID)

        let event = ProtocolEvent(
            namespace: "karaoke",
            event: KaraokeEvent.karaoke_song_started.rawValue,
            direction: "c→s",
            phase: "in_session",
            payload: try! AnyCodable(payload)
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }

    func completeKaraokeSong(songID: String) {
        let payload = karaoke_song_completedPayload(song_id: songID)

        let event = ProtocolEvent(
            namespace: "karaoke",
            event: KaraokeEvent.karaoke_song_completed.rawValue,
            direction: "c→s",
            phase: "in_session",
            payload: try! AnyCodable(payload)
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }

    func openBauCuaBetting() {
        let event = ProtocolEvent(
            namespace: "bccc",
            event: BcccEvent.bccc_vote_opened.rawValue,
            direction: "c→s",
            phase: "in_session",
            payload: try! AnyCodable(bccc_vote_openedPayload(vote_id: "round1"))
        )
        ws?.send(json: event)
    }

    func closeBauCuaBetting() {
        let event = ProtocolEvent(
            namespace: "bccc",
            event: BcccEvent.bccc_vote_closed.rawValue,
            direction: "c→s",
            phase: "in_session",
            payload: try! AnyCodable(bccc_vote_closedPayload(vote_id: "round1"))
        )
        ws?.send(json: event)
    }

    func rollBauCuaDice() {
        let result = ["Fish", "Tiger", "Crab"]

        let event = ProtocolEvent(
            namespace: "bccc",
            event: "bccc_roll_result",
            direction: "c→s",
            phase: "in_session",
            payload: try! AnyCodable(["symbols": result])
        )

        if let data = try? JSONEncoder().encode(event) {
            ws?.send(data: data)
        }
    }
}

// MARK: - SessionPhase Enum
enum SessionPhase: String {
    case pre, inSession = "in", post, unknown
}

