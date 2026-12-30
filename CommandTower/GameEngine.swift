// GameEngine.swift — the downed/claim state machine. Pure, no UI.
// Load-bearing code: everything downstream (ELO, stats) trusts this.
import Foundation

/// In-memory state of one game being played.
struct GameEngine {
    private(set) var players: [BoardPlayer]

    init(pod: [Player]) {
        self.players = pod.map { BoardPlayer(player: $0, life: $0.startingLife) }
    }

    var aliveCount: Int { players.filter(\.isAlive).count }
    var downedCount: Int { players.filter(\.isDowned).count }

    /// The place a DOWNED player would claim right now: (alive) + 1.
    /// Everyone currently DOWNED-unclaimed shares this place as a tie group.
    var offeredPlace: Int { aliveCount + 1 }

    var isOver: Bool { aliveCount + downedCount <= 1 }
    var winner: BoardPlayer? { players.first(where: { $0.isAlive && aliveCount == 1 }) }

    // MARK: Life changes

    mutating func adjustLife(_ id: UUID, delta: Int) {
        guard let i = index(of: id) else { return }
        players[i].life += delta
        // Life ≤ 0 proposes death; it never records one on its own.
        if players[i].life <= 0, players[i].isAlive {
            players[i].state = .downed
        }
        // Revive-by-math: back above 0 while downed? Leave downed —
        // a human confirms intent (Revive button). Two-phase commit.
    }

    // MARK: State machine transitions

    mutating func revive(_ id: UUID, restoreLife: Int? = nil) {
        guard let i = index(of: id), case .downed = players[i].state else { return }
        if let restore = restoreLife {
            players[i].life = max(restore, 1)
        } else if players[i].life <= 0 {
            players[i].life = 1
        }
        players[i].state = .alive
    }

    /// Manual knock-out: concessions, leaving early, game called. Same DOWNED state.
    mutating func knockOut(_ id: UUID) {
        guard let i = index(of: id), players[i].isAlive else { return }
        players[i].state = .downed
    }

    /// Claim Xth place for one downed player. If others are downed with them,
    /// they are a tie group — one claim locks the whole group into the same place.
    mutating func claim(_ id: UUID) -> [MatchPlayerResult] {
        guard let claimer = players.first(where: { $0.id == id }), claimer.isDowned else { return [] }
        let place = offeredPlace
        let tieGroup = players.filter(\.isDowned).map(\.id)
        var results: [MatchPlayerResult] = []
        for tid in tieGroup {
            guard let i = index(of: tid) else { continue }
            players[i].state = .out(placement: place)
            results.append(MatchPlayerResult(player: players[i].player, placement: place, tied: tieGroup.count > 1))
        }
        return results
    }

    /// Claim 1st for the last player standing. Triggers end of game.
    mutating func claimWinner() -> MatchPlayerResult? {
        guard let w = winner else { return nil }
        guard let i = index(of: w.id) else { return nil }
        players[i].state = .out(placement: 1)
        return MatchPlayerResult(player: w.player, placement: 1, tied: false)
    }

    /// End-of-game sweep: any player still downed when the game is called
    /// gets a place from the same math (all downed together = tie group).
    /// Safety net for 1am brains. Call after the winner claims 1st.
    mutating func sweepRemainder() -> [MatchPlayerResult] {
        var results: [MatchPlayerResult] = []
        // All remaining downed players are, by the tie rule, one tie group
        if let first = players.first(where: \.isDowned) {
            results.append(contentsOf: claim(first.id))
        }
        // Edge: game called early with multiple players still alive.
        // The winner claims 1st first; anyone else alive ties for 2nd.
        if aliveCount > 0 {
            let place = aliveCount + 1
            for p in players where p.isAlive {
                if let i = index(of: p.id) {
                    players[i].state = .out(placement: place)
                    results.append(MatchPlayerResult(player: players[i].player, placement: place, tied: true))
                }
            }
        }
        return results
    }

    /// Build the final match record. `claimed` are results already claimed
    /// (in claim order); remainder is swept in.
    func buildMatchRecord(claimed: [MatchPlayerResult]) -> MatchRecord {
        var all = claimed
        var eng = self
        all.append(contentsOf: eng.sweepRemainder())
        all.sort { $0.placement < $1.placement }
        return MatchRecord(results: all, podSize: players.count)
    }

    private func index(of id: UUID) -> Int? { players.firstIndex(where: { $0.id == id }) }
}
