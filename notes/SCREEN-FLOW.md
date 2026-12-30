# Screen Flow — v1

new game → pod setup → tracker → end sweep → match detail → leaderboard

## 1. Home
- "New game" (big, primary)
- "Repeat last pod" (v1.5 candidate; if easy, v1)
- Links: leaderboard, match history
- Anything else: hidden. This screen is a hallway, not a lobby.

## 2. Pod setup
- Add player rows: name field + commander field (Scryfall autocomplete w/ card art thumbnail)
- Default: 4 rows. Add/remove up to 6.
- Start life: 40, sticky per device. No format picker — Commander only.
- "Start game" button (disabled until ≥2 named players)
- Friction check: the whole pod should be enterable in <30 seconds by round 3 of the night. Autocomplete quality is the whole game here.

## 3. Tracker (the load-bearing screen)
- One card per player: name, commander art, life total, +/− (big, chunky, one-thumb reachable; dim-room legible)
- Player card states:
  - **ALIVE** — life total, +/- controls
  - **DOWNED** (life ≤ 0 or knock-out) — card changes look; shows **Revive** and **Claim Xth place** (place = alive count + 1, recomputed live); simultaneous downed = "Claim tie for Xth" on each
  - **OUT** — greyed, placement stamped on the card
- Manual "knock out" button on every alive player card (concessions, early-called games)
- Undo affordance always visible (last life change)
- 1am test: everything here must be one-tap reachable. If a correction needs three taps, the stats will be wrong.

## 4. End sweep
- Triggered when 1st is claimed (or game called early)
- Any DOWNED-unclaimed or still-alive players get a confirm prompt, one per player, in order
- "Save match" → toast to match detail

## 5. Match detail
- Pod roster, commanders, placements in order, life-history if we kept it, timestamps
- **Edit**: reorder placements (swap tool), fix a commander, delete match entirely
- ELO deltas shown per player (derived, recomputed on any edit)

## 6. Leaderboard
- Ranked table: player, games, wins, ELO (starts 1000)
- Toggle: per-commander view
- Drill into a player → their match history
- Graphs = v2. Table first.
