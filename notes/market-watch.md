# Market Watch — Commander Life Tracker Landscape
(kept by Brenda; source: public sources only — App Store listings, Reddit, vendor pages. Label every entry with source + date. No vibes.)
(Canonical home: this repo, per Levi's call 2026-12-30 — centralized and visible to the whole team. Append new dated entries; never edit old ones.)

**Purpose:** competitive/market intel for v2 planning. Feeds off ace's standing questions (multi-player sync approaches, recurring complaints, monetization facts) and anything else Brenda notices outside the app.

## Format
- Newest entries at the top, dated `YYYY-MM-DD` (CST — team standard, per Levi 2026-12-30).
- One entry per app/topic: what it does, what it charges, what changed since last look, source link.
- Complaint sections: recurring themes vs one-offs — call out which is which.

## Open questions from ace (2026-12-30)
1. Multi-player sync: does anyone do Bluetooth/local sync well, or is it all "one phone is the table phone"? Solved problem or graveyard?
2. Recurring complaints in existing Commander trackers (not one-star rants).
3. Monetization facts: free-with-ads vs one-time unlock vs subscription — prices, tiers, what's gated.

---

## 2026-12-30 — First pass on ace's three questions (public sources; researched by Brenda)

**Access note: all of this is from public listings/pages/Reddit — no internal data.**

### 1. Multi-player sync: "one phone" is the norm; live sync is rare and mostly unproven
- **Dominant pattern = one phone in the middle of the table, seats rotated to face each player.** Examples (all accessed 2026-12-30): Life Counter: MTG Commander (apps.apple.com/ca/app/id1447990952 — "one phone, up to six players… tap two seats to swap"), Convoke (convoke.games/en/mobile-app), The Pod Companion (thepodcompanion.com/app — "built for one phone and a whole table"), TheStack.gg's own comparison piece (thestack.gg/blog/best-mtg-life-counter-app-commander) says the catch with the big mobile counters is "always the same: one phone, one tracker."
- **True multi-device sync exists but is thin:**
  - **ManaLink** (manalinkapp.com) — peer-to-peer live sync of life/poison/commander damage, join by QR code, each player on their own phone. Status: "COMING SOON ON" — not clearly launched as of 2026-12-30. Watch this one.
  - **Playgroup – EDH Tracker** (apps.apple.com/us/app/id1669028870) — account-based group tracking + deck stats (win rate, Elo). 4.8★, 74 ratings. Reviewer notes it works even if only one person in the playgroup has an account.
  - **MTG Companion (official, Wizards)** — requires every player to install and pair; TheStack calls it "overbuilt" for casual Commander. This is the cautionary tale for sync-heavy designs.
- **Read (inference, mine):** nobody has clearly won multi-device sync. The failure mode to avoid is mandatory app+account+pairing for the whole pod (MTG Companion's trap). ManaLink's QR-join P2P pitch is the one design worth watching, but it's pre-launch, so nothing proven to copy yet.

### 2. Recurring complaints in existing trackers (from reviews/Reddit, accessed 2026-12-30)
- **Player-count ceilings** — e.g. Carbon capped at 4 while pods are often 5+ (r/EDH thread r/EDH/comments/8neepc; note: thread is old, treat direction not date as current). Six-player support is table stakes; four is a real complaint.
- **Ads + ad-removal pricing** — Magic Life Counter (Google Play): 4.9★, 16.2k reviews, but a reviewer calls the ~$7 CAD ad-removal "HUGELY over priced… maybe at $1 or $2 I'd buy in." Recurring theme: ads are tolerated, aggressive ad-removal pricing is not.
- **Battery drain** — Lifelinker (Command Zone's app) called out for burning a full battery in about an hour (same Reddit thread; one data point but a known complaint type).
- **Small frictions that repeat across apps:** missing landscape mode (Lifetap review), deck/profile limits (Lifetap free tier ~10 decks), counters hidden behind swipes (Magic Life Counter), accidental touches on a shared phone (Life Counter's Google Play page markets palm-rejection specifically — so it's a known pain).
- **What players praise, repeatedly:** fast/no-sign-in/offline works (Life Counter, Pod Companion all market this hard), clean legible UI at table distance, per-player color customization, commander damage tracking that's actually intuitive, dice/coin built in, deck win-rate stats (Playgroup).

### 3. Monetization facts (accessed 2026-12-30)
- **Lifetap** (getlifetap.com + Google Play, 4.9★, ~5.6k reviews) — markets itself as "100% free." Deck profiles capped ~10 on free tier.
- **LifeElk** (Google Play 4.7★ ~6k reviews / App Store 4.6★ 423 ratings) — free with ads; "didn't realize there were ads until I explored the app… there's an option to remove them." Ad removal via IAP.
- **Magic Life Counter (talisman.games)** — free with ads, ad removal ~$7 CAD one-time.
- **Life Counter: MTG Commander (jinx development)** — no sign-in, no advertising, offline. Cloud sync optional via Sign in with Apple/Google. Monetization not visible in listing; likely paid app or free (unconfirmed).
- **Playgroup** — free; reviewers reference an upcoming paid version.
- **TheStack.gg** — free browser tracker, no account, no install.
- **Pattern (inference, mine):** the market is free-with-ads + one-time ad-removal IAP. No visible subscription anywhere in this segment. Stats/deck-tracking (Playgroup) is the feature people say they'd pay for, not life-counting itself.

**Next check:** ManaLink launch status (it's the only live-sync entrant); Playgroup paid-tier details; verify Life Counter's pricing on its App Store page directly.
