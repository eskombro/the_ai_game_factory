# Heliotrope

**Pitch:** Move the sun, not the plants. Every vine in the garden grows one step toward the sun at the same time, and you have to guide each one into its own flower bed.

## Original twist
This is a gardening puzzle where you never steer a plant directly. You pick which side of the garden the sun is on (up, down, left or right), and **every** unbloomed vine grows one cell toward it at once. Each vine leaves a permanent stem behind it, and that stem blocks every vine, including itself. So each move helps some vines and hurts others, and a single swipe can wall off a route for good.

## How to play / controls (touch-first, mouse works the same way)
- **Swipe** on the garden (up, down, left or right) to put the sun on that side.
- **Tap** anywhere on the garden instead. The sun goes to whichever side of the board's center you tapped (the dominant axis picks the side).
- **Replant** button (bottom-left): restart the current garden. It costs 1 seed (life).
- Start, Next level, Retry and Play again are plain buttons.
- Input uses unified pointer events (`pointerdown`/`pointerup`) on the canvas, so touch and mouse work the same way. There is no keyboard input. Nothing essential sits in the bottom-right corner.

## Core mechanics
- Grid garden (5x5 grows to 7x7) with rocks, 1 to 4 colored vines (square = seed, white dot = growing tip), and one same-colored flower bed (outlined square) per vine.
- Sun move: each unbloomed vine tip tries to step one cell in that direction. A tip stays put if the step would hit a wall, a rock or any vine stem. Destinations never conflict, so all vines are resolved at once regardless of order.
- When a tip enters its own flower bed, that vine **blooms** and stops growing. Its stem stays as an obstacle.
- A direction where nothing can grow does **not** spend a sun (the game shows a message instead).
- Levels are generated procedurally and are **always solvable**. The generator simulates a random sun sequence (no direction twice in a row, and every step must grow something), then plants each flower where its vine ended up. It rejects layouts where a vine grew fewer than 2 cells or where a flower is in a straight line with its seed. Par = the length of that sequence. Sun budget = par + 2.

## Difficulty ramp (`params(L)`)
- Grid size: `min(7, 5 + floor((L-1)/3))`
- Vines: `min(4, 1 + floor(L/2))`
- Rocks: `min(18% of cells, 6% of cells + floor(L/2))`
- Par sequence length: `min(12, 3 + L)` (the generator shortens it if it can't find a valid layout)

## Win / lose / scoring
- **Level clear:** all vines bloomed. You score `100 * level + 50 * suns left`, then go to the next level.
- **Wilt:** you run out of suns, every unbloomed vine is boxed in, or you press Replant. You lose 1 seed (you start with 3) and retry the same layout.
- **Game over:** 0 seeds left. The screen shows your final score and the level you reached. "Play again" restarts from level 1.

## Notes for visual polish
- DOM: `#hud` (spans `#hLevel`, `#hScore`, `#hLives`, `#hSuns`), `#msg` status line, `#board` canvas, `#controls` holding `#btnReplant` (left-aligned on purpose so the bottom-right stays free), `#startOverlay`, and `#endOverlay` (`#endTitle`, `#endText`, `#btnEnd`).
- The canvas has a `pad` margin around the grid. The sun indicator (a yellow circle `#ffd84a`) is drawn there on the side of the last move.
- Placeholder colors: page `#1d2a1d`, soil `#3d2f22` with grid lines `#55432f`, rocks `#888`, vine colors `#e8505b`, `#4aa3ff`, `#f5a623`, `#b46cff`, tip = white dot. A bloomed flower is 5 colored petal circles plus a yellow center.
- There is no animation yet. Growth is instant. Good candidates for polish: tweening tip growth, a sun-glow sweep, bloom bursts, and a little wilt animation.
- All drawing lives in `draw()`. `resize()` sizes the canvas from the viewport (up to 460px, DPR-aware).

## Visual Design
**Direction:** "botanical print at golden hour". A warm paper page, a rich soil bed, flower-pigment vines, heliotrope-purple ink for type and buttons, and a glowing marigold sun. It's flat and soft, with no textures or images. Everything is drawn on the canvas or in CSS.

**Palette**
- Paper page `#f3ecdc` (soft radial gradient `#fbf5e6` to `#e9dfc7`), panels `#fffaf0`
- Ink `#2f2838`, muted labels `#7a6f80`, heliotrope accent `#7e4fa8` (titles, status line, primary buttons, with a `#5a3480` press-shadow)
- Soil checker `#7a5a41` / `#6f5039` inside a `#5a3f2d` rounded frame. Pebble rocks `#c8bca8` with a highlight and drop shadow
- Vines (in `COLORS`): poppy `#e2574c`, cornflower `#4b9be0`, marigold `#f29a38`, heliotrope `#b27ae0`. Leaves `#86b36a`. Tips are cream `#fff8e8`
- Sun `#f5b82e` with a glow, plus a warm radial light wash `rgba(255,214,120,.28)` over the soil from the sun's side

**Type:** System UI sans for the HUD, buttons and body text (HUD labels are small caps-style uppercase with tabular numbers). A system old-style serif (Iowan Old Style / Palatino / Georgia) for titles and the italic status line. No web fonts.

**Motion / juice (presentation-only, `prefers-reduced-motion` respected)**
- Vine tips tween along their new segment (190ms ease-out). The sun slides between sides (260ms) and its rays turn slightly as it moves.
- A bloom pops in with an overshoot scale and twist after the growth tween, plus a 14-dot petal/pollen burst.
- A blocked direction gives the board a small horizontal shake (`bump()` is called right after the existing `draw()` in that branch. It's cosmetic only).
- Overlays fade and rise in. The end overlay waits 0.35s so the final growth and bloom are visible first. The start panel has a softly pulsing sun mark.
- A `requestAnimationFrame` loop runs only while something is animating. It's idle otherwise.
- Stems get a drop shadow and alternating leaves. Seeds are rounded squares. Flower beds are dashed rounded outlines.

**Layout:** HUD values sit in pill chips that stay on one line at 360px wide. Replant stays bottom-left as a quiet outline button, so the bottom-right corner is still free.

**Inspiration:** pressed-flower / botanical-plate color schemes and the soft flat look of cozy itch.io garden games. I searched once ([itch.io: BRAMBLES devlog](https://itch.io/devlog/1643728/brambles.amp), [games like Picking Flowers](https://itch.io/games-like/163928/picking-flowers)), but the results gave little concrete palette guidance, so the palette is original.

## Difficulty Tuning
Progression is per level (no real-time pressure), so the curve is tuned over levels; a level takes roughly 15-30s, so the ceiling (about level 9-12) arrives around 2-3 minutes.

| Knob | Old | New |
|---|---|---|
| Grid size | `5 + floor((L-1)/3)`, cap 7 (7x7 at L7) | `5 + floor((L-1)/4)`, cap 7 (6x6 at L5, 7x7 at L9) |
| Vines | `1 + floor(L/2)`, cap 4 (4 at L6) | `1 + floor(L/3)`, cap 4 (2 at L3, 3 at L6, 4 at L9) |
| Par sequence | `3 + L`, cap 12 (cap at L9) | `3 + floor((L+1)*0.75)`, cap 12 (cap at L12) |
| Spare suns | constant par+2 | `max(2, 5 - floor(L/3))`: par+5 at L1-2, +4 at L3-5, +3 at L6-8, +2 from L9 |
| Rocks, lives, scoring | unchanged | unchanged |

Reasoning: L1-2 are one vine, 5x5, short par, with 5 spare suns, so a new player can fumble and still clear. Each new difficulty axis (vines, grid, par length, tighter slack) now arrives at staggered levels instead of nearly all at once by L6-L9. Slack shrinks gradually to the old par+2 at L9, so late levels are no harder than before. Level generation (always solvable) is untouched. Note score bonus is 50 per spare sun, so early levels give slightly more bonus points.

## Edit Log

- 2026-12-28: QA fixes. Replant's "Nothing to replant yet" guard now uses `par + sunSlack(level)` (was stale `par + 2`); status line is set to "Bloomed!" on win and to the wilt reason on wilt so it matches the HUD/overlay; singular "1 sun left" handled in the status line and win text.

## Assets

Thumbnails in `thumbnails/`:

| File               | Dimensions   | Intended web use                                                                 |
|---------------------|--------------|-----------------------------------------------------------------------------------|
| `thumb-small.png`  | 320 × 180 px | Compact rows in a games list / index page, sidebar links                          |
| `thumb-medium.png` | 640 × 360 px | Grid/card layout tiles on a games gallery page (the default "cover image")        |
| `thumb-large.png`  | 1280 × 720 px| Hero banner on the game's own page; also works directly as an Open Graph / Twitter Card social-preview image |

These are original illustrations inspired by the game's concept and palette, not screenshots.

## Pipeline Token Usage

| Stage | Model | Tokens |
|---|---|---|
| game-creator | opus | 25,945 |
| game-polisher | opus | 55,540 |
| game-balancer | sonnet | 18,498 |
| game-qa | sonnet | 30,505 |
| game-editor | sonnet | 17,936 |
| game-qa (re-verify) | sonnet | 29,708 |
| game-thumbnailer | sonnet | 22,269 |
| game-describer | sonnet | 13,855 |
| **Total (subagent stages)** | | **214,256** |

*Producer's own orchestration tokens aren't included above — they aren't observable from within its own execution, only each subagent call's reported usage is.*
