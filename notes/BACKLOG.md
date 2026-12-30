# Backlog — Commander Life Tracker

Every feature idea gets a line here while excited; nothing enters the build until it's survived contact with the core loop (a real game night). Gating question: "did someone actually ask for this at a table?"

## v1.5 candidates
- [ ] Data export/backup (JSON store lives on ONE shared phone — single point of failure for months of history; a manual export/share or auto-backup before cloud sync exists)
- [ ] Commander damage tracking
- [ ] Poison counters
- [ ] "Repeat last pod" quick-start (cheap + high value — may sneak into v1)
- [ ] Life-total history graph per match

## v2 / later
- [ ] **Deck win-rate / ELO stats views** (flagged 2026-12-30 from market-watch: the one feature players say they'd actually pay for — Playgroup's deck win-rate/Elo is its praised feature; our match-logger already captures the raw data, so this is presentation work, not new capture).
- [ ] **Gatherings + profiles (the user's full vision, 2026-12-30):** first launch → make account → "make a gathering" or "join a gathering" (code invite). Recorded players claimable: a usual joining later claims the player row their decks were recorded under, OR the gathering owner links profiles with admin control (ace prefers admin-link — no identity verification needed, owner knows who's who at the table). Painless *because* v1 model is already right: account = tag attached to an existing roster-backed player row, zero data migration. Cloud infra = explicitly out of v1; v1 entities are shaped so v2 is additive (player owns history, account attaches to player, gathering groups players).
- [ ] Cloud sync / metas as social graph
- [ ] Multi-device real-time tracker
- [ ] Match history graphs / trend charts
- [ ] Notifications

## Cut permanently
- News feed
- Full deck builder (Scryfall autocomplete for commander is all v1 needs)
