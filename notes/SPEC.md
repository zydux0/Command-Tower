# Spec — Commander Life Tracker (v1)

**One-liner:** a Commander (MTG) life tracker that doubles as an automatic match logger — the tracker does the stat-entry work *during* the game so there is zero post-game data entry.

## Decisions (locked)
- **Platform:** iOS-native, SwiftUI. Keep game logic (placements, ELO math) as pure Swift functions, no UI coupling, for cheap insurance if we ever port.
- **Format:** Commander only. 1v1 Commander is just a 2-player pod — one code path, pod size is a number.
- **Distribution:** Apple App Store. Pre-ship requirement: WotC Fan Content Policy (disclaimers, no WotC logos in icon, mind monetization clauses — read current policy text before shipping).
- **Device model:** shared device (one phone at the table). Everyone-else-installs is v2+ at earliest.
- **Players:** unregistered players are first-class. A player is a name (+ optional UUID); accounts attach later if ever.
- **Data:** local SQLite, JSON export/import for backup, Scryfall autocomplete cached. No accounts, no cloud, no network needed to play.
- **ELO:** derived, never stored as a running total — recomputes from match history so post-match edits Just Work. Placement-based multiplayer math: finish position → score (1st=1.0, 2nd=0.5, 3rd≈0.25, last=0; curve tunable), delta computed vs. average opponent ELO. Ties average the shared places (tie for 3rd in a 4-man = avg of 3rd & 4th points).

## Core loop (MVP)
1. **Start game** → name each player, type commander (Scryfall autocomplete — keyless API, free, gives art + color identity)
2. **Play** → big +/- life buttons
3. **Deaths** → two-phase commit: life ≤ 0 (or manual "knock out") puts player DOWNED, not out
4. **Claim** → player card shows **Revive** / **Claim Xth place**; place = (players still alive) + 1, computed live
5. **Game ends** → last standing claims 1st, end-game sweep confirms stragglers, match saved, ELO auto-adjusted

## Load-bearing design (get this right first)
- **Downed/claim state machine:** ALIVE →(life ≤ 0 | knock out)→ DOWNED →(Revive)→ ALIVE; →(Claim)→ OUT(placement recorded). Life at 0 doesn't always mean dead (Platinum Angel, miscounted combat) — a human confirms intent.
- **Tie rule:** a tie is whoever is DOWNED-unclaimed simultaneously. Downed together, tied together. One tap on a tied player's claim claims the whole tie group (default); optional "resolve order separately" for strict tables.
- **Undo:** tap-to-undo on life changes + Revive as the universal escape hatch. Garbage-in-garbage-out is the death of a stats app.
- **Manual knock out:** covers concessions, players leaving, games called early. Same downed state, same buttons — one interaction pattern, not three.
- **Post-match editing:** reorder placements, fix commanders, delete match. ELO recomputes automatically because it's derived from history.

## v1 screens + stats
Leaderboard, per-player stats, per-commander stats (the "is Krenko actually good" view).

## Explicitly cut from v1
Accounts, cloud sync, metas-as-social-graph, news feed (cut permanently), full deck builder, push notifications, admin roles.

## v1.5 candidates
Commander damage tracking, poison counters, "repeat last pod" quick-start (cheap + high value — might sneak into v1).

## Open design items
1. Exact ELO curve parameters (placement→score mapping, K-factor).
2. Commander damage + poison: v1 or v1.5?
