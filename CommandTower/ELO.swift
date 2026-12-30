// ELO.swift — placement-based multiplayer ELO. Pure functions, no UI, no storage.
// ELO is ALWAYS derived from match history — never stored as a running total,
// so post-match edits recompute automatically. (See SPEC.md)
import Foundation

enum ELO {
    static let startingElo = 1000.0
    static let kFactor = 32.0

    /// Convert a placement in a pod of n players to a performance score in [0, 1].
    /// 1st = 1.0, last = 0.0, curve tunable (this is Open Item #1 in the spec).
    /// Linear on (n - place) / (n - 1) — 2nd in a 4-pod ≈ 0.667, not the
    /// spec's rough 0.5; the curve shape is exactly what we tune after dogfooding.
    static func score(placement: Int, podSize: Int) -> Double {
        guard podSize > 1 else { return 1.0 }
        return Double(podSize - placement) / Double(podSize - 1)
    }

    /// Ties share the average of the places they span.
    /// "Tie for 3rd" in a 4-pod (places 3 & 4 shared by two players) → each
    /// gets the average of 3rd-place and 4th-place scores.
    static func tiedScore(placement: Int, podSize: Int, tiedPlayers: Int) -> Double {
        guard tiedPlayers > 1 else { return score(placement: placement, podSize: podSize) }
        // players at `placement` span places placement ... placement+tiedPlayers-1
        let scores = (placement..<(placement + tiedPlayers)).map {
            score(placement: min($0, podSize), podSize: podSize)
        }
        return scores.reduce(0, +) / Double(scores.count)
    }

    /// Compute one player's ELO delta for one match against the average
    /// opponent ELO. Classic Elo generalized to multiplayer via the placement score.
    static func delta(myElo: Double, averageOpponentElo: Double, performance: Double,
                      k: Double = kFactor) -> Double {
        let expected = 1.0 / (1.0 + pow(10.0, (averageOpponentElo - myElo) / 400.0))
        return k * (performance - expected)
    }

    /// Full standings derived from the entire match history.
    /// Returns ELO per player *and* per commander (the "is Krenko actually good" view).
    static func standings(from matches: [MatchRecord])
        -> (players: [PlayerStanding], commanders: [CommanderStanding]) {

        // running totals per match, replayed in order — equivalent to deriving,
        // since we replay from the first match every time an edit happens
        var playerElo: [UUID: Double] = [:]
        var playerGames: [UUID: Int] = [:]
        var playerWins: [UUID: Int] = [:]
        var commanderElo: [String: Double] = [:]
        var commanderGames: [String: Int] = [:]
        var commanderWins: [String: Int] = [:]

        var playerNames: [UUID: String] = [:]
        for match in matches {
            for result in match.results {
                let p = result.player
                playerNames[p.id] = p.name
                playerElo[p.id, default: startingElo] = playerElo[p.id, default: startingElo]
                playerGames[p.id, default: 0] += 1
                if result.placement == 1 { playerWins[p.id, default: 0] += 1 }
                commanderElo[p.commander, default: startingElo] = commanderElo[p.commander, default: startingElo]
                commanderGames[p.commander, default: 0] += 1
                if result.placement == 1 { commanderWins[p.commander, default: 0] += 1 }
            }

            // group results by placement for tie handling
            let ties = Dictionary(grouping: match.results) { $0.placement }
            for result in match.results {
                let group = ties[result.placement, default: []]
                let perf = tiedScore(placement: result.placement,
                                     podSize: match.podSize,
                                     tiedPlayers: group.count)
                let me = result.player.id
                let opponents = match.results.filter { $0.player.id != me }
                let avgOpponent = opponents.map { playerElo[$0.player.id] ?? startingElo }
                                           .reduce(0, +) / Double(opponents.count)
                let eloBefore = playerElo[me] ?? startingElo
                let d = delta(myElo: eloBefore, averageOpponentElo: avgOpponent, performance: perf)
                playerElo[me] = eloBefore + d

                let cEloBefore = commanderElo[result.player.commander] ?? startingElo
                let cAvgOpponent = avgOpponent // same opponent pool for the commander view
                let cD = delta(myElo: cEloBefore, averageOpponentElo: cAvgOpponent, performance: perf)
                commanderElo[result.player.commander] = cEloBefore + cD
            }
        }

        let pStanding = playerElo.map { id, elo in
            PlayerStanding(name: playerNames[id], id: id, elo: elo, games: playerGames[id] ?? 0, wins: playerWins[id] ?? 0)
        }
        .sorted { $0.elo > $1.elo }
        let cStanding = commanderElo.map { cmd, elo in
            CommanderStanding(commander: cmd, elo: elo, games: commanderGames[cmd] ?? 0, wins: commanderWins[cmd] ?? 0)
        }
        .sorted { $0.elo > $1.elo }
        return (pStanding, cStanding)
    }
}

struct PlayerStanding: Identifiable {
    var name: String?
    var id: UUID
    var elo: Double
    var games: Int
    var wins: Int
}

struct CommanderStanding: Identifiable {
    var commander: String
    var id: String { commander }
    var elo: Double
    var games: Int
    var wins: Int
}
