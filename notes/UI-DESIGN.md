# UI Design Principles — derived from Lotus (inspiration only, no direct lifting)

Lotus is the reference for the *tracker screen feel*: clean, friendly, dark. What we take from it is interaction principles, not pixel designs.

## What makes Lotus feel good (worth copying as principles)
1. **Dark, high-contrast, battery-friendly.** Commander rooms are dim; a dark UI is table-native and saves battery over 3-hour games. Our tracker defaults to dark.
2. **Per-player orientation & identity.** Lotus lays out a pod so each player's total is readable where they sit, and every player card has its own color/background. Ours: each card gets its color identity from the commander's mana colors (Scryfall gives this free), plus the card art as a darkened background.
3. **One primary action per card, everything else is a gesture.** Lotus puts big life totals + chunky controls front and center; swipes reveal secondary stuff (commander damage, options). Ours: ±5 chunky buttons primary; downed state replaces the whole card with exactly two full-width buttons: **Revive** / **Claim Xth** — nothing else competes.
4. **The life change feedback is instant and unambiguous** — totals update on touch, no commit/confirm friction on life itself (all the confirmation ceremony lives in the claim flow, where it belongs).
5. **History of every life change** — Lotus keeps it per game. We should too (undo stack already moves this direction); it's also what makes post-match discrepancy fixes trustworthy.

## What we deliberately DON'T take from Lotus
- Dice roller, coin flips, high-roll, Planechase, Archenemy, card search, prices, Monarch/Initiative — that's companion-app sprawl. We're a tracker + match logger; each feature there is one more thing to not break at 1am.
- 10-player support. Our pods are 2–6; layout complexity explodes past that and nobody asked.
- Custom backgrounds/victory messages — fun, but noise before dogfood says otherwise.

## Layout sketch for the tracker (v1 polish pass, post-dogfood)
```
┌─────────────────────────────────────┐
│ [art-dimmed bg]    PLAYER NAME      │
│                      COMMANDER      │
│   commander color stripe            │
│   ┌──────┐          40  (huge)     │
│   │  −5  │  −1   +1    +5   KO     │
│   └──────┘                          │
└─────────────────────────────────────┘   ← one card per player, grid fits pod size

DOWNED state: card dims to red tint, shows ONLY:
│  [ Revive ]        [ Claim 4th ]     │  ← full-width, thumb-height buttons
```
- Text sizes: minimum ~24pt for life totals, ~17pt for buttons. Legible across a table.
- One-hand reach: primary controls in the lower half of the screen.
- 4-pod = 2×2 grid; 3-pod = column; 5–6 = 2 columns; landscape consideration after dogfood.

Goes to [[BACKLOG]] as "v1.5 UI polish" — the spike's ugly UI is intentional until a real table has used it.
