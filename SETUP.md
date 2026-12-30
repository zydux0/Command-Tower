# SETUP — getting the spike running in Xcode

One-time, ~10 minutes:

1. **Install Xcode** from the Mac App Store if you haven't (big download — start it early).
2. **Open Xcode → Create New Project → iOS → App.**
   - Product Name: `CommandTower`
   - Team: your Apple ID (add it under Settings → Accounts if prompted)
   - Organization Identifier: anything unique, e.g. `com.zydux.commandtower`
   - Interface: **SwiftUI**, Language: **Swift**, Storage: None
   - Save it *somewhere temporary* — we only want what it generates, the repo has the real files.
3. In Finder, open the temporary project folder. You only need the files inside the `CommandTower/` subfolder it created *if* something doesn't work — but the simplest path:
   - In Xcode: **File → New → File → Swift File**, done — then delete all the stub `.swift` files Xcode made in the project navigator (right-click → Delete → "Move to Trash", including the auto-generated `CommandTowerApp.swift` and `ContentView.swift` if present).
   - **File → Add Files to "CommandTower"…** → select every `.swift` file from this repo's `CommandTower/` folder → make sure "Add to target: CommandTower" is checked → Add.
4. **Product → Run** (▶, or Cmd+R) — it opens the Simulator and boots the app.
   - To run on your real iPhone: plug it in, set it as the run destination, and let Xcode walk you through "Trust this device" (first time only, mildly annoying, we all survive it).
5. **Add the test suite:** File → New → Target → iOS → **Unit Testing Bundle**, name it `CommandTowerTests`. Xcode creates a stub test file — delete it, then File → Add Files → add `Tests/CommandTowerTests.swift` from the repo (target: CommandTowerTests). **Run tests with Cmd+U** — green diamonds mean the claim/tie/ELO logic matches SPEC.md.

## What you should see
- Home: **New Game** / **Leaderboard**
- New Game → type 4 names (commanders optional for now — Scryfall autocomplete is a later phase) → Start Game
- Tracker: ±1/±5 life buttons, KO for concessions. Life hits 0 → card goes DOWNED → **Revive** / **Claim Xth place**. Two players downed together → both say **Claim tie for Xth**. One tap claims the group.
- Last one standing → **Claim 1st & End** → end sweep shows the placements → **Save Match**
- Leaderboard: ELO per player, toggle for per-commander.

It is deliberately ugly. The whole point of this build is to feel the *flow* at a real table, not the pixels.

## Known spike limitations (by design, in BACKLOG)
- No Scryfall autocomplete yet (type commander names by hand)
- Persistence is a JSON file, not SQLite
- No match-detail editing screen yet (deleting matches not exposed in UI)
- Undo only covers the last few actions, imperfectly
