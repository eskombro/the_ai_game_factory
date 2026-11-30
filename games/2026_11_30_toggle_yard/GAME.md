# Toggle Yard

**Pitch:** Route colored trains through a branching rail yard where every junction flips itself each time a train rolls over it.

## Original twist
Train switching games usually leave junctions where you set them. In Toggle Yard every junction works like a flip-flop: when a train passes through, the junction flips to the other branch. So the state of the yard keeps changing as traffic flows. You can tap to override any junction, but trains score double ("hands-free") if none of the junctions they used were tapped after they appeared. Reading the flip-flops and letting them do the work pays off.

## How to play / controls
- **Tap a junction** (grey circle) to flip it. Touch and mouse both work through pointer events (`pointerdown` on the canvas).
- Start and Play Again are ordinary buttons that respond to tap or click.
- No keyboard input is used.

## Core mechanics
- The yard is a binary tree: 1 spawn point at the top, 7 junctions over 3 levels, and 8 colored stations along the bottom.
- Each junction points left or right. The active branch is drawn thick and bright, the inactive one thin and dim, and a small arrow on the junction marks the active branch.
- Trains are colored dots that spawn at the top. A preview dot labeled "next" sits left of the spawn point. Each train follows whichever branch is active when it reaches a junction, and that junction then flips (auto-toggle).
- All trains move at the same speed, so they never overtake each other.
- **Scoring:** right-color station = +1, or +2 "hands-free" if none of the junctions on that train's route were tapped after it spawned.
- **Difficulty:**
  - Speed is `H*(0.10 + 0.0025*delivered)` px/s, capped at 40 deliveries.
  - The spawn interval is `3.4 - 0.06*delivered` s, with a minimum of 1.4 s.
  - Station colors go from 4 (sibling pairs share a color, so the bottom junctions don't matter yet) to 6 at 10 deliveries and to 8 at 25 deliveries. Each step repaints the stations and shows a banner.
  - Colors are only ever added, so trains already in transit always have a valid destination.

## Win / lose
- Endless score-chase. A train in the wrong-color station costs 1 of 3 hearts, and at 0 hearts the game is over.
- The best score is saved in `localStorage` (key `toggleYardBest`, wrapped in try/catch).
- Play Again restarts the game fully.

## Notes for visual polish
- There is a single full-screen `<canvas id="game">`. Overlays are `#startScreen` and `#overScreen` (with `#finalScore`, `#bestScore`, `#startBtn`, `#restartBtn`), toggled with the `.hidden` class.
- Layout is computed in `resize()`:
  - HUD band: the top 70 px. Score is top-left, hearts top-right, the next-train preview is left of the spawn point.
  - Stations: 90 px above the bottom edge, so the bottom-right corner (rating widget) only overlaps empty space. Keep that margin.
- The repaint banner is drawn just below the stations.
- Placeholder colors:
  - Background `#222`.
  - Active track `#ddd`, inactive track `#555`.
  - Junction `#666`, flashing `#fff` for 0.3 s after an auto-flip.
  - The 8-color `PALETTE` array is used for trains and stations. Keep the colors easy to tell apart, and consider adding shapes or patterns per color for colorblind players.
- Junction hit radius is `HIT_R` (up to 44 px), larger than the drawn radius `SWITCH_R` (16 px). If junctions are drawn bigger, keep the hit radius at least as large.
- Floating score text is held in `floaters`. Possible juice: train trails, a flip animation on junctions, a station pulse when a train is delivered.

## Visual Design
**Direction:** a transit map in "night mode", in the style of Mini Metro. A deep ink background with a faint dot grid and soft vignette, cream rails, and flat bold color with simple geometry. Every train color also has its own glyph, so color is never the only cue.

**Palette**
- Background ink `#141a26`, card/node fill `#1c2434`, grid dots `#1f2838`.
- Active rail `#efe6d2` (cream, with a faint glow). Inactive rail `#3a4558`, drawn as a dotted thin line.
- Text `#efe6d2`, muted labels `#8b96a8`, accent/hearts/buttons `#e8603c`, error `#ff5a5a`.
- Train/station `PALETTE`, based on Okabe-Ito colorblind-safe hues. Only hex values changed; the order and count are the same:
  `#e8603c` vermillion/circle, `#56b4e9` sky/square, `#f0e442` yellow/triangle, `#2bb58a` green/diamond, `#b98ae6` lilac/star, `#f5a623` orange/cross, `#3d7fe0` blue/hexagon, `#f28cb8` pink/ring.

**Type:** system UI stack only (`system-ui, -apple-system, Segoe UI, Roboto, ...`), with no web fonts. Labels are small uppercase with letter-spacing ("SCORE", "NEXT", "END OF LINE"). Numbers are heavy weight (800).

**Elements**
- Stations are dark rounded tiles with a colored outline, a top stripe, and a centered glyph.
- Trains are colored discs with a dark glyph matching their station's glyph, plus a soft drop shadow and a short fading trail.
- Junctions are dark rings with a cream outline and a stem-plus-arrowhead pointer. The pointer sweeps smoothly when the junction flips.
- The spawn point is a pill-shaped depot. Hearts are drawn as vector hearts, and lost hearts dim to `#2c3648`.
- Overlays are a blurred scrim with a rounded card, an eyebrow label, four colored line swatches, and a pill button with a pressed state.

**Juice (cosmetic only)**
- Junction auto-flip: an expanding cream ring.
- Player tap: an orange ripple and a tiny click sound.
- Delivery: the station pulses and outlines in its own color. "+2 hands-free" shows in yellow, with a two-note chime.
- Wrong station: a red outline pulse, about 0.35 s of screen shake, and a low buzz.
- The repaint banner is a cream pill that fades in and out.
- WebAudio sounds are very quiet. The audio context is created on the Start/Play Again click.

**Layout:** unchanged. Nothing new was placed in the bottom-right corner, and the 90 px bottom margin under the stations is kept. `HIT_R`/`SWITCH_R` are unchanged.

**Inspiration**
- [Mini Metro (Wikipedia)](https://www.Wikipedia.org/wiki/Mini_Metro_(game)): bold colors and simple geometry in the style of a transit map.
- [Mechanics of Magic: Visual design of games, Mini Metro](https://mechanicsofmagic.com/2023/04/22/visual-design-of-games-mini-metro/): shapes as a symbol system shared by passengers and stations, a low-contrast background, and a colorblind mode.
- [Mini Metro on Steam](https://store.steampowered.com/app/287980/Mini_Metro/): night mode and colorblind mode.
- Okabe-Ito colorblind-safe palette, used as the base for the train and station hues.

## Difficulty Tuning
Difficulty is driven by `delivered` (correct deliveries), using smooth asymptotic curves instead of linear ramps with a hard cap.

**Formulas**
- Speed: `H * (0.085 + 0.125 * (1 - exp(-delivered/28)))` px/s.
- Spawn interval: `1.5 + 2.3 * exp(-delivered/22)` s.
- Station colors: 4 until 12 deliveries, 6 until 30, then 8.
- First train spawns 1.2 s after start.

**Old vs new**
| Constant | Old | New |
|---|---|---|
| Start speed | 0.100 H/s | 0.085 H/s |
| Speed at 40 deliveries | 0.200 H/s (hard cap) | about 0.180 H/s, then creeps to about 0.206 H/s at 100 |
| Start spawn interval | 3.4 s | 3.8 s |
| Spawn interval at 40 deliveries | 1.4 s (hit at 33) | about 1.9 s, approaching 1.5 s |
| 6 colors at | 10 | 12 |
| 8 colors at | 25 | 30 |
| First spawn | 1.0 s | 1.2 s |

**Rough timeline (about 2.4 s per delivery near the start, shrinking later)**
- 0-40 s (0-12 deliveries): 4 colors, slow trains, long gaps, and bottom junctions don't matter. Easy learning phase.
- About 40 s: 6 colors (the first real step up, signalled by a banner).
- About 85 s: 8 colors, speed about 0.16 H/s, interval about 2.3 s.
- 2 min and later: near the ceiling (about 0.18 H/s, 1.9 s interval), creeping up slowly. No mechanics changed.

**Reasoning:** The start is a little gentler, the ramp is continuous (no cap kink), and the color steps come slightly later so players have time to read the flip-flops first. The late ceiling is about as hard as before, with a slight long-run increase for skilled players.

## Assets
Thumbnails live in `thumbnails/`:

| File               | Dimensions   | Intended web use                                                                 |
|---------------------|--------------|-----------------------------------------------------------------------------------|
| `thumb-small.png`  | 320 × 180 px | Compact rows in a games list / index page, sidebar links                          |
| `thumb-medium.png` | 640 × 360 px | Grid/card layout tiles on a games gallery page (the default "cover image")        |
| `thumb-large.png`  | 1280 × 720 px| Hero banner on the game's own page; also works directly as an Open Graph / Twitter Card social-preview image |

These are original illustrations inspired by the game's concept and palette, not screenshots.

## Pipeline Token Usage

| Stage | Model | Tokens |
|---|---|---|
| game-creator | opus | 23889 |
| game-polisher | opus | 43563 |
| game-balancer | sonnet | 21973 |
| game-qa | sonnet | 39058 |
| game-thumbnailer | sonnet | 19998 |
| game-describer | sonnet | 13852 |
| **Total (subagent stages)** | | **162333** |

*Producer's own orchestration tokens aren't included above — they aren't observable from within its own execution, only each subagent call's reported usage is.*
