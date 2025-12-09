struct KaraokePerformanceScoredPayload: Codable {
    let user_id: String
    let song_id: String
    let score: Double
    let comments: String
}

struct BcccRoundResultPayload: Codable {
    let round_number: Double
    let symbol_results: [String]
    struct BcccRoundResultPayload_Payouts: Codable {
        let user_id: String
        let amount: Double
    }
    let payouts: [BcccRoundResultPayload_Payouts]
}

struct SystemOutroMessagePayload: Codable {
    let message: String
}