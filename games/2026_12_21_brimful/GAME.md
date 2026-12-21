# Brimful

**One-line pitch:** A push-your-luck dice game where you drop each roll into one of three jars, trying to fill a jar to *exactly* its number for a big multiplied payout, without letting it overflow and crack.

## The original twist

Most dice push-your-luck games ask one question: "roll again or stop?" Brimful splits that risk across three jars at once. Every die *has* to go somewhere, so you're always placing one risk while managing two others. An exact fill pays **sum x number of dice in the jar**, so a jar filled slowly with lots of small dice is worth far more than a quick one. Cashing early is always safe but only pays the plain sum. The dice also get bigger as the bag empties (d6, then d8, then d10), which makes a nearly full jar riskier to leave open.

## How to play / controls (touch-first, mouse equivalent)

- **Drag the die** (bottom-left) onto a jar to drop it in. The target jar's outline highlights while you drag.
- **Or tap a jar** to drop the current die into it.
- **Tap "Cash N"** under a jar to bank its current sum and empty it.
- Start / Play again are big buttons on the overlays.
- All input is pointer events (`pointerdown`/`pointermove`/`pointerup`/`pointercancel` on the die, `click` on jars and buttons), so touch and mouse use the same code path. There is no keyboard input.
- Nothing essential sits in the bottom-right corner. The die tray is on the left, and the lower part of the screen is empty.

## Core mechanics

- **Bag:** 45 dice per game. Dice 1-15 are d6, 16-30 are d8, 31-45 are d10. The info text warns "Next: d8!" or "Next: d10!" one die before the size changes.
- **Jars:** 3 jars, each with a target number ("fill to N"). After a jar brims, cracks, or is cashed, it gets a new target rolled from the current stage's range: d6 stage 9-14, d8 stage 12-18, d10 stage 15-22. A single die can never fill a jar on its own.
- **Placing a die:** it is added to the jar's sum.
  - sum == target: **BRIMFUL**, scores `sum x diceCount`, jar empties.
  - sum > target: **CRACK**, contents lost, +1 crack, jar empties.
  - otherwise the die stays in the jar.
- **Cash:** scores the plain sum and empties the jar. You can cash at any time while a game is running.
- A jar's fill bar turns orange ("danger") when the remaining room is smaller than the current die's max face, meaning the next die could crack it.

## Win / lose and scoring

- **Lose:** 3 cracks ends the game ("Three Cracks!").
- **End of bag:** after the 45th die is placed, whatever is left in the jars is cashed automatically (the "final sweep") and the game ends ("Bag Empty!").
- Score = brims (sum x dice) + cashes (sum) + final sweep. It's a score attack, and the best score is saved in `localStorage` under `brimful_best`.
- Difficulty ramps through the bag: bigger dice make exact fills harder to set up and overflows more likely, and targets grow along with them.

## Notes for visual polish

- Layout is plain DOM, no canvas. `#app` is a column: `#hud` (score / cracks / bag counts: `#score`, `#cracks`, `#bag`), `#msg` (event text such as BRIMFUL!, CRACK!, Cashed), `#jars` (3 `.col` blocks built in JS, each with `.cap b` target, `.jar` > `.fill` + `.contents` of `.pip` dice chips, `.sum`, `.cash` button), then `#tray` (`#die`, `#dieinfo`).
- State classes: `.jar.hover` (drag target), `.fill.danger` (next roll could crack), `#die.dragging`, `#die.empty` (no die / not playing), `.cash:disabled`.
- Overlays: `#start` (title, instructions, `#startBtn`) and `#over` (`#overTitle`, `#overText`, `#overBest`, `#againBtn`). The game-over overlay appears 500ms after the final move.
- Placeholder colors: background #222, jars #333 with #aaa outline, fill #4a90d9 (danger #d98c4a), cash buttons #3c7a3c, accent/messages #ffd966.
- The die is dragged with a CSS `transform` on `#die` itself, so avoid transform-based animations on `#die` that would conflict. Wrap it or animate a child instead.
- Good candidates for juice: a brim burst or score pop, a crack shake on the jar, a die roll tumble when the next die appears, and a stage-change callout when the die size goes up.
- Tuning constants for the balancer are at the top of the script: `BAG_SIZE`, `MAX_CRACKS`, `NUM_JARS`, `STAGES` (die faces and target ranges per stage).

## Visual Design

**Direction: "pantry at night."** Glass jars on a dark walnut shelf, filled with honey. The look stays warm and restrained: one dark background, cream for dice and text, honey for reward, jam red for risk, sage for the safe cash action. No images, no web fonts, no libraries; everything is inline CSS plus a few lines of cosmetic JS.

**Palette**

| Role | Color |
|---|---|
| Background (radial, walnut) | `#2b2019` to `#1d1612` |
| Cream (dice, primary text) | `#f4ead8` |
| Ink (die numerals, button text) | `#2a1d16` |
| Muted labels | `#9a8775` |
| Glass rim / jar body | `rgba(244,234,216,0.42)` / `rgba(244,234,216,0.05)` |
| Honey (fill, score, accents, primary button) | `#e8a93a` / `#f6c766` |
| Jam (danger fill, crack) | `#c8473d` / `#e0695c` |
| Sage (cash) | `#7fa07a` (text `#cfe3c8`) |

**Type:** system serif (`Georgia`, `Iowan Old Style`, `Palatino`) for the title, jar targets, die face, and callouts. System rounded sans (`ui-rounded`, `system-ui`, `Segoe UI`, `Roboto`) for UI text, with small uppercase tracked labels and tabular numerals.

**Elements**
- Jars are open-topped glass with a dashed brim line at the top edge (the exact-fill line), a soft side sheen, and a honey gradient fill with a light surface line. The fill height eases with a small overshoot. A danger fill turns jam red and its surface line flickers.
- Dice chips inside jars are cream tiles, slightly rotated for a hand-stacked feel, and drop in with a short plop.
- The die is a chunky cream tile with a 3D bottom edge. It tilts and lifts while dragged and tumbles in when a new die is drawn.
- Cash buttons are sage outlines and fade to faint outlines when disabled. The primary overlay buttons are honey with a press-down edge.
- On the start screen, a small jar fills to the brim behind the italic serif title.

**Juice (cosmetic only, reads state and never writes it)**
- BRIMFUL: the jar flashes a honey ring, a spark burst and a floating `+pts` appear, and a rising three-note chime plays.
- CRACK: the column shakes, a floating red "crack!" appears, a falling buzz plays, and the device vibrates briefly where supported.
- Cash: a floating `+sum` and a two-note blip. Plain drops get a soft tick.
- The score bumps whenever it changes. When the die size goes up, a "now d8" / "now d10" callout appears, and the "Next: dN!" hint pulses.
- WebAudio tones are tiny oscillator beeps, created lazily on the first user gesture. `prefers-reduced-motion` turns animations off.

**Implementation notes:** The die is dragged with `transform`, so its tumble/lift use the separate `rotate`/`scale` CSS properties, and shakes/floats use `translate`. These don't conflict. In the script, the only additions are an `fx(kind, idx, label)` call after each outcome in `placeDie`/`cashJar`, a `renderFx()` call at the end of `render()`, and `say()` now resetting `#msg`'s class. Rules, scoring, input, and layout positions are unchanged. The tray stays bottom-left, and nothing sits in the bottom-right corner.

**Inspiration**
- itch.io player feedback on warm, limited-palette minimalist dice games: warm palettes suit traditional mechanics, easy-on-the-eyes dark backgrounds, and a clear bottom-left "next die" area. Search results included [itch.io post 6237683](https://itch.io/post/6237683), [itch.io post 11214820](https://itch.io/post/11214820), and [Dice Temple UI update devlog](https://itch.io/devlog/695904/dice-temple-ui-update.amp).
- [Pixel Dice by Snoblin](https://snoblin.itch.io/pixel-art-dice): a minimalist dice UI kit with a dark mode, used as a reference for cream-on-dark dice tiles.

## Difficulty Tuning

**Structure:** a session is a fixed 45-die bag (roughly 1.5-3 minutes), so difficulty is indexed by dice drawn, not wall-clock time. Die size stages (d6 / d8 / d10 at dice 1-15 / 16-30 / 31-45) and all rules, cracks (3), and scoring are unchanged.

**Change:** jar targets used to jump in steps per stage (9-14, then 12-18, then 15-22), which made the d6-to-d8 and d8-to-d10 transitions spikes that also hit jars already open. Targets now ramp linearly with dice drawn: `t = (drawn-1)/44`, `min = round(8 + 8t)`, `max = round(12 + 10t)`. Constants: `CAP_START {8,12}`, `CAP_END {16,22}`; `STAGES` now holds only `until` and `faces`. `newCap()` is the only logic changed.

| Constant | Old | New |
|---|---|---|
| Target at die 1 | 9-14 | 8-12 |
| Target at die 15 (d6 ends) | 9-14 | 10-15 |
| Target at die 16-30 | 12-18 flat | 11-16 to 13-19 |
| Target at die 31 (d10 starts) | 15-22 | 13-19 |
| Target at die 45 | 15-22 | 16-22 |

**Curve:** start (d6, targets 8-12) needs 2-4 dice, so brims are common and a crack is unlikely while learning. Around die 15 (about 30-45 s) targets are 10-15 with d8 arriving, a mild step instead of a jump. By die 30 targets are 13-19 with d10, and the last dice face 16-22 targets, equal to the old end state. Overall it is easier in the first third, equal at the end. Larger late targets also mean more dice per brim and higher multipliers, so skilled players are rewarded.

## Assets

Thumbnails live in `thumbnails/`:

| File               | Dimensions   | Intended web use                                                                 |
|---------------------|--------------|-----------------------------------------------------------------------------------|
| `thumb-small.png`  | 320 × 180 px | Compact rows in a games list / index page, sidebar links                          |
| `thumb-medium.png` | 640 × 360 px | Grid/card layout tiles on a games gallery page (the default "cover image")        |
| `thumb-large.png`  | 1280 × 720 px| Hero banner on the game's own page; also works directly as an Open Graph / Twitter Card social-preview image |

These are original illustrations inspired by the game's concept and palette, not screenshots of gameplay.

## Pipeline Token Usage

| Stage | Model | Tokens |
|---|---|---|
| game-creator | opus | 27881 |
| game-polisher | opus | 50783 |
| game-balancer | sonnet | 18279 |
| game-qa | sonnet | 29813 |
| game-thumbnailer | sonnet | 18548 |
| game-describer | sonnet | 14342 |
| **Total (subagent stages)** | | **159646** |

*Producer's own orchestration tokens aren't included above — they aren't observable from within its own execution, only each subagent call's reported usage is.*
