# Shearfield

**One-line pitch:** A minesweeper-style deduction game where, every few digs, a telegraphed row of the minefield shears one step sideways, dragging its mines, flags and dug tiles with it, and every number updates.

## The original twist

Classic mine-deduction freezes the board once you've read it. In Shearfield the ground moves: a highlighted row, with an arrow showing direction and a countdown of digs, slides one tile left or right (wrapping around) after the countdown hits zero. The mines in that row move with it, so the numbers in the rows above and below are recomputed instantly. A shear can break a deduction you were relying on, but it also gives you fresh information: the same mines are now counted by different numbers. Because you always know which row moves and which way, you can plan around it, for example by digging the cells you're sure of before the shear, or waiting for it to line a mine up next to a number you already have.

## How to play / controls (touch-first, mouse equivalent)

- **Tap a tile** to dig it. Your first dig is always safe, and so are its 8 neighbors.
- **Hold a tile for about 0.4s** to place or remove a flag. With a mouse, hold the left button the same way; right-click also flags as a desktop extra.
- **Mode button** (bottom-left) switches between DIG and FLAG, so in FLAG mode a plain tap places a flag.
- Moving your finger more than about 12px during a press cancels it, so a slip doesn't dig.
- All input goes through pointer events (`pointerdown`/`pointermove`/`pointerup`/`pointercancel`) on the canvas, so touch and mouse share one code path. There is no keyboard input at all.

## Core mechanics

- 8 x 10 grid. Numbers count mines in the 8 surrounding tiles (no wrap at the edges). They are worked out live from mine positions, so they're always correct after a shear.
- Digging a 0 flood-fills outward like classic minesweeper.
- **Shear:** each dig (safe or mine) lowers the countdown by 1. At 0, the telegraphed row rotates one step in the shown direction, then a new row and direction are picked. The new row prefers rows that still have hidden tiles and is never the same row twice in a row. Placing flags does not count as a dig.
- A shear does not auto-reveal anything, even if a revealed tile becomes a 0.

## Win / lose and scoring

- **Clear a field** by digging every safe tile. You don't need flags. Clearing gives +50 x field number, +20 x lives left, and 1 life back (max 3).
- **Hitting a mine** costs 1 of 3 lives. The mine stays shown in red (and still moves if its row shears). At 0 lives the game is over: all mines are revealed and wrong flags get a yellow slash.
- +5 points per safe tile revealed (flood fills count every tile).
- Best score is saved in `localStorage` (`shearfield_best`).
- The run is endless. Field N has `min(9 + 2(N-1), 22)` mines, and a shear comes every `max(3, 7 - N)` digs.

## Flow

Start screen (instructions + Start) -> play -> "Field cleared" overlay (Next field) or "Game over" overlay (Play again, back to field 1 with 3 lives).

## Notes for visual polish

- DOM layout: `#hud` (top: `#lvl`, `#lives`, `#mines`, `#score`, plus `#shiftInfo` text line), `#board` holding the `#cv` canvas, `#bar` at the bottom with `#modeBtn` (gets class `.flag` in flag mode) and `#hint`. Overlays: `#startScreen`, `#clearScreen` (`#clearText`, `#nextBtn`), `#overScreen` (`#overText`, `#againBtn`), all `.overlay` toggled with `.hidden`.
- The bottom-right corner is deliberately empty (the mode button sits bottom-left) because of the rating widget. Keep it that way.
- Canvas drawing is all in `draw()`. Placeholder colors: hidden tile `#667`, revealed `#ccc`, hit mine `#a22`, revealed un-hit mine `#633`, flag `#f44`, number colors in `NUM_COL`. Telegraph: row tint `rgba(255,200,80,0.18)` across the grid plus side margins, an arrow on the side it moves toward, and the countdown number on the opposite margin (`#fc6`).
- Shear feedback right now is just a 450ms white fade over the moved row (`flashRow`/`flashUntil`, which drives its own rAF loop only while active). A sliding animation of the row would add a lot. The logic rotates instantly, so any animation should be visual only.
- Rendering is event-driven (redraws on input/resize), not a constant loop. Anything that animates continuously will need its own rAF loop.
- Layout: `resize()` fits cells to `#board` with side margins (`margin`) reserved for the telegraph arrow and countdown.

## Visual Design

**Direction: "field survey at dusk."** A dark moss-green ground with raised, slightly bevelled turf tiles that dig open to pale parchment. A single warm amber accent is reserved for the shear (telegraph band, arrow, countdown, HUD line, primary buttons), so the twist is always the brightest thing on screen. Coral is used only for danger (lives, hit mines, flags).

**Palette**
| Role | Hex |
|---|---|
| Background (radial from `#22302a`) | `#161c1a` |
| Hidden tile / bevel shadow / highlight | `#3e4c43` / `#2c3630` / `#4b5b50` |
| Revealed tile (parchment) | `#e9e2cf` |
| Ink / muted text | `#e9e2cf` / `#8d978f` |
| Shear accent (amber) | `#f2b33d` |
| Danger (hit mine, flag, lives, game-over title) | `#e5583f` |
| Success (field cleared title) | `#7fb59a` |
| Revealed un-hit mine tile | `#9a8f78` |
| Numbers 1-8 (muted inks on parchment) | `#2f6fb0 #3d8a5a #c4432c #7a4fb0 #b0601c #1f8a8a #1d2320 #6d6a60` |

**Type:** system fonts only. `system-ui` stack for body text and titles. A `ui-monospace` stack (SF Mono / Menlo / Consolas) in bold for tile numbers, HUD values, the shear line and buttons, uppercase with wide letter-spacing.

**Motion and juice (all cosmetic, logic untouched)**
- **Shear slide:** the moved row glides one tile in its direction over 240ms (ease-out cubic), with the wrapped tile sliding in from the opposite edge, then an amber flash fades out over 450ms. Only cosmetic variable added: `flashDir`, set in `doShift()` next to the existing `flashRow`/`flashUntil`.
- The telegraph band gets brighter when the shear is 1 dig away.
- A short board shake (CSS keyframes on `#board`) when you hit a mine.
- Tiny WebAudio blips via `sfx()`: dig tick, flag click, shear swoop, mine thud, clear arpeggio. They're created on the first user gesture and wrapped in try/catch.
- Overlays fade in with staggered rise-in children. The start title has a sliding dashed "shear line" underline. Buttons are tactile, with a drop shadow that presses down on `:active`.
- Rounded tiles use `ctx.roundRect`, with a `rect` fallback. Mines are drawn as spiked discs with a highlight. Flags are a pole and base with a coral pennant. Wrong flags on game over get an amber slash.

**Layout:** `#app` is capped at 560px wide and centered for desktop. HUD stats are four equal chips (small uppercase label over a large mono value). The mode button stays bottom-left. The bottom-right corner is still empty for the rating widget.

**Inspiration:** the itch.io "minimalist" and "minesweeper" tags (flat tiles, basic colors) and "modern-look" minesweeper remakes. Sources:
- https://itch.io/games/oldest/tag-minesweeper/tag-minimalist
- https://tutiute.itch.io/clean-minesweeper
- https://upperbit.itch.io/minesweeper

## Difficulty Tuning

Only `startLevel()` changed (the two per-field formulas). Both now ease smoothly toward a ceiling instead of a linear ramp that hit the shear floor at field 4.

| Constant | Old | New |
|---|---|---|
| Mines in field N | `min(9 + 2(N-1), 22)` | `round(8 + 10(1 - e^-((N-1)/3)))` (asymptote 18) |
| Digs between shears | `max(3, 7 - N)` | `max(3, round(3 + 5e^-((N-1)/2.5)))` |

Per field (mines / digs per shear): old 1: 9/6, 2: 11/5, 3: 13/4, 4: 15/3, 5: 17/3, 7: 21/3. New 1: 8/8, 2: 11/6, 3: 13/5, 4: 14/5, 5: 15/4, 6: 16/4, 7: 17/3, 10: 18/3.

Reasoning: field 1 (about 10% mine density, a shear only every 8 digs) lets a new player learn digging, flagging and the telegraph. Fields fall around 40-60s each, so the hard-but-fair level (about 15 mines, shear every 4) arrives around field 4-5 (2-4 minutes in), then creeps to 18 mines and a shear every 3 digs. Lives, scoring, and mechanics are unchanged.

## Assets

Thumbnails in `thumbnails/` (original illustrations inspired by the game's concept and palette, not screenshots):

| File               | Dimensions   | Intended web use                                                                 |
|---------------------|--------------|-----------------------------------------------------------------------------------|
| `thumb-small.png`  | 320 × 180 px | Compact rows in a games list / index page, sidebar links                          |
| `thumb-medium.png` | 640 × 360 px | Grid/card layout tiles on a games gallery page (the default "cover image")        |
| `thumb-large.png`  | 1280 × 720 px| Hero banner on the game's own page; also works directly as an Open Graph / Twitter Card social-preview image |

## Pipeline Token Usage

| Stage | Model | Tokens |
|---|---|---|
| game-creator | opus | 26910 |
| game-polisher | opus | 45007 |
| game-balancer | sonnet | 15716 |
| game-qa | sonnet | 33827 |
| game-thumbnailer | sonnet | 19868 |
| game-describer | sonnet | 13768 |
| **Total (subagent stages)** | | **154896** |

*Producer's own orchestration tokens aren't included above — they aren't observable from within its own execution, only each subagent call's reported usage is.*
