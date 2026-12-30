# Spec — Commander Life Tracker (v1)

**One-liner:** a Commander (MTG) life tracker that doubles as an automatic match logger — the tracker does the stat-entry work *during* the game so there is zero post-game data entry.

## Decisions (locked)
- **Platform:** iOS-native, SwiftUI. Keep game logic (placements, ELO math) as pure Swift functions, no UI coupling, for cheap insurance if we ever port.
- **Format:** Commander only. 1v1 Commander is just a 2-player pod — one code path, pod size is a number.
- **Distribution:** Apple App Store. Pre-ship requirement: WotC Fan Content Policy (disclaimers, no WotC logos in icon, mind monetization clauses — read current policy text before shipping).
- **Device model:** shared device (one phone at the table). Everyone-else-installs is v2+ at earliest.
- **Players:** unregistered players are first-class. A player is a name (+ optional UUID); accounts attach later if ever.
- **Data:** local SQLite, JSON export/import for backup, Scryfall autocomplete cached. No accounts, no cloud, no network needed to play.
- **ELO:** derived, never stored as a running total — recomputes from match history so post-match edits Just Work. Placement-based multiplayer math: finish position → performance score, delta computed vs. average opponent ELO via classic expectation math (expected = 1/(1+10^((avgOppElo−myElo)/400))). Ties average the shared places. Pod-size K taper: 4-player pods move full weight; deltas scale down as pod size moves away from 4 (tunable factor). Three tunables total: placement→score curve, K-factor, pod-size factor. **Bracket (1–5, Dec 2026 Wizards names) is pure metadata — stored per deck per match, powers per-bracket stats views, never touches the math.** Seeding ELO by bracket was rejected: seeds pollute the rating with claimed power level instead of earned performance; convergence (good B2 ↑, bad cEDH ↓) is demonstrated by simulation (Hailey, 60-pod sim in notes/, logged `0f8f377`).
- **Bracket entry:** at pod setup, each player enters name, commander, deck bracket (1–5; defaults from that commander's last entry, overridable).
- **Ratings:** BOTH player ELO and deck ELO, both fully derived. Player rating primary on the leaderboard; deck view a toggle. **Deck ELO is keyed to the (player, commander) pair** — "*my* Krenko is 1300" — so one pilot's bad run never drags another pilot's same-commander rating; the pure-commander view is an aggregate stat (average across pilots), not a rating. Known blur, accepted for v1: a retuned/rebuilt deck under the same commander is one rating; renaming a player splits their history (players are name-keyed in v1).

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
1. ~~Bracket's role in ELO~~ — **closed**: pure metadata, no seeding (see ELO decision).
2. Exact values for the three ELO tunables (placement→score curve, K-factor, pod-size taper) — tune from dogfood data; Hailey's sim scripts in notes/ make changes reproducible. Starting values from Hailey's sims (v1 defaults, subject to dogfood tuning): K = 32; pod-size taper = 4p:1.0, 3p/5p:0.85, 2p/6p:0.7, 1p/7p+:0.55; new decks start at 1000 flat.
3. Commander damage + poison: v1 or v1.5?
