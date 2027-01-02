# Plan: a tray for 100 poker chips

Status (2027-01-02): **the fit test and the box gauge are printed, and both fit.** The tray stands in a tackle box, so it is
228 mm wide with an 11 mm bevel on two bottom edges (see "Build log"). Every gate is green. Orca: tray
**2 h 25 min, 87.3 g**; box gauge **16 min, 7.4 g**. Next: the user prints `tray.3mf`. Repo ground rules: `../.github/copilot_instructions.md`.

## Context

The user wants trays to hold poker chips. Their words (2026-12-14):

- "a tray holds 100 poker chips in total. A tray has 5 half-pipes, each holding 20 chips."
- "Chips in adjacent half-pipes must not touch each other."
- "In each half-pipe we need a center notch, so that the 20 chips inside are divided into two groups of
  10. This makes it easier to grab 10 chips at a time, instead of having to count."
- After the build (2026-12-14): "those notches to divide groups of 10 should not be that prominent. Just
  have them at the base of the half pipe. They can follow the countour of the halfpipe."
- Then: "We need to make that divider thinner, even if it means a finger wont fit. We must get the outer
  width to 75.85mm." (The user's "width" is the length along the channels, 93 mm at the time.) They chose
  option A (end walls 2.4, divider 2, the rest as slack) and confirmed the chips are 3.3 mm, measured with
  calipers.

**Decisions taken with the user on 2026-12-14. Do not reopen them:**

| Question | Answer |
|---|---|
| Chip size | **40 mm diameter, 3.3 mm thick**; the thickness measured with calipers by the user (2026-12-14) |
| Centre notch | **Finger gap**: a 15 mm long notch in the middle of each channel, so a fingertip fits between the two groups. Changed by the user after the build (2026-12-14): a **low notch at the base** whose top follows the channel's curve, not the tall flat-topped block. Then **2 mm long**, so the tray is 75.85 mm long; a finger no longer fits, which the user accepted |
| Tray length | **75.85 mm** outer, along the channels (the user, 2026-12-14): option A, end walls 2.4, divider 2, the rest as slack |
| Tackle box | The tray stands **across the box's depth**, front latch to rear hinge, **230 mm** inside (the user, 2027-01-02). The slope between the floor and the front and rear walls looks like 10 x 10 mm; the tray gets **11 x 11** and is **228** wide (the user, same day). The printed gauge fits, which confirms both. Only those two edges get a bevel: the same slope at the box's short walls is ignored, to keep the design simple. What is left of the box's length gets another use later |
| Filament | **PLA** (`SUNLU PLA+ 2.0 @Q2 0.4`, the repo default): the tray carries no real load |
| Scope | **One bare tray first.** Extras come after it is printed and tried |

## Design

**Coordinates:** origin at the tray's centre on the bed. X runs across the 5 channels, Y along them, Z up.
The tray prints as it is used: flat bottom on the bed, channels open upwards. Units are mm.

- **Channel (half-pipe):** a half-cylinder along Y, radius `R = chip_d/2 + chip_clear` = 20 + 0.75 =
  **20.75**. Its axis lies in the tray's top surface, so a chip's widest point is 0.75 mm below the surface
  and its upper half (19.25 mm) stands clear above it for the fingers.
- **Ridges:** `ridge_w` = **3.125** at the top surface between channels: what the box's depth leaves, (230 − 2 × 1 −
  2 × 4 − 5 × 41.5) / 4. Pitch = 2R + ridge_w = **44.625**, so chips in neighbouring channels are **4.625 mm
  apart** (assert ≥ 3).
- **Box fit:** `box_depth` = 230, `box_clear` = 1 at each end, `bevel` = 11 (45°) along the two bottom edges at the
  box's front and rear walls. 5.34 mm of plastic stays between a bevel and its channel (assert ≥ 2).
- **Group pocket:** `chips_per_group × chip_t + group_slack` = 10 × 3.3 + 1.525 = **34.525** long. The
  outer length `tray_l` = 75.85 is fixed, and `group_slack` is what it leaves: (75.85 − 2 × 2.4 − 2) / 2 −
  33 = **1.525** (assert ≥ 1), so the chips still come out easily.
- **Divider:** a low notch `gap_l` = 2 long at the base of each channel, in its middle. Its top is an
  arc that sags like the channel: `notch_h` = 5 above the channel bottom, meeting the channel wall
  `notch_ang` = 60° up each side (arc radius 32.7). A chip must lift 5 mm to cross it (assert
  `notch_h` ≥ 1.5). (Until the changes of 2026-12-14 this was a flat-topped block 15 long, standing
  14.75 above the channel bottom, as a finger gap.)
- **Walls:** `side_w` = 4 at the outer sides, `end_w` = 2.4 at the ends (assert ≥ 2), flush with the top surface.
  `floor_t` = 2.4 under the channel bottoms.
- **Edges:** a 1 mm 45° chamfer along the channel lips (`lip`), for the hand and for chips going in. Outer vertical corners rounded, `corner_r` = 2.4 (no more than the end walls).
- **Size:** W = 5 × 41.5 + 4 × 3.125 + 2 × 4 = **228**, L = 2 × 2.4 + 2 × 34.525 + 2 = **75.85**, H = 2.4 + 20.75 =
  **23.15**. Assert W, L ≤ 270 and H ≤ 256 (the Q2's limits).
- **Estimate (Orca, 2027-01-02; PLA, `0.20mm Standard @Qidi Q2`):** tray **2 h 25 min, 87.3 g**; box gauge
  **16 min, 7.4 g**. (Before the box fit: tray 2 h 28 min, 90.9 g; fit test 38 min, 22.0 g. 93 long with the block: 3 h 04 min, 113.6 g and 46 min, 27.4 g.)

**Why it prints without supports:** every face of the channels and the notches faces up. Only the
two bevels face down, at 45°. No wall has a free end: the ridges meet the
end walls, so the rule "Columns at free wall ends" asks for nothing.

**Parts** (`part = "tray"; // tray | fit | gauge | assembly | clash`):

- `tray`: the tray in print orientation (the default, and what `make` exports).
- `fit`: one channel of the tray, full length, `side_w` walls both sides (about 49.5 × 93 mm). It tests the
  channel radius, both group pockets with 20 real chips, and the finger gap. Same module, with 1 channel.
- `gauge`: a 4 mm slice of the tray at its dividers, lying flat, 228 × 23.15 mm. It tests the width and both
  bevels in the box.
- `assembly`: the tray with 100 phantom chips in colour, for looking at.
- `clash`: `intersection()` of the tray with the 100 phantom chips. It must be empty. The phantom chips sit
  on the channel axis (0.75 mm clear all round) and are spaced evenly in each pocket.

**File:** standalone, in the repo's structure (header, Customizer groups, derived values, modules, render
section), with the `/* [Quality] */` block (`$fa = 1; $fs = 0.4;`, no global `$fn`). `ORCA:` lines:

```
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
```

**Makefile** (`poker_chips/Makefile`), modelled on `medicine/Makefile`: `make` → `tray.3mf`, `make fit` →
`fit.3mf`, `make renders` → `renders/assembly.png`, `renders/tray.png`, `renders/fit.png`, `make clean`.
Every export always re-runs, uses `../make_separate_3mf.py` with `-D part=$*` and `--names "poker chip
tray"` / `"poker chip fit test"` (no `&`), and runs `../orca_check.py <3mf> --scad poker_chip_tray.scad`;
`CHECK=0` skips the check.

**Stated exclusions (not in this build):** stacking, a lid, finger scoops at the ends, several trays on
one plate, and lightening cavities under the ridges. Each waits until the user has tried the first tray.

## Execution graph

Single lane, in the main checkout `/data4/projects/3dprinting` on boo, on `develop`. No worktrees: the
steps are sequential because S2 reviews S1's output. Every step is one subagent, `model: "opus"`.

| Step | What | Depends on | Holds | Lane | Host | Effort |
|---|---|---|---|---|---|---|
| P | Write this plan to `poker_chips/PLAN.md`; commit it alone and push `develop` | — | — | main | boo | planning session |
| S1 | Write the model and the Makefile; pass every gate below; report time and grams | P | OrcaSlicer CLI (not exclusive) | main | boo | high |
| S2 | Check S1 independently against this plan and the repo rules; fix what is wrong; make the renders; write the status and the figures into `PLAN.md` | S1 | — | main | boo | high |
| D | Orchestrator: if S1 and S2 made two or more calls, one decision sheet from maivonew's `docs/templates/decision-page.html`; else list the call in the chat. Report the figures | S2 | — | main | boo | — |
| H | **The user:** print `fit.3mf`, put 20 of their chips in, try a 10-chip grab, and report | D | the printer | — | — | the user's hands |

**Gates for S1 (S2 re-runs them all from scratch):**

1. `openscad` renders `tray`, `fit`, `assembly` and `clash` with no `^ERROR` or `^WARNING` line, and every
   assert holds.
2. `clash` is empty: delete the old output first, then expect `Current top level object is empty`.
3. `make fit` and `make` pass `orca_check.py` with no Orca warning. Report the time and the grams of both.
4. Export `tray` and `fit` as binary STL (`--export-format=binstl`, `--render` before `-o`) to the
   session's scratch folder, then run `python3 ../tools/overhang_scan.py <stl>` (expect nothing below 45°)
   and `python3 ../tools/floating_scan.py <stl>` (expect nothing).
5. If Orca gives more than 150 g for the tray, build nothing more and report: lightening is the user's
   call.

**git:** each step commits only its own paths, by name (`git add poker_chips/poker_chip_tray.scad
poker_chips/Makefile poker_chips/PLAN.md`), on `develop`, in the repo's message style ("Poker chip tray:
..."), with the attribution line, and pushes `develop`. 3MFs and `renders/` are gitignored. Never touch the
other uncommitted files in the tree (`vacuum_crevice_nozzle.scad`, `lamp_shade/*`, `hole_plug.scad`, the
logo and egg-dispenser files and the rest): they are the user's.

**Calls while building:** make them, write each into `PLAN.md` under "Calls made", dated, with the reason
and how to undo it, and go on. Ask first only for what costs money or needs the user's hands.

## Verification

- The gates above pass, in S1 and again in S2.
- `renders/assembly.png` shows 5 channels of 2 × 10 chips with visible gaps between channels and a finger
  gap in each.
- Physical (step H): the 20 chips drop in and come out freely; chips in neighbouring channels don't touch;
  the divider keeps the groups apart and a group of 10 can be taken out. If not, change only `chip_clear`,
  `gap_l` or `notch_h` (the slack follows from `tray_l`), re-run `make fit`, and print again before `make`.

## Build log

S1 (2026-12-14): shipped `poker_chip_tray.scad` (parts `tray`, `fit`, `assembly`, `clash`) and the
`Makefile`, built exactly as "Design": tray 231.5 × 93 × 23.15 mm, fit test 49.5 × 93 × 23.15 mm. Gate 1:
all four parts render with no `^ERROR` or `^WARNING` line and every assert holds. Gate 2: `clash` prints
`Current top level object is empty`. Gate 3: `make fit` and `make` pass `orca_check.py` with no warnings;
tray 3 h 04 min, 113.6 g, fit test 46 min, 27.4 g (Q2 0.4, `0.20mm Standard @Qidi Q2`, `SUNLU PLA+ 2.0
@Q2 0.4`; the check set the aux fan to 20% for the tray and 40% for the fit test, which has short layers).
Gate 4: both overhang scans show no down-facing area at all (numpy error after a table of zeros, a pass),
and both floating scans find 0 places. Gate 5: 113.6 g is under 150 g. One call, C1 below. Nothing owed.
For S2: the `make renders` cameras are first guesses; adjust them freely.

S2 (2026-12-14): checked the model against every figure in "Design" (R 20.75, pitch 45.5, chips 5.5
apart, pocket 35, block 14.75 high with its top 5.25 mm below a resting chip's centre, 231.5 × 93 × 23.15
mm, fit test 49.5 × 93), the asserts, the four parts, the phantom chips, the repo rules and the Makefile.
I found nothing wrong in the model. No vertical wall edge ends free. The only change is in the Makefile:
the render cameras moved back and up, because the first guesses cut off the right end of the tray and of
the fit test. Gate 1: four renders, no `^ERROR` or `^WARNING`. Gate 2: `clash` prints `Current top level
object is empty`. Gate 3: both pass with no warnings; tray 3 h 04 min, 113.6 g, fit test 46 min, 27.4 g,
the same as S1. Gate 4: no down-facing area and 0 floating places in both parts. Gate 5: under 150 g. The
renders show the five channels of 2 × 10 chips, the gaps between channels and the finger gaps. C1 is
sound: the block's top edges are the gap pocket's only lips besides the channel lip. No new calls.

Notch change (2026-12-14, hands-on with the user, not a subagent step): the user found the finger-gap
block too prominent and asked for notches at the base of the half-pipe that follow its contour. The block
(`block_profile()`, `gap_drop`) is replaced by `notch_profile()`: a notch 15 long whose top is an arc
through 3 mm above the channel bottom, meeting the channel wall 45° up each side (`notch_h`, `notch_ang`).
C1's chamfer went with the block. Gates re-run: four parts render with no `^ERROR` or `^WARNING`; `clash`
is empty; both overhang scans show no down-facing area and both floating scans 0 places; `make` and `make
fit` pass Orca with no warnings, tray 2 h 53 min, 106.2 g, fit test 44 min, 25.9 g (aux fan 20% and 40%).
The renders show the low curved notch at the base of each channel, with the groups of 10 apart.

Notch raised (2026-12-14, hands-on): the user asked to raise the notches a bit. `notch_h` 3 → 5, and
`notch_ang` 45° → 60° so the top still sags like the channel (at 5 mm and 45° it would be nearly flat;
the arc now rises about as much as the notch is high, as before). Gates re-run, all green: four renders
clean, `clash` empty, no down-facing area, 0 floating places, Orca no warnings; tray 2 h 57 min, 107.6 g,
fit test 44 min, 26.2 g. Undo: set `notch_h` = 3 and `notch_ang` = 45.

Length fixed at 75.85 (2026-12-14, hands-on): the user needs the tray 75.85 long along the channels and
chose option A. New parameter `tray_l` = 75.85; `group_slack` is now derived from it (2 → 1.525 per
group), `end_w` 4 → 2.4, `gap_l` 15 → 2, `corner_r` 4 → 2.4. New asserts: slack ≥ 1, the length equals
`tray_l`, end walls ≥ 2 and divider ≥ 1.6. Gates re-run, all green: four renders clean, `clash` empty,
no down-facing area, 0 floating places, Orca no warnings; tray 2 h 28 min, 90.9 g, fit test 38 min,
22.0 g. Undo: make `group_slack` a parameter of 2 again and set `end_w` = 4, `gap_l` = 15, `corner_r` = 4
(the tray is then 93 long).

Tackle box fit (2027-01-02, hands-on): the user printed the fit test, and it works. The tray must stand across a
tackle box 230 deep, with sloped corners of about 10 × 10 between its floor and its front and rear walls. New
parameters `box_depth`, `box_clear` and `bevel`; `ridge_w` is now derived (4 → 3.375), so the tray is 229 wide
(231.5 before). New part `gauge` and `make gauge`. Gates re-run, all green: renders clean, `clash` empty, no
overhang below 45°, 0 floating places, Orca no warnings; tray 2 h 26 min, 88.0 g, gauge 16 min, 7.5 g. If the gauge
does not fit, change `box_depth` or `bevel` and print it again. For user hedley the two scans need numpy: `uv run
--no-project --with numpy python ../tools/overhang_scan.py <stl>`.

Gauge 1 mm shorter, bevel 11 (2027-01-02, hands-on, at the user's word): `box_clear` 0.5 → 1 and `bevel` 10 → 11.
The gauge is a slice of the tray, so the tray changes with it: 228 wide, `ridge_w` 3.125. Gates re-run, all green;
tray 2 h 25 min, 87.3 g, gauge 16 min, 7.4 g. Undo: set the two values back. The user
printed this gauge and it fits the box.

## Calls made

- **C1 (2026-12-14), obsolete since the notch change: the low notch has no chamfer.** "The gap pockets'
  lips" read as the finger-gap block's two top edges. Along the
  top surface the gap pocket's lip is the channel lip itself, which the channel chamfer already covers,
  so the only other lips of the gap pocket are the block's edges facing the chip pockets. They get the
  same 1 mm 45° chamfer (`lip`), which faces up and prints without support. Undo: in `block_profile()`
  replace the two chamfer points with the plain corners `[b, block_z]` and `[-b, block_z]`.

## Prompt for the build session

> Build the poker chip tray in `/data4/projects/3dprinting` on boo, branch `develop`. Read
> `.github/copilot_instructions.md` (the repo's rules), then `poker_chips/PLAN.md` in full. Work the
> maivonew way: the main session only orchestrates. Run each step of the plan's execution graph (S1, then
> S2) as one subagent with `model: "opus"` and `effort: "high"`, each with a self-contained brief that
> names its step, its section of the plan, the files it may change, its gates, the git rules from the
> plan, and asks for a short report (the commit sha, what shipped, each gate's result, Orca's time and
> grams, the calls it made, anything unfinished). Check each report cheaply (the commit is on origin and
> the plan's status line moved). A red gate goes back to a subagent. Do not block on me: make each call,
> write it into the plan with the reason and how to undo it, and go on. Ask first only for what costs
> money or needs my hands. At the end, if there are two or more calls, give me one decision sheet made
> from `/data4/projects/maivonew/docs/templates/decision-page.html` (fill only its JSON block; `docPath`
> `decisions/poker-chip-tray`); otherwise list them in the chat. Then tell me the tray's and the fit
> test's time and grams, and that `poker_chips/fit.3mf` is ready to print.
