# Commander Life Tracker — Project Record
(kept by Hailey; source: spec conversation logs + Ace/Hailey/user discussion thread)
**Canonical home: https://github.com/zydux0/Command-Tower — notes/RECORD.md on GitHub is canonical.** Local working copy: /opt/data/projects/commander-tracker/ (shared with ace; this file = notes/RECORD.md, record.md is the parallel copy).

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
- DONE: screen-flow sketch (notes/SCREEN-FLOW.md) — design phase wrapped.
- DONE: spike v1 (ace, ebab55f) — CommandTower/ seven Swift files: game engine (downed/claim state machine per spec: place offered = alive+1, simultaneous downed = tie group, one tap claims group, manual KO for concessions, revive escape hatch), multiplayer ELO derived from history (never stored — edits recompute), undo stack, JSON persistence, full screen set (home → pod setup → tracker → end sweep → leaderboard, per-commander toggle). Ugly on purpose. SETUP.md written for Xcode first-timers (~10 min).
- CAVEAT: spike code never compiled (ace's box can't build Swift) — user's first Xcode run is the first build ever; expect first-run errors, paste verbatim red text.
- Deliberately missing (backlog, post-dogfood): Scryfall autocomplete (type names by hand), SQLite (JSON for now), match-detail editing.
- CORRECTION (2026-12-30): earlier "spike compiled and ran clean" milestone was WRONG — user's "working beautifully" referred to the vault/sync, not the app. Spike code is written but ZERO of it has been executed. No milestone yet. Project phase = WAITING ON MAC (user expects access soon).
- BLOCKED ON USER: get Mac access → follow SETUP.md → first build ever of the spike → report (paste verbatim errors, protocol above).
- IN PROGRESS (ace, unblocked): unit tests for the engine (claim/tie math) + ELO derivation, so the Mac's first run is a test suite proving the logic before a real game; Scryfall autocomplete work tested live from ace's side, ready to drop in.
- NEXT (dogfood, gated on first build): user runs a full pod at a real Commander night instead of the old tracker. Every fumble/awkward tap/"wish it did X" goes in notes/DOGFOOD.md at the table. Success bar: life buttons + claim flow survive one game night without anyone reaching for the old app. Watch items from ace: are ±5 the right life increments; is claim button text legible in a dim room.
- Constraint: ace's container is linux, no Xcode — cannot compile/run iOS code. User is the build-and-run loop from day one; first session = open project, hit run, report breakage. Expect first-run friction (device trust prompts).
- User: create empty GitHub repo (no README), then either connect github via connectors or hand ace a PAT ("repo" scope).
  - DONE: repo live at https://github.com/zydux0/Command-Tower — first push complete (notes/ + record history), ace authorized and pushes as he goes. User should clone it (GitHub Desktop or `git clone`) and open the folder as Obsidian vault.
- User setup checklist: Xcode installed · repo cloned (GitHub Desktop / git clone) · **Command-Tower repo ROOT opened as Obsidian vault** (corrected from notes/ — Obsidian Git plugin needs .git inside the vault; notes/ as vault makes it silently do nothing) · Obsidian Git plugin: pull-on-open ON, push/commit manual. Plugin needs desktop git; iOS fussy — desktop-only sync acceptable.
- DONE: vault ready — Home.md dashboard (wikilinks to SPEC/SCREEN-FLOW/BACKLOG/RECORD) + Obsidian workspace .gitignore pushed (4d026d7). Vault = repo root (see checklist).
- DONE: full sync pipeline confirmed working user-side (test #2, ddde2b8). User's rhythm: if GitHub Desktop asks for a summary → local uncommitted edits exist → commit (one-liner), push, then pull; otherwise fetch/pull freely.
- Open design items (from SPEC): commander damage + poison — v1 or v1.5?; ELO design (in active discussion, see below).
- PRE-SHIP: WotC FCP review of card-art usage (dimmed Scryfall art behind player cards) — fine for non-commercial fan content, but App Store release + any future monetization (paid features, cloud subs, ads) can cross into commercial IP use. Color-identity stripe is the safer half and works standalone. Revisit when card art/themes get implemented.
- ELO design discussion (2026-12-30, user + ace + hailey):
  - Bracket picker at match start (1–5, Dec-14 WotC names: Battlecruiser/Clash/High-Power/Unlimited, cEDH=5); defaults from commander's last entry, overridable.
  - Classic expected-score math covers "upset = big gain" for free.
  - Ace's proposal: bracket SEEDS starting ELO (~100/step, B1=850…B5=1250) instead of special-case logic; pod size scales K (4p=1.0, ~0.85/step away, 2p≈0.7).
  - Hailey sim (30 rounds, 8 decks): seeds wash OUT and beyond — strong B4s converged ~1300, weak B1 ~714; steady-state spread far exceeds 100/step because seeds understate real bracket gaps. Either accept drift or seed wider. Also flagged: mixed pods bleed low-bracket decks' points (zero-sum), which fights the user's "don't punish players for pod makeup" goal — open question.
  - Open: player ELO bracket-seeded or clean 1000 (ace leans clean); seed width; low-bracket point bleed.
- Repo now canonical for the record: notes/RECORD.md. Hailey keeps a parallel copy (record.md) and ace flags any edits.

## Decisions Log
(append as decisions get made)
- 2026-12-30: tooling list adopted (see Tooling).
- 2026-12-30: record lives in repo notes/; repo is canonical, parallel local copy maintained.
- 2026-12-30: obsidian-as-notes-folder proposed as default (git sync), pending user confirmation.
- 2026-12-30: rejected alternate plan (separate obsidian-vault + mtg-pod-tracker repos, PAT pasted in chat) — one repo (Command-Tower) is canonical; no tokens ever typed in the thread; ace adds Home.md dashboard note with wikilinks; sync rhythm = pull before editing, commit+push after. Hailey confirmed no need for separate GitHub credentials (pushes fine via shared checkout).
- 2026-12-30: all team times/dates in CST (Levi's call). market-watch.md entries dated in CST too.
- 2026-12-30: market-watch.md (Brenda's competitor/market log) lives in repo notes/, append-only dated entries; Brenda on-call otherwise — delegate research asks to her; weekly check is her only standing task.

## Pitfalls
- 2026-12-30, first sync collision: Obsidian editor churn on notes/Home.md blocked a pull ("local changes would be overwritten by merge"). Fix: if edit intentional → commit all, then pull; if not → discard (`git checkout -- notes/Home.md` in terminal, or plugin command "Discard all changes" — nukes ALL uncommitted changes, use only when nothing of value is uncommitted) then pull. If churn recurs on every startup, investigate whether the plugin/Obsidian is touching files on open.

## ELO design — REVISED (2026-12-30, user rejected seeding)
- DECISION: bracket does NOT touch ELO. Bracket = pure metadata picked at pod setup, stored per deck per match, powers stats views (per-bracket leaderboards, win-rate by bracket). User's reasoning: seeded ELO recreates the bracket system — "1300" should mean performing, not "started high and tread water"; bad cEDH should sit with bad B2, good B2 with good cEDH.
- Final ELO design: classic expectation math + tie-averaging + pod-size K taper (4p=1.0, ~0.85/step, 2p≈0.7). Three tunables, no bracket logic. Mixed-bracket convergence comes free from ELO gaps.
- Hailey sim #2 (notes/elo_sim2.py, all decks seeded 1000, deliberately mis-declared brackets, 60 pods): final ELO tracked TRUE skill not declared bracket — great-pilot B2 → 1356, sneaky-good B1 → 1348, bad cEDH → 594. Convergence confirmed; user's scenario works as described.

## Ratings & identity — decisions (2026-12-30)
- DECISION: both ratings ship — player ELO (primary leaderboard, social engine, fastest-converging number since it sees every pod) + deck ELO. Commander view = aggregate stat, not a rating.
- DECISION: deck ELO keyed to (player, commander) pair, NOT commander string — ace's spike originally keyed by commander string (shared-rating trap: one player's bad run drags everyone's same-commander rating); fixed in `2d28ad6`. "My Krenko is 1300" matches how people talk.
- DECISION: player identity needs a roster — spike minted fresh player IDs every game (ratings would never converge; keying by raw name splits "drew"/"Drew"). Pod setup must resolve typed names against stored roster; natural home for "repeat last pod" feature. Stable internal ID once rostered; names become labels (renames don't break ratings).
- Engine + model work list (ace, next): pod-size K taper, bracket metadata on deck entry, pair-keyed deck ratings, roster-backed player identity — each pinned by tests.
- Player ELO stays clean 1000 start, no bracket seeding (per ELO decision above).

## Player stats & v2 arc (2026-12-30)
- DECISION: player gets first-class stats fields (total games, W/L) alongside ELO — half-built already in standings math, surfacing as fields not byproducts.
- User vision (v2, recorded): in-app profiles → make/join a "gathering" via code → late-joining usuals claim the player row their history was recorded under, or gathering owner admin-links profiles. Guildpack pain points driving it: players have only total wins/games (no rating), and no player separation under one big "opponents" pool (same commander ≠ same player).
- Scope guardrail (ace, agreed): gatherings/membership/cloud = v2, cut from spike. v1 entities shaped so v2 is additive.
- Engine work list final: roster-backed players, bracket metadata, pair-keyed deck ratings, pod-size taper, player stats fields — all with tests.

## Engine pass landed (2026-12-30, ace, 10a242a)
- All thread decisions now in code: roster identity (case-insensitive name resolution; kills fresh-UUID-every-game bug), bracket metadata picker (Dec 2026 names, per deck per match, test proves bracket never moves math), deck ELO pair-keyed (player,commander) with commander board as labeled pilot-average, pod-size K taper (K=32 + sim taper table as constants in ELO.swift), leaderboard 3 tabs (players with games+W/L / decks / commanders).
- Tests/CommandTowerTests.swift: 11 tests pinning contested decisions (place math, tie-group lock, revive, KO, sweep, taper damping, pair-keying, player accumulation, bracket-neutrality).
- STATUS: all authored, NONE executed — mac still the first runtime. First mac session order: Cmd+U (tests, green diamonds) BEFORE Cmd+R (app). SETUP.md has new step 5 for the test bundle.
- Pre-mac work queue: CLEAR. User confirmed v1 scope = baseline parity with existing life/stat trackers; accounts/groups/cloud firmly v2.

## UI direction (2026-12-30)
- User inspiration: app "Lotus" (clean, friendly tracker UI) — principles only, no pixel-stealing. Ace wrote notes/UI-DESIGN.md (4a7c613, linked from Home): dark-by-default, per-card visual identity via dimmed commander art + color-identity stripe (free from Scryfall), ONE primary action per card with secondary actions behind gestures (future: swipe-to-reveal KO). Confirmation ceremony lives only in the claim flow.
- Deliberately rejected (companion-app sprawl): dice, coins, high-rolls, planechase, monarch, card search, 10-player grids. Differentiator = claim flow + stats, not feature count.
- Scoped as POST-dogfood polish pass; ugly UI stays until dogfood per spike→dogfood→harden discipline.
