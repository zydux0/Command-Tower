// ELO.swift — placement-based multiplayer ELO. Pure functions, no UI, no storage.
// ELO is ALWAYS derived from match history — never stored as a running total,
// so post-match edits recompute automatically. (See SPEC.md)
//
// Three tunables (values from Hailey's sims in notes/elo_sim*.py, dogfood-tunable):
//   1. placement→score curve       (linear below)
//   2. K-factor                    (32)
//   3. pod-size taper               (4 players = full weight)
//
// Bracket (1–5) is PURE METADATA: stored per deck per match, never enters this
// file. Deck ratings are keyed to (player, commander) pairs.
import Foundation

enum ELO {
    static let startingElo = 1000.0
    static let kFactor = 32.0

    /// Pod-size taper: Commander is built for 4 players; off-size pods should
    /// move ratings less. Table matches Hailey's sim.
    static func podSizeFactor(_ n: Int) -> Double {
        switch n {
        case 4: return 1.0
        case 3, 5: return 0.85
        case 2, 6: return 0.7
        default: return 0.55
        }
    }

    /// Convert a placement in a pod of n players to a performance score in [0, 1].
    /// 1st = 1.0, last = 0.0. Linear on (n - place) / (n - 1).
    static func score(placement: Int, podSize: Int) -> Double {
        guard podSize > 1 else { return 1.0 }
        return Double(podSize - placement) / Double(podSize - 1)
    }

    /// Ties share the average of the places they span.
    /// "Tie for 3rd" in a 4-pod (places 3 & 4 shared by two players) → each
    /// gets the average of 3rd-place and 4th-place scores.
    static func tiedScore(placement: Int, podSize: Int, tiedPlayers: Int) -> Double {
        guard tiedPlayers > 1 else { return score(placement: placement, podSize: podSize) }
        let scores = (placement..<(placement + tiedPlayers)).map {
            score(placement: min($0, podSize), podSize: podSize)
        }
        return scores.reduce(0, +) / Double(scores.count)
    }

    /// Classic Elo generalized to multiplayer via the placement score.
    static func delta(myElo: Double, averageOpponentElo: Double, performance: Double,
                      k: Double = kFactor) -> Double {
        let expected = 1.0 / (1.0 + pow(10.0, (averageOpponentElo - myElo) / 400.0))
        return k * (performance - expected)
    }

    /// Full standings derived from the entire match history.
    /// Ratings:
    ///   - per PLAYER (primary leaderboard)
    ///   - per DECK, keyed to the (player, commander) pair — "my Krenko is 1300"
    ///   - per COMMANDER as an aggregate (average of its pilots' deck ratings)
    static func standings(from matches: [MatchRecord])
        -> (players: [PlayerStanding], decks: [DeckStanding], commanders: [CommanderStanding]) {

        var playerElo: [UUID: Double] = [:]
        var playerGames: [UUID: Int] = [:]
        var playerWins: [UUID: Int] = [:]
        var playerNames: [UUID: String] = [:]

        // deck = (player, commander) pair; opponents' deck ELO averaged over the table
        var deckElo: [String: Double] = [:]
        var deckGames: [String: Int] = [:]
        var deckWins: [String: Int] = [:]
        var deckLabels: [String: String] = [:]   // pair key -> "Player's Commander"
        var deckCommanders: [String: String] = [:]

        func deckKey(_ p: Player) -> String { "\(p.id.uuidString)|\(p.commander)" }

        for match in matches {
            // player + deck bookkeeping
            for result in match.results {
                let p = result.player
                playerNames[p.id] = p.name
                playerElo[p.id, default: startingElo] = playerElo[p.id, default: startingElo]
                playerGames[p.id, default: 0] += 1
                if result.placement == 1 { playerWins[p.id, default: 0] += 1 }

                let dk = deckKey(p)
                deckLabels[dk] = "\(p.name)'s \(p.commander)"
                deckCommanders[dk] = p.commander
                deckElo[dk, default: startingElo] = deckElo[dk, default: startingElo]
                deckGames[dk, default: 0] += 1
                if result.placement == 1 { deckWins[dk, default: 0] += 1 }
            }

            let ties = Dictionary(grouping: match.results) { $0.placement }
            let k = kFactor * podSizeFactor(match.podSize)

            for result in match.results {
                let me = result.player
                let perf = tiedScore(placement: result.placement,
                                     podSize: match.podSize,
                                     tiedPlayers: ties[result.placement, default: []].count)
                let others = match.results.filter { $0.player.id != me.id }

                // player rating vs average opponent PLAYER elo
                let avgOpp = others.map { playerElo[$0.player.id] ?? startingElo }
                                   .reduce(0, +) / Double(others.count)
                let pBefore = playerElo[me.id] ?? startingElo
                playerElo[me.id] = pBefore + delta(myElo: pBefore, averageOpponentElo: avgOpp,
                                                   performance: perf, k: k)

                // deck rating vs average opponent DECK elo
                let dk = deckKey(me)
                let avgOppDeck = others.map { deckElo[deckKey($0.player)] ?? startingElo }
                                       .reduce(0, +) / Double(others.count)
                let dBefore = deckElo[dk] ?? startingElo
                deckElo[dk] = dBefore + delta(myElo: dBefore, averageOpponentElo: avgOppDeck,
                                              performance: perf, k: k)
            }
        }

        let pStanding = playerElo.map { id, elo in
            PlayerStanding(name: playerNames[id], id: id, elo: elo,
                           games: playerGames[id] ?? 0, wins: playerWins[id] ?? 0)
        }
        .sorted { $0.elo > $1.elo }

        let dStanding = deckElo.map { (key, elo) in
            DeckStanding(key: key, label: deckLabels[key] ?? key,
                         commander: deckCommanders[key] ?? key, elo: elo,
                         games: deckGames[key] ?? 0, wins: deckWins[key] ?? 0)
        }
        .sorted { $0.elo > $1.elo }

        // commander aggregate: average of its pilots' deck ratings (a stat, not a rating)
        let byCommander = Dictionary(grouping: dStanding, by: \.commander)
        let cStanding = byCommander.map { cmd, decks in
            CommanderStanding(commander: cmd,
                              elo: decks.map(\.elo).reduce(0, +) / Double(decks.count),
                              games: decks.map(\.games).reduce(0, +),
                              wins: decks.map(\.wins).reduce(0, +))
        }
        .sorted { $0.elo > $1.elo }

        return (pStanding, dStanding, cStanding)
    }
}

struct PlayerStanding: Identifiable {
    var name: String?
    var id: UUID
    var elo: Double
    var games: Int
    var wins: Int
}

/// One (player, commander) pair. Ratings are separate per pilot — one person's
/// bad Krenko run never touches another Krenko player's rating.
struct DeckStanding: Identifiable {
    var key: String
    var id: String { key }
    var label: String    // "Drew's Krenko"
    var commander: String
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
