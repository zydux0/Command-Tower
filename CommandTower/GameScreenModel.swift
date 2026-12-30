// GameScreenModel.swift — UI-facing wrapper around the pure GameEngine.
// Keeps the undo stack here; engine stays pure.
import SwiftUI

@MainActor
final class GameScreenModel: ObservableObject {
    @Published private(set) var engine: GameEngine
    private var undoStack: [UndoStep] = []

    init(pod: [Player]) {
        self.engine = GameEngine(pod: pod)
    }

    // MARK: forwarding for the views
    var players: [BoardPlayer] { engine.players }
    var offeredPlace: Int { engine.offeredPlace }
    var downedCount: Int { engine.downedCount }
    var aliveCount: Int { engine.aliveCount }

    var lastClaimed: [MatchPlayerResult] = []
    var gameEnded = false

    func adjustLife(_ id: UUID, delta: Int) {
        undoStack.append(.lifeChange(id: id, delta: -delta, prevState: state(of: id)))
        engine.adjustLife(id, delta: delta)
    }

    func revive(_ id: UUID) {
        undoStack.append(.stateChange(id: id, prevState: state(of: id), prevLife: life(of: id)))
        engine.revive(id)
    }

    func knockOut(_ id: UUID) {
        undoStack.append(.stateChange(id: id, prevState: state(of: id), prevLife: life(of: id)))
        engine.knockOut(id)
    }

    /// Claim for a downed player. If a tie group is downed, this locks them all.
    func claim(_ id: UUID) {
        undoStack.append(.stateChange(id: id, prevState: state(of: id), prevLife: life(of: id)))
        lastClaimed.append(contentsOf: engine.claim(id))
    }

    func claimWinnerAndEnd() {
        if let win = engine.claimWinner() {
            lastClaimed.append(win)
        }
        gameEnded = true
    }

    var canUndo: Bool { !undoStack.isEmpty }

    func undo() {
        guard let step = undoStack.popLast() else { return }
        switch step {
        case .lifeChange(let id, let delta, let prevState):
            engine.adjustLifeRaw(id, delta: delta)
            setState(id, prevState)
        case .stateChange(let id, let prevState, let prevLife):
            setState(id, prevState)
            engine.setLife(id, life: prevLife)
        }
    }

    // MARK: helpers
    private func state(of id: UUID) -> BoardState { players.first(where: { $0.id == id })?.state ?? .alive }
    private func life(of id: UUID) -> Int { players.first(where: { $0.id == id })?.life ?? 0 }
    private func setState(_ id: UUID, _ state: BoardState) { engine.setState(id, state: state) }

    enum UndoStep {
        case lifeChange(id: UUID, delta: Int, prevState: BoardState)
        case stateChange(id: UUID, prevState: BoardState, prevLife: Int)
    }

    /// Build the final record once the end-of-game sweep is confirmed.
    func finishMatch() -> MatchRecord {
        engine.buildMatchRecord(claimed: lastClaimed)
    }
}

extension GameEngine {
    /// Raw setters for undo support (UI layer only; engine math never uses these).
    mutating func adjustLifeRaw(_ id: UUID, delta: Int) {
        if let i = players.firstIndex(where: { $0.id == id }) {
            players[i].life += delta
        }
    }
    mutating func setLife(_ id: UUID, life: Int) {
        if let i = players.firstIndex(where: { $0.id == id }) {
            players[i].life = life
        }
    }
    mutating func setState(_ id: UUID, state: BoardState) {
        if let i = players.firstIndex(where: { $0.id == id }) {
            players[i].state = state
        }
    }
}
