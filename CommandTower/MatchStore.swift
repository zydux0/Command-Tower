// MatchStore.swift — persistence. JSON file in Documents for the spike.
// SQLite comes in the Harden phase (see RECORD.md process plan).
import Foundation

@MainActor
final class MatchStore: ObservableObject {
    @Published private(set) var matches: [MatchRecord] = []
    @Published private(set) var lastPod: [Player] = []

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = dir.appendingPathComponent("matches.json")
        load()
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
        let payload = StorePayload(matches: matches, lastPod: lastPod)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let payload = try? JSONDecoder().decode(StorePayload.self, from: data) else { return }
        matches = payload.matches
        lastPod = payload.lastPod
    }
}

private struct StorePayload: Codable {
    var matches: [MatchRecord]
    var lastPod: [Player]
}
