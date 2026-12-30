// MatchStore.swift — persistence + the player roster (identity resolution).
// JSON file in Documents for the spike. SQLite comes in the Harden phase.
//
// Roster: a "player" is a stable identity (id + name). Ratings key off the id,
// so the same person across games is the same entity. Typed names are resolved
// case-insensitively against the roster; unknown names create new players.
// This is the v1-sized slice of the v2 claim/merge vision (see SPEC.md).
import Foundation

@MainActor
final class MatchStore: ObservableObject {
    @Published private(set) var matches: [MatchRecord] = []
    @Published private(set) var roster: [Player] = []   // identities: id + name matter here
    @Published private(set) var lastPod: [Player] = []

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = dir.appendingPathComponent("matches.json")
        load()
    }

    /// Resolve a typed name against the roster, returning a stable Player
    /// identity. `commander`/`bracket` describe THIS match's deck — they're
    /// attached to the returned entry but never overwrite the roster identity.
    func resolvePlayer(name: String, commander: String, bracket: Int) -> Player {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let existing = roster.first(where: { $0.name.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            var entry = existing          // keep the stable id
            entry.commander = commander
            entry.bracket = bracket
            return entry
        }
        var fresh = Player(name: trimmed, commander: commander, bracket: bracket)
        fresh.id = UUID()
        roster.append(fresh)
        persist()
        return fresh
    }

    func save(_ record: MatchRecord, pod: [Player]) {
        matches.append(record)
        lastPod = pod
        persist()
    }

    /// Post-match editing: delete a match. ELO recomputes because it's derived.
    func delete(_ record: MatchRecord) {
        matches.removeAll { $0.id == record.id }
        persist()
    }

    private func persist() {
        let payload = StorePayload(matches: matches, roster: roster, lastPod: lastPod)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let payload = try? JSONDecoder().decode(StorePayload.self, from: data) else { return }
        matches = payload.matches
        roster = payload.roster
        lastPod = payload.lastPod
    }
}

private struct StorePayload: Codable {
    var matches: [MatchRecord]
    var roster: [Player]
    var lastPod: [Player]
}
