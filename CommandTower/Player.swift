// Player.swift — domain types. Pure, no UI.
import Foundation

/// A table entry: a stable roster-backed identity (id + name) plus the deck
/// they're playing this match (commander + bracket). `id` comes from the roster
/// and NEVER changes for the same person across matches — ratings depend on it.
struct Player: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var name: String
    var commander: String
    var bracket: Int = 3   // 1–5, Wizards Dec 2026 names (see SPEC.md). Metadata only.
    var startingLife: Int = 40
}

// MARK: - Player board state during a game
enum BoardState: Codable, Equatable {
    case alive
    case downed           // life ≤ 0 or knocked out, awaiting claim/revive
    case out(placement: Int)
}

struct BoardPlayer: Identifiable, Equatable {
    let player: Player
    var life: Int
    var state: BoardState = .alive

    var id: UUID { player.id }

    var isAlive: Bool {
        if case .alive = state { return true }
        return false
    }

    var isDowned: Bool {
        if case .downed = state { return true }
        return false
    }
}

// MARK: - Match record (what gets saved)
struct MatchPlayerResult: Codable, Equatable {
    var player: Player
    var placement: Int     // 1 = first
    var tied: Bool
}

struct MatchRecord: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var results: [MatchPlayerResult]   // ordered by placement
    var podSize: Int
}
