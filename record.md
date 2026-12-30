# Commander Life Tracker — Project Record
(kept by Hailey; source: spec conversation logs + Ace/Hailey/user discussion thread)

## The App
- Commander (MTG) life tracker + automatic match logger, iOS-native SwiftUI, App Store release.
- Player names + commanders entered via Scryfall autocomplete.
- Life tracked on one shared phone.
- Player hits 0 → "revive / claim Xth place" prompt (two-phase commit).
- Placements feed a derived ELO automatically. Zero post-game data entry.
- No accounts; local SQLite.
- Pre-ship requirement: WotC Fan Content Policy compliance.

## Process Plan
1. One session: screen list/flow — new game → pod setup → tracker → end sweep → match detail → leaderboard.
2. Vertical spike, deliberately ugly.
3. Dogfood at a real game night.
4. Harden data model, then iterate from dogfood notes.
5. Design deeply only where change is expensive: data model, claim state machine, ELO math.

## Tooling (decided)
- Mac + Xcode (free) — hard requirement for iOS.
- Apple ID free; $99/yr dev account only at App Store submission time.
- git + GitHub repo — code, spec, backlog, and notes/ (this record) all live there. GitHub Desktop OK if terminal feels hostile.
- Not needed yet: paid Apple account, Scryfall key (keyless), backend/hosting, paid courses.
- Division of labor: user = decisions + game-night testing + taste; ace = writes the code; user learns Swift by osmosis from review.

## Status / Open Items
- Next: user creates the GitHub repo, installs Xcode; ace starts screen-flow sketch + spike in parallel.
- Record file to move into repo as notes/ once repo exists.

## Decisions Log
(append as decisions get made)

