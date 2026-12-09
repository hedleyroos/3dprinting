# Plan: a stand that lifts the Qidi Box off the Q2's sliding lid

Status: designed on 2026-11-29, **not built**. It waits for the measurements in step 1. The model will be
`qidi_box_stand.scad` in the repo root. Repo ground rules: `../.github/copilot_instructions.md`.

## Context

The Qidi Box sits on top of the Q2 for lack of space, with **all its feet on the glass lid**. The lid
slides backwards "like a sunroof", which the user does for PLA, and the Box stops it.

- Community designs and reviews say the same: the Box's weight on the glass also risks cracking it.
- Several designs warn that **PLA and PETG soften** in the heat between the printer and the Box. The Box
  dries filament at up to 65 °C, and the chamber reaches 65 °C. So the stand is ABS
  (`Creality ABS @Q2 0.4`), as the user prefers, with the user's aluminium square tube in reserve.

**Known from published sources:**

| What | Value | Source |
|---|---|---|
| Q2 outside | 402 W × 438 D × 494 H mm | QIDI tech specs |
| Box body | 357 × 300 × 234 mm; 4.35 kg empty, about 9.5 kg with four spools | QIDI Box page |
| Top | glass lid on QIDI's riser frame, which has closable vents and two lid-lock tabs; the lid slides back | Tom's Hardware review |
| Stock riser | about 33 mm tall; one remix raised it to about 50 mm because the tube to the extruder rubbed the glass | Printables search snippets (page blocked) |
| Box hub | screwed to the printer's rear; the four tubes and signal cables stay at the rear | Tom's Hardware review |

## Design (draft; the numbers come from the measurement check)

- **Bear on the fixed riser frame, never the glass.** Two **side rails**, one on the left strip and one
  on the right strip of the frame, outside the glass's sliding path.
  - Each rail is a deep rib running front to back.
  - Each carries an **inward ledge** at height H. The Box's feet sit in located pockets on the ledges,
    which reach in over the glass edge.
  - The Box (357 wide) is narrower than the frame (402), so its feet fall inside the strips. The ledges
    bridge that gap. The loads then sit close above the supports, so bending is small.
- **Tunnel for the lid.** H puts every part of the stand, and the Box's underside, above the glass top
  plus its handle knob plus about 5 mm, along the lid's whole travel. That is likely tens of millimetres,
  not hundreds.
- **Rigid frame.** Front and back **cross-ties** at height H join the rails so they can't splay or rack.
  The ties also clear the lid's path. The Q2 shakes its top at high acceleration, so the frame must not
  walk.
  - Locate the rails on the frame's edges with lips, rather than the lock-tab holes (the tabs stay usable).
  - Keep the vent slots open: span them, or set the feet between them.
- **Print orientation.** Print the rails upright, in the orientation they're used in. The ledge then
  carries its bending along the layers. A 45° gusset under the ledge makes it self-supporting, and the
  vertical load crosses the layers only in compression.
  - The rails (about 300–340 mm) are longer than the 270 mm bed. Either print them diagonally (about
    330 mm fits, if the rail is narrow) or split them with a bolted lap joint.
  - Make the cross-ties about 400 mm, split the same way, or use the aluminium tube with printed ABS end
    blocks if the splice would be weak.
- **One standalone `qidi_box_stand.scad`** following the house rules:
  - `part` = rail_left | rail_right | tie | assembly | exploded;
  - the quality block;
  - an ORCA line with the ABS preset.
  - Phantom Q2 top, glass lid (with its knob, swept through its travel) and Box, for clearance checks.

## Step 1: the user checks the critical numbers

1. The width of the left and right frame strips beside the glass, and where their vent slots and the lock
   tabs are.
2. The height of the glass top above those strips, and the knob's height and position.
3. How far the lid slides back, whether it overhangs the printer's back when open, and the gap to the
   wall.
4. The Box's foot positions and sizes (a photo of its underside next to a ruler is enough).
5. Where the Box should sit (its present spot or centred), and where its tubes leave it.

A top-down photo with the Box removed and one side photo with the lid slid back cover most of these.

## Verification

- In-file asserts:
  - the glass, its knob and its full sweep have an empty `intersection()` with the stand and the Box;
  - the rail feet land on the strips and not the glass;
  - every part fits 270 × 270 (diagonally where needed);
  - the ledge stress and sag under the full Box load are small.
- `make qidi_box_stand` passes `orca_check.py` with the ABS preset (chamber 60 °C), and the time and
  grams are reported.
- Physical: a dry fit with the Box empty, then loaded. The lid slides fully back and locks, and nothing
  walks during a fast print.
