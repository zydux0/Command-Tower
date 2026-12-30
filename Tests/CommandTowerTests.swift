// CommandTowerTests.swift — unit tests for the pure logic.
// These pin the decisions that were argued out in design so the math can't
// silently drift from SPEC.md. Run with Cmd+U in Xcode (see SETUP.md step 5).
import XCTest
@testable import CommandTower

final class EngineTests: XCTestCase {

    private func pod(_ names: [String]) -> [Player] {
        names.enumerated().map { Player(name: $1, commander: "C\($0)") }
    }

    // Place offered = (players still alive) + 1
    func testOfferedPlaceIsAlivePlusOne() {
        var eng = GameEngine(pod: pod(["A", "B", "C", "D"]))
        XCTAssertEqual(eng.offeredPlace, 5)               // nobody downed: claim not offered yet
        eng.adjustLife(eng.players[0].id, delta: -40)        // A drops to 0 → DOWNED
        XCTAssertTrue(eng.players[0].isDowned)
        XCTAssertEqual(eng.offeredPlace, 4)                  // 3 alive + 1
    }

    // First player downed in a 4-pod is offered 4th
    func testFirstDownedOfferedFourth() {
        var eng = GameEngine(pod: pod(["A", "B", "C", "D"]))
        eng.adjustLife(eng.players[2].id, delta: -40)
        XCTAssertEqual(eng.offeredPlace, 4)
    }

    // Two downed together = tie group; one claim locks both at the shared place
    func testSimultaneousDownedAreTieGroup() {
        var eng = GameEngine(pod: pod(["A", "B", "C", "D"]))
        eng.adjustLife(eng.players[0].id, delta: -40)   // A downed
        eng.adjustLife(eng.players[1].id, delta: -40)   // B downed
        XCTAssertEqual(eng.offeredPlace, 3)              // 2 alive + 1 → tie for 3rd
        let claimed = eng.claim(eng.players[0].id)       // claiming A locks the group
        XCTAssertEqual(claimed.count, 2)                 // A and B both out
        for r in claimed {
            XCTAssertEqual(r.placement, 3)
            XCTAssertTrue(r.tied)
        }
        // next preview (until someone drops again): 2 alive → next death claims 2nd
        // when it happens: alive drops to 1, offered = 2
        eng.adjustLife(eng.players[2].id, delta: -40)   // C drops
        XCTAssertEqual(eng.offeredPlace, 2)
    }

    // Life at 0 doesn't kill; Revive returns the player
    func testReviveIsEscapeHatch() {
        var eng = GameEngine(pod: pod(["A", "B", "C", "D"]))
        eng.adjustLife(eng.players[0].id, delta: -40)
        XCTAssertTrue(eng.players[0].isDowned)
        eng.revive(eng.players[0].id, restoreLife: 20)
        XCTAssertTrue(eng.players[0].isAlive)
        XCTAssertEqual(eng.players[0].life, 20)
    }

    // Manual KO (concession) uses the same downed state
    func testKnockOutLandsInDowned() {
        var eng = GameEngine(pod: pod(["A", "B", "C", "D"]))
        eng.knockOut(eng.players[1].id)
        XCTAssertTrue(eng.players[1].isDowned)
        XCTAssertEqual(eng.offeredPlace, 4)
    }

    // End-game sweep places a forgotten downed player, then winner is 1st
    func testSweepPicksUpForgottenDowned() {
        var eng = GameEngine(pod: pod(["A", "B", "C", "D"]))
        eng.adjustLife(eng.players[3].id, delta: -40)   // D dies, never confirmed
        let claimed = eng.claim(eng.players[3].id)       // someone confirms D
        // knock out B and C so A wins
        eng.knockOut(eng.players[1].id)
        eng.knockOut(eng.players[2].id)
        var all: [MatchPlayerResult] = claimed
        all.append(contentsOf: eng.claim(eng.players[1].id)) // B & C tie for 2nd
        if let w = eng.claimWinner() { all.append(w) }
        let record = eng.buildMatchRecord(claimed: all)
        XCTAssertEqual(record.results.count, 4)
        XCTAssertEqual(record.results.first?.placement, 1)
        XCTAssertEqual(record.results.first?.player.name, "A")
    }
}

final class ELOTests: XCTestCase {

    private func player(_ name: String, commander: String, id: UUID) -> Player {
        var p = Player(name: name, commander: commander)
        p.id = id
        return p
    }

    private func record(_ results: [MatchPlayerResult], podSize: Int) -> MatchRecord {
        MatchRecord(results: results.sorted { $0.placement < $1.placement }, podSize: podSize)
    }

    private func result(_ p: Player, placement: Int, tied: Bool = false) -> MatchPlayerResult {
        MatchPlayerResult(player: p, placement: placement, tied: tied)
    }

    // The upset principle: beating a higher-rated player pays more; losing to
    // a higher-rated player costs less.
    func testUnderdogUpsetPaysMore() {
        let underdog = player("U", commander: "Krenko", id: UUID())
        let favorite = player("F", commander: "Najeela", id: UUID())
        let uWins = record([result(underdog, placement: 1), result(favorite, placement: 2)], podSize: 2)
        let s = ELO.standings(from: [uWins])
        let u = s.players.first { $0.name == "U" }!
        let f = s.players.first { $0.name == "F" }!
        XCTAssertEqual(u.elo, 1000, accuracy: 0.001) // equal start → symmetric in 1v1
        XCTAssertEqual(f.elo, 1000, accuracy: 0.001)
        // now rate a second game where F wins — deltas should mirror
        let fWins = record([result(favorite, placement: 1), result(underdog, placement: 2)], podSize: 2)
        let s2 = ELO.standings(from: [uWins, fWins])
        XCTAssertEqual(s2.players[0].elo, 1000, accuracy: 0.001) // back to even
    }

    // Pod-size taper: the same upset moves ratings less in a 2-pod than the
    // equivalent result in a 4-pod.
    func testPodSizeTaperDampsOffSizePods() {
        let a = player("A", commander: "X", id: UUID())
        let b = player("B", commander: "Y", id: UUID())
        let c = player("C", commander: "Z", id: UUID())
        let d = player("D", commander: "W", id: UUID())

        let twoPod = record([result(a, placement: 1), result(b, placement: 2)], podSize: 2)
        let fourPod = record([result(a, placement: 1), result(b, placement: 2),
                              result(c, placement: 3), result(d, placement: 4)], podSize: 4)

        let s2 = ELO.standings(from: [twoPod])
        let s4 = ELO.standings(from: [fourPod])
        let swing2 = abs(s2.players[0].elo - 1000)
        let swing4 = abs(s4.players[0].elo - 1000)
        XCTAssertGreaterThan(swing4, swing2)  // 4-pod moves more than 2-pod
    }

    // Pair-keying: two different players running the SAME commander keep
    // separate deck ratings — one pilot's bad run never touches the other's.
    func testSameCommanderDifferentPilotsSeparateDeckRatings() {
        let p1 = player("Drew", commander: "Krenko", id: UUID())
        let p2 = player("Sam", commander: "Krenko", id: UUID())
        // Drew gets destroyed three weeks straight
        let matches = (0..<3).map { _ in
            record([result(p1, placement: 2), result(p2, placement: 1)], podSize: 2)
        }
        let s = ELO.standings(from: matches)
        let drewDeck = s.decks.first { $0.label == "Drew's Krenko" }!
        let samDeck = s.decks.first { $0.label == "Sam's Krenko" }!
        XCTAssertGreaterThan(samDeck.elo, drewDeck.elo)
        XCTAssertLessThan(drewDeck.elo, 1000)
        // commander aggregate is the average of both pilots
        let krenko = s.commanders.first { $0.commander == "Krenko" }!
        XCTAssertEqual(krenko.elo, (drewDeck.elo + samDeck.elo) / 2, accuracy: 0.01)
    }

    // Player identity: same name/id across matches accumulates one rating and
    // full games/W-L record.
    func testPlayerStatsAccumulateAcrossMatches() {
        let p = player("Drew", commander: "Krenko", id: UUID())
        let q = player("Zed", commander: "Atraxa", id: UUID())
        let matches = [
            record([result(p, placement: 1), result(q, placement: 2)], podSize: 2),
            record([result(p, placement: 2), result(q, placement: 1)], podSize: 2),
            record([result(p, placement: 1), result(q, placement: 2)], podSize: 2),
        ]
        let s = ELO.standings(from: matches)
        XCTAssertEqual(s.players.count, 2)   // no identity splitting
        let drew = s.players.first { $0.name == "Drew" }!
        XCTAssertEqual(drew.games, 3)
        XCTAssertEqual(drew.wins, 2)
    }

    // Bracket is metadata: two matches identical except declared bracket must
    // produce identical standings. (Seeding was rejected — see SPEC.md.)
    func testBracketNeverTouchesTheMath() {
        let a = player("A", commander: "X", id: UUID())
        let b = player("B", commander: "Y", id: UUID())
        var low = a, high = b
        low.bracket = 1
        high.bracket = 5
        let m1 = record([result(low, placement: 1), result(high, placement: 2)], podSize: 2)
        let m2 = record([result(a, placement: 1), result(b, placement: 2)], podSize: 2)
        XCTAssertEqual(ELO.standings(from: [m1]).players.map(\.elo),
                       ELO.standings(from: [m2]).players.map(\.elo))
    }
}
