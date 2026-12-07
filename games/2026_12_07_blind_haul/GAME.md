# Blind Haul

**One-line pitch:** Steer a hook through pitch-black water by dragging, tap to fire a sonar ping that shows a quick snapshot of what's nearby, then haul your catch up before a jelly cuts the line.

## The original twist

You can't see anything. The water is fully dark, and the only information you get comes from sonar pings fired from your own hook. Each ping shows **frozen echoes**: where things *were* when the ring passed them. They fade in about a second while the real creatures keep swimming. So you're always aiming at a guess, working out where a fish has moved since you saw it. Pings are limited (3 charges that recharge), and a ping can **spook** nearby fish into darting away, so pinging too close gives you information but costs you the catch.

## How to play / controls (touch-first, mouse equivalent)

- **Drag anywhere** (finger or mouse click-and-drag) to move the hook. It's relative, like a trackpad: the hook moves by how far your finger moves (x1.25), so you never have to cover the hook, and you can reach every part of the water without touching the bottom-right corner.
- **Tap** (finger or mouse click: under 350 ms and less than 8 px of movement) to fire a sonar ping centred on the hook.
- Start screen: **Start** button. Game-over screen: **Play Again** button.
- There are no keyboard controls. All input uses unified pointer events (`pointerdown/move/up/cancel`) on the canvas.

## Core mechanics

- **Fish** (7 on screen at all times) swim sideways in depth bands, bob a little, and sometimes turn around. They're invisible except as ping echoes, or faintly inside the hook's small lamp radius (34 px).
  - Shallow (green): 6 pts. Mid (yellow): 30 pts. Deep (purple): 70 pts. (Values as tuned by the balancer; see Difficulty Tuning.) Deeper fish are bigger, faster, pull harder, and make the hook slower to drag.
- **Hooking:** touch a fish with the hook and it's caught. It then drags the hook downward and wiggles it sideways. Drag it up to the surface line to bank the points. You can only carry one fish at a time.
- **Sonar ping:** a ring grows from the hook up to 170 px. Each fish or jelly it passes leaves an echo that lasts 1.3 s. Fish within 90 px have a 40% chance to be spooked: they turn away from the ping and swim faster (x1.8) for 0.8 s.
- **Ping charges:** 3 max, and 1 recharges every 2.2 s (shown as pips in the HUD).
- **Jellies (red):** drift slowly below the top 60 px of the water. If one touches the hook, the line snaps: you lose any fish you're carrying, the hook resets to the boat, you're stunned for 1.2 s, and you lose 5 seconds.

## Win / lose

- Score attack with a 90-second timer. The round ends when the timer reaches 0. Your best score is saved in `localStorage` (`blind_haul_best`).

## Difficulty escalation

- Fish speed scales from x1.0 to x1.6 over the round.
- The number of jellies goes from 1 up to 5 (+1 every 18 s).
- The chance of spawning deep fish rises over time (tier weights move from 3/2/1 toward 1.5/2/3).

## Tunable constants (top of script)

`ROUND_TIME, MAX_CHARGES, RECHARGE_TIME, PING_SPEED, PING_RADIUS, GHOST_LIFE, SPOOK_RADIUS, SPOOK_CHANCE, LAMP_RADIUS, HOOK_R, JELLY_R, DRAG_GAIN, FISH_COUNT, SNAP_PENALTY, STUN_TIME`, plus the `TIERS` table (radius, speed, points, pull, depth band, carry-speed factor, colour).

Balancer note: in a headless test, random drag sweeps with no pings landed 4 small fish in about 4 seconds. Blind sweeping near the surface may be too rewarding compared with pinging. Possible fixes: a smaller lamp/catch radius, fewer shallow fish, or more of the reward weighted toward deep fish.

## Notes for visual polish

- One full-screen `<canvas id="game">`, drawn with 2D context in CSS pixels (DPR-scaled). Regions: the HUD/sky band is `y < waterY` (100 px), the water runs `waterY` to `floorY` (`H - 24`), and the sea floor strip is below that.
- The HUD is drawn on the canvas: score at top-left, time at top-right (turns red under 10 s), and ping pips at top-left under the score. The bottom-right corner has no controls.
- Overlays are DOM elements: `#startScreen` (with `#startBtn`) and `#overScreen` (with `#finalScore`, `#bestScore`, `#catchCount`, `#againBtn`), styled with the shared `.overlay` class. Visibility is toggled with the `.hidden` class.
- Placeholder colours: sky `#18304a`, water `#04101c`, floor `#1a1a14`, surface/ping `#3fb0d0` and `#50dcff`, boat `#c8a070` (a plain rectangle), hook white (red while stunned), jellies `#ff5050`, and fish tier colours in `TIERS[].color`.
- Good polish targets: fading the echoes (currently a plain alpha fade), a sonar ring effect, a hook-lamp glow, feedback for a snap or a landed fish, and the boat sprite. Drawing functions to restyle: `drawFish`, `drawJelly`, `render`.

## Visual Design

**Direction: "instrument panel in the abyss."** The water is a near-black navy void. Almost all of the light on screen comes from the player's own tools: cyan phosphor sonar, the warm amber hook lamp, and the boat's cabin light. Echoes read like contacts on a sonar display. They flash bright, then decay into a soft glow (additive blending plus `shadowBlur`, with alpha fading on a squared curve) and draw a small contact tick ring when they first appear. The look is restrained and flat, with no images, so the darkness stays the main element.

**Palette**

| Role | Colour |
|---|---|
| Abyss / page background | `#02070e` |
| Water gradient | `#081a2c` → `#041120` → `#010509` |
| Night sky / HUD band | `#050b15` → `#0f2236` (faint twinkling stars) |
| Sonar / phosphor accent (surface, rings, ping pips, buttons) | `#5fe0f0` (dim `#2a7f91`) |
| Amber (hook lamp, score, boat light) | `#f2b35e` |
| Boat hull / cabin | `#d9a066` / `#2b1f17` |
| Jelly / danger / snap | `#ff5a6a` |
| Fish tiers (shallow / mid / deep) | `#8fe6a6` / `#f2cf6a` / `#b98cff` |
| Text ink / muted | `#d8eef4` / `#7fa3b3` |
| Sea floor | `#0a0d0f` |

**Typography:** a system monospace stack (`ui-monospace, SF Mono, Cascadia Mono, Menlo, Consolas, Roboto Mono`) for the title, HUD readouts, buttons, and popups, which gives a sonar-console feel. `system-ui` is used for the instruction body text. No web fonts are loaded.

**Motion / juice (cosmetic only, no effect on game state):**
- Start and game-over overlays: two concentric CSS sonar rings pulse out behind the title, with a fade-in. This is disabled under `prefers-reduced-motion`.
- Ping: a glowing wavefront, a fainter trailing ring, and a soft inner wash. A WebAudio sine "pong" plays with a quieter echo.
- Hooking a fish: an expanding white ring around the hook and a short tick sound.
- Landing a fish: splash droplets plus an elliptical surface ripple, and a two-note chime.
- Line snap: about 0.35 s of screen shake, a red edge vignette flash, the hook blinking red while stunned, and a low sawtooth drop sound.
- Ambient: a gently swelling surface line, wavy jelly tentacles, and the timer pulsing coral under 10 s.
- Faint dashed depth markers (-20m / -40m) sit at the tier band boundaries, labelled at the left edge.

**Implementation notes:** The tier colours in `TIERS[].color` were only re-tinted, with the same hue families. Cosmetic hooks `fxPing/fxHook/fxLand/fxSnap` are one-line calls inside `ping`, the hook collision, the landing branch, and `snapLine`. They only touch FX variables. `fxUpdate(dt)` runs each frame alongside `update`. No controls were added or moved, and nothing interactive sits in the bottom-right corner (the depth labels are on the left).

**Inspiration**
- [Abyss (wingcreator, itch.io)](https://wingcreator.itch.io/abyss): phosphor sweep-reveal, where contacts are nearly invisible between sweeps
- [Sub-Silence (itch.io)](https://pusheeneiro.itch.io/sub-sillence): minimalist sonar-in-the-dark presentation
- [Abyssal Run (itch.io)](https://bml.itch.io/abyssal-run): minimal, retro deep-sea tone

## Difficulty Tuning

**Goal:** make blind dragging near the surface a poor strategy so the sonar ping matters, while keeping the first ~20 s forgiving. Only constants and ramp math changed. Mechanics, controls and visuals are untouched.

**Changes (old -> new)**

| Knob | Old | New | Why |
|---|---|---|---|
| Shallow fish points | 10 | 6 | Blind surface sweeps were the best points per second. A 4-fish blind burst is now about 24 pts, not 40. |
| Shallow fish radius / speed | 9 / 55 | 8 / 62 | Slightly harder to bump into by accident. |
| Mid / deep fish points | 25 / 60 | 30 / 70 | The reward moves to the depths, which are hard to hit without echoes. |
| Tier weights (shallow, mid, deep) | 3-1.5p, 2, 1+2p | 1.6-0.8p, 2, 1.2+1.6p | Shallow share at t=0 drops from 50% to 33% and at t=90 from 23% to 14%. Deep share rises from 17% to 25% at the start and from 46% to 50% at the end. |
| Ping recharge | 2.2 s | 1.8 s | Pinging costs less, so it is the better option. |
| Spook chance / radius | 0.4 / 90 px | 0.25 / 70 px | Pinging loses fewer catches, so there is less reason to avoid it. |
| Jelly count | `1 + floor(t/18)` | `1 + floor(max(0, t-6)/18)` | The second jelly arrives at 24 s (was 18 s) and the fifth at 78 s (was 72 s). This keeps the opening gentle and offsets the stricter economy. |

Unchanged: fish speed multiplier `1 + 0.6 * progress` (linear over the 90 s round), `FISH_COUNT` 7, `MAX_CHARGES` 3, round length, snap penalty and stun time.

**Curve (jellies / fish speed / fish mix shallow-mid-deep)**

| t | Jellies | Speed | Mix |
|---|---|---|---|
| 0 s | 1 | x1.00 | 33 / 42 / 25 |
| 30 s | 2 | x1.20 | 29 / 40 / 31 |
| 60 s | 4 | x1.40 | 22 / 38 / 40 |
| 90 s | 5 (from 78 s) | x1.60 | 14 / 36 / 50 |

**Reasoning:** The early game stays easy because there is one jelly and the slowest fish, and a mid fish at 30 pts is a worthwhile goal. Fish speed and jelly count then ramp continuously, reaching the ceiling at the end of the 90 s round. Blind payoff is now about 6 pts per shallow fish, while a deliberate ping, then a hook on a mid or deep fish, pays 30-70. Pings are cheaper because charges recharge faster and spooking is rarer. Not re-tested in a browser. Worth a quick headless re-run of the random-drag test to confirm blind score per 10 s is well below pinged play.

## Edit Log

- 2026-12-07: Start-screen colour key legend updated from 10 / 25 / 60 to 6 / 30 / 70 to match the balanced TIERS payouts (legend literals only; no mechanics changed).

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
| game-creator | per agent frontmatter default | 32165 |
| game-polisher | per agent frontmatter default | 70990 |
| game-balancer | per agent frontmatter default | 22646 |
| game-qa | per agent frontmatter default | 42002 |
| game-editor | per agent frontmatter default | 18970 |
| game-qa (re-verify) | per agent frontmatter default | 14384 |
| game-thumbnailer | per agent frontmatter default | 19864 |
| game-describer | per agent frontmatter default | 15539 |
| **Total (subagent stages)** | | **236560** |

*Producer's own orchestration tokens aren't included above — they aren't observable from within its own execution, only each subagent call's reported usage is.*
