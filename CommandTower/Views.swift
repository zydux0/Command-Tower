// Views.swift — spike UI. Deliberately ugly: system colors, no art, hardcoded
// life totals. The point is the FLOW, not the pixels. (See SPEC.md: spike phase)
import SwiftUI

// MARK: - Home
struct HomeView: View {
    @EnvironmentObject var store: MatchStore
    @State private var path: [Screen] = []

    enum Screen: Hashable {
        case podSetup
        case leaderboard
        case game([Player])
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 24) {
                Button("New Game") { path.append(.podSetup) }
                    .font(.title.bold()).padding().frame(maxWidth: .infinity)
                    .background(Color.green).foregroundStyle(.white).cornerRadius(12)
                if !store.lastPod.isEmpty {
                    Button("Repeat last pod (\(store.lastPod.count) players)") {
                        path.append(.podSetup)
                    }
                    .frame(maxWidth: .infinity).padding()
                }
                Button("Leaderboard") { path.append(.leaderboard) }
                    .frame(maxWidth: .infinity).padding()
                Spacer()
            }
            .padding()
            .navigationTitle("Command Tower")
            .navigationDestination(for: Screen.self) { screen in
                switch screen {
                case .podSetup: PodSetupView(repeatPod: store.lastPod) { pod in
                    path.append(.game(pod))
                }
                case .leaderboard: LeaderboardView()
                case .game(let pod):
                    TrackerView(game: GameScreenModel(pod: pod), pod: pod)
                }
            }
        }
    }
}

// MARK: - Pod setup
struct PodSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: MatchStore
    var onGo: ([Player]) -> Void

    @State private var players: [Player] = []
    private let pendingRepeat: [Player]

    init(repeatPod: [Player], onGo: @escaping ([Player]) -> Void) {
        _players = State(initialValue: (0..<4).map { _ in Player(name: "", commander: "") })
        self.pendingRepeat = repeatPod.isEmpty
            ? []
            : repeatPod
        self.onGo = onGo
    }

    var body: some View {
        Form {
            Section("Pod") {
                ForEach($players) { $p in
                    TextField("Player name", text: $p.name)
                    TextField("Commander", text: $p.commander)
                    Picker("Bracket", selection: $p.bracket) {
                        Text("1 · Exhibition").tag(1)
                        Text("2 · Battlecruiser").tag(2)
                        Text("3 · Clash").tag(3)
                        Text("4 · High-Power").tag(4)
                        Text("5 · Unlimited").tag(5)
                    }
                }
                .onDelete { players.remove(atOffsets: $0) }
                Button("Add player") {
                    if players.count < 6 { players.append(Player(name: "", commander: "")) }
                }
                if !pendingRepeat.isEmpty {
                    Button("Use last pod") { players = pendingRepeat }
                }
            }
            Section {
                Button("Start Game") {
                    // resolve names against the roster → stable identities
                    let pod = players
                        .filter { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }
                        .map { store.resolvePlayer(name: $0.name, commander: $0.commander, bracket: $0.bracket) }
                    onGo(pod)
                }
                .disabled(namedCount < 2)
            } footer: {
                Text(namedCount < 2 ? "Name at least 2 players" : "")
            }
        }
        .navigationTitle("New Game")
    }

    private var namedCount: Int {
        players.filter { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }.count
    }
}

// MARK: - Tracker (the load-bearing screen)
struct TrackerView: View {
    @EnvironmentObject var store: MatchStore
    @ObservedObject var game: GameScreenModel
    let pod: [Player]
    @State private var showSweep = false

    var body: some View {
        VStack(spacing: 8) {
            ForEach(game.players) { bp in
                PlayerCardView(player: bp, game: game)
            }
            HStack {
                Button("Undo") { game.undo() }
                    .disabled(!game.canUndo)
                Spacer()
                if game.aliveCount == 1 {
                    Button("Claim 1st & End") { game.claimWinnerAndEnd(); showSweep = true }
                        .buttonStyle(.borderedProminent)
                } else {
                    Text("\(game.aliveCount) alive")
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .navigationTitle("Tracker")
        .sheet(isPresented: $showSweep) {
            EndSweepView(game: game, pod: pod) {
                store.save($0, pod: pod)
                showSweep = false
                // pop to home — root
            }
        }
    }
}

// MARK: - One player card
struct PlayerCardView: View {
    let player: BoardPlayer
    @ObservedObject var game: GameScreenModel

    var body: some View {
        Group {
            switch player.state {
            case .alive:
                aliveCard
            case .downed:
                downedCard
            case .out(let placement):
                Text("\(player.player.name) — \(ordinal(placement))")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity).padding()
                    .background(Color(.systemGray5))
                    .cornerRadius(8)
            }
        }
    }

    private var aliveCard: some View {
        VStack(spacing: 4) {
            HStack {
                Text(player.player.name).bold()
                Spacer()
                Text("\(player.player.commander)").font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Button("-5") { game.adjustLife(player.id, delta: -5) }
                Button("-1") { game.adjustLife(player.id, delta: -1) }
                Text("\(player.life)").font(.largeTitle.bold()).frame(maxWidth: .infinity)
                Button("+1") { game.adjustLife(player.id, delta: 1) }
                Button("+5") { game.adjustLife(player.id, delta: 5) }
                Button("KO") { game.knockOut(player.id) }
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .background(Color(.systemGray6)).cornerRadius(8)
    }

    private var downedCard: some View {
        VStack(spacing: 6) {
            Text(player.player.name).bold()
            Text("DOWNED").font(.caption).foregroundStyle(.red)
            HStack {
                Button("Revive") { game.revive(player.id) }
                Button(game.downedCount > 1
                       ? "Claim tie for \(ordinal(game.offeredPlace))"
                       : "Claim \(ordinal(game.offeredPlace))") {
                    game.claim(player.id)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(Color.red.opacity(0.15)).cornerRadius(8)
    }

    private func ordinal(_ n: Int) -> String {
        let suf = [1: "st", 2: "nd", 3: "rd"][n % 10] ?? "th"
        if (11...13).contains(n % 100) { return "\(n)th" }
        return "\(n)\(suf)"
    }
}

// MARK: - End sweep
struct EndSweepView: View {
    @EnvironmentObject var store: MatchStore
    let game: GameScreenModel
    let pod: [Player]
    var onDone: (MatchRecord) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("End of game").font(.title.bold())
            Text("Any unconfirmed players get placed now:").font(.caption)
            let record = game.finishMatch()
            ForEach(record.results) { r in
                Text("\(r.player.name) — \(r.placement)\(r.tied ? " (tie)" : "")")
            }
            Button("Save Match") { onDone(record) }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - Leaderboard
struct LeaderboardView: View {
    @EnvironmentObject var store: MatchStore
    enum Board: String, CaseIterable { case players = "Players", decks = "Decks", commanders = "Commanders" }
    @State private var board: Board = .players

    var body: some View {
        let standings = ELO.standings(from: store.matches)
        List {
            Picker("Board", selection: $board) {
                ForEach(Board.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            switch board {
            case .players:
                ForEach(standings.players) { p in
                    HStack {
                        Text(p.name ?? "?")
                        Spacer()
                        Text("ELO \(Int(p.elo.rounded())) · \(p.wins)W-\(p.games - p.wins)L (\(p.games))")
                    }
                }
            case .decks:
                ForEach(standings.decks) { d in
                    HStack {
                        Text(d.label)
                        Spacer()
                        Text("ELO \(Int(d.elo.rounded())) · \(d.wins)W-\(d.games - d.wins)L")
                    }
                }
            case .commanders:
                ForEach(standings.commanders) { c in
                    HStack {
                        Text(c.commander)
                        Spacer()
                        Text("avg \(Int(c.elo.rounded())) · \(c.wins)W-\(c.games - c.wins)L")
                    }
                }
            }
        }
        .navigationTitle("Leaderboard")
    }
}
