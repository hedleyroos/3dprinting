# OrcaSlicer presets: Qidi Q2, 0.4 nozzle

Cleaned up 2026-11-17 from the `.orca_printer` exports. These presets **only rename and merge** the old
ones. Every setting is unchanged, and re-slicing a test part gives the same grams and time.

## How the presets are organised

Pick each dropdown for its own reason:

| Dropdown | Choose by | Options |
|---|---|---|
| **Printer** | Never changes | `Qidi Q2 0.4 nozzle @Q2 0.4`: the stock `Qidi Q2 0.4 nozzle` plus the printer's network address, and nothing else. Orca keeps the address in the printer preset, and a stock preset can't hold it. Not in this folder, because of that address. |
| **Filament** | The spool that's loaded | `SUNLU PLA+ 2.0 @Q2 0.4`, `Creality ABS @Q2 0.4`, `Generic PLA @Q2 0.4` |
| **Process** | How good it must look | Stock `0.20mm Standard @Qidi Q2` for everyday prints, then `0.20mm Strong @Q2 0.4`, `0.12mm Detail @Q2 0.4` and `0.24mm Vase @Q2 0.4` |

**Naming rule:** every preset of yours ends in `@Q2 0.4`. Anything ending in `@Qidi Q2…` or `@System` is
Orca's stock preset. Process names start with the real layer height.

| Process | What it is | One medicine-tray bin* |
|---|---|---|
| `0.20mm Standard @Qidi Q2` (stock) | Everyday: 2 walls, 15 % grid infill, 200/300 mm/s walls | 3 h 15 min |
| `0.20mm Strong @Q2 0.4` | 5 walls, 30 % gyroid, ironed tops, 120/200 mm/s walls | 4 h 50 min |
| `0.12mm Detail @Q2 0.4` | 0.12 mm layers, 50 mm/s outer wall at 500 mm/s², ironed tops | 11 h 30 min |
| `0.24mm Vase @Q2 0.4` | Spiral vase mode, single wall | n/a |

\* The first, 60 mm-high bin, sliced with `SUNLU PLA+ 2.0 @Q2 0.4`. The current tray is in
`medicine/PLAN.md`.

## Old name to new name

| Old | New |
|---|---|
| `0.20mm Standard @Qidi Q2 - Quality` | `0.12mm Detail @Q2 0.4` (it was always 0.12 mm layers) |
| `0.20mm Standard @Qidi Q2 - Quality + Strength` | `0.20mm Strong @Q2 0.4` |
| `0.20mm Standard @Qidi Q2 - Vase` | `0.24mm Vase @Q2 0.4` |
| `SUNLU PLA+ 2.0 Tuned` | `SUNLU PLA+ 2.0 @Q2 0.4` |
| `Creality ABS - Tuned` | `Creality ABS @Q2 0.4` |
| `Creality ABS 0.4 Slow - Tuned` | merged into `Creality ABS @Q2 0.4` (it was identical) |
| `Generic ABS @Qidi Q2 0.4 nozzle - Copy` | merged into `Creality ABS @Q2 0.4` (same settings, minus the tuned pressure advance) |
| `Generic PLA @Qidi Q2 0.4 nozzle - Copy` | `Generic PLA @Q2 0.4` |
| Printer `Qidi Q2 0.4 nozzle - Copy` | `Qidi Q2 0.4 nozzle @Q2 0.4` (renamed; stock plus the network address) |
| Printer `Qidi Q2 0.4 nozzle - Slower` | merged into `Qidi Q2 0.4 nozzle @Q2 0.4`; see the note on retraction below |

Done on 2026-11-17: the six presets were imported, `- Copy` was renamed, and the old presets were moved to
a backup folder outside the repo.

## Steps, for a fresh Orca install

1. **Import:** in Orca, **File → Import → Import Configs…**, open `orca_q2_presets/` and select all six
   `.json` files.
2. **Printer:** select stock `Qidi Q2 0.4 nozzle`, click the connection (Wi-Fi) icon next to the printer
   dropdown, enter the printer's address, and save the preset as `Qidi Q2 0.4 nozzle @Q2 0.4`.
3. **Check** that the new filament and process presets appear under *User presets*.
4. **Re-export a backup:** **File → Export → Export Preset Bundle**. The bundle's printer preset contains
   the network address, so leave that file out of git.

**Change a preset in both places.** This folder is the backup. Orca and `orca_check.py` read the live presets in
`~/.config/OrcaSlicer/user/default/` first, so a change made only here never reaches the printer. Close Orca,
back up the live files, then change the same keys in both. An account that can't read the live presets changes
this folder and tells the user what to change in Orca; its own check passes either way.

**An account without its own Orca config** needs two things in `~/.config/OrcaSlicer/`, or the check stops with
"no machine preset named …": `system`, a link to `resources/profiles` in an OrcaSlicer checkout, and
`user/default/machine/Qidi Q2 0.4 nozzle @Q2 0.4.json`, a preset of that name that only inherits
`Qidi Q2 0.4 nozzle`.

## Command-line slicing (`orca_check.py`)

Every `make` export is sliced by `../orca_check.py`, which reads the model's `// ORCA:` lines for
its presets (see `.github/copilot_instructions.md`) and prints the time, filament and any Orca
warning. It runs the same OrcaSlicer build as the GUI, and handles the CLI's quirks:

- **The CLI ignores `inherits`**, so it fills every key a preset doesn't set itself with a
  default, and the estimates come out badly wrong. The script merges each preset with its whole
  inherits chain first, from Orca's live config (`~/.config/OrcaSlicer/`), falling back to this
  folder.
- **It rejects a user printer** (`Qidi Q2 0.4 nozzle @Q2 0.4`) because the stock presets only
  list `Qidi Q2 0.4 nozzle` as compatible, so the script lists the printer by name on the
  flattened copies.
- **It writes a log file into the current folder**, so the script runs it in a temporary one.
- **Its plate defaults to the cool plate** (35 °C bed). The script sets `High Temp Plate`, the
  plate the GUI has selected, so both the check and the project 3MF get a 60 °C bed from the PLA
  presets. The plate on the printer is textured PEI, but on the Q2 the plate type only sets the bed
  temperature (the start G-code gets nothing else from it), and PLA at 60 °C works on it. Switching
  to `Textured PEI Plate` would give 55 °C, inherited from Orca's generic PLA.
  `curr_bed_type=...` on a model's `ORCA:` line changes it.
- **2.6 writes the time and filament after the config block**, where 2.5 wrote them before it. The
  script reads both, and fails a check that reports no time or filament rather than passing an empty
  plate.

The script uses the 2.6.0-dev AppImage, the build the GUI runs (`~/.config/OrcaSlicer/OrcaSlicer.conf`),
and falls back to 2.5.

**The 3MF it leaves carries the model's needs, not these presets.** After a clean slice, Orca writes
the 3MF again, and the script strips Orca's preset block out of it. No preset names, speeds or
temperatures go in, so it opens with whatever printer, filament and process are selected, yours or
anyone else's. What does go in:

- The `ORCA:` line's process overrides, on each object (`Metadata/model_settings.config`). Orca keeps
  them even on a geometry-only import. A setting that matters for the model goes on the `ORCA:` line
  by key, because a process preset's name doesn't travel.
- The aux- and exhaust-fan speeds, as a custom G-code marker on the plate
  (`Metadata/custom_gcode_per_layer.xml`), one layer after the fans come on. Orca loads it when the
  3MF is opened as a project.

When objects carry settings, the script slices the new 3MF again with the plain presets and requires
the same time and filament as the check. `make CHECK=0` leaves a plain geometry-only 3MF.

**The fans, by material.** Two fans run at one speed all print: the aux fan (the side blower,
`M106 P2`) and the exhaust fan (`M106 P3`, Orca's filament settings > Air filtration). The part fan is
separate, and runs at 100% on every PLA layer.

**It is not known yet whether the exhaust fan blows air out of the printer or only moves it inside.**
"Exhaust" is Orca's name. On the printer's web panel `M106 P3` is the Chamber Circulation Fan, `M106 P2` the
Auxiliary Cooling Fan and plain `M106` (the part fan) the Cooling Fan. The panel's Chamber Fan is another one:
it has no slider, and is off for PLA.

| | Aux fan | Exhaust fan | Chamber heater |
|---|---|---|---|
| **PLA** (both PLA presets) | 20%; the check raises it to 40% when at least 10% of the layers take under 15 s | 50% | off |
| **ABS** (`Creality ABS @Q2 0.4`) | off | off during the print, 10% after | 60 °C |

These follow Qidi's own Q2 profiles, with two exceptions. Every Qidi PLA runs the exhaust at 100%
with no chamber heat, but at 100% it is loud, and 50% was as much as was tolerable. Every Qidi
ABS and ASA has both fans off and the heater at 55–60 °C. The PLA aux fan is our own: at 40%
on a big print it roughs up the side it blows on (the lamp-shade globe). Print PLA with the
top off: the whole top lifts off now, and the heat goes with it.

On 2026-12-02 the drum shade's test bands turned to spaghetti with the PLA aux and exhaust fans both
at 0. The chamber felt hot even with the door open and the lid half off. `SUNLU PLA+ 2.0 @Q2 0.4`
inherits from Orca's library, which leaves air filtration off, so it switches it on itself (on during
the print, off on completion). `Generic PLA @Q2 0.4` inherits it on from Qidi's profile.

The check puts the speeds in each 3MF's marker: `M106 P2 S51` (20%) or `S102` (40%), plus
`M106 P3 S127` (50%) for PLA, and `M106 P2 S0` and `M106 P3 S0` for ABS or ASA. For PLA it refuses either
fan below 20%, and the chamber heater on. `additional_cooling_fan_speed=...` and
`during_print_exhaust_fan_speed=...` on the `ORCA:` line force a value. The live presets were updated
on 2026-12-02; the earlier ones are in `~/orca-preset-backup-2026-12-02/`.

## When Orca warns

- **"Floating regions" also means resting on a sliver.** Orca ignores anything narrower than one line (0.42 mm)
  when it compares a layer with the one below.
- **Don't hunt for the spot by slicing a slab cut from the model.** Orca suspects every first-layer island under
  6 mm across, and a cut slab is full of them.
- **To find the spot,** slice with `--set enable_support=1 --set support_threshold_angle=3` and see where the
  support columns (`;TYPE:Support`) end in the G-code. `orca_check.py` deletes its working folder, so run it
  from a wrapper that keeps it.
- **Fix the shape; don't try random seeds** until one passes.
- **"Floating cantilever" also fires on a long bridge** between supports: 12.5 mm gaps failed, 4.8 mm passed.
- **A part about 250 mm wide may show as outside the plate,** because the Q2's front-left corner (11 × 16 mm) is
  excluded. Move it 2 mm right.

## Notes

- **Retraction from `- Slower` was not carried over.** That printer was the only place with longer
  retraction: 1.2 mm at 40 mm/s, retract-before-wipe 70 %, and a 0.6 mm normal z-hop. Your everyday
  `- Copy` used the stock 0.8 mm. If a filament strings, put those values in that filament's
  **Setting Overrides** tab rather than in a printer copy.
- **Thin bottoms in `0.12mm Detail`.** It keeps 3 bottom layers, which is only 0.36 mm at 0.12 mm layers.
  Tops are fine, because Orca enforces a 1 mm minimum top thickness. If bottoms look thin, set the Bottom
  shell thickness to 0.6 mm in that preset.
- **Flow cap.** Every filament here caps flow at 12 mm³/s. That is SUNLU's own value, and the ABS was
  lowered from Orca's 17. The cap only matters on Standard, where it limits the walls to about 143 mm/s.
  Run Orca's max-flow calibration before raising it: 18 mm³/s would cut the 160 mm medicine tray from
  32 h 21 to 27 h 22 (25 h 00 with `0.24mm Draft @Qidi Q2`).
- **Git:** `*.json` is in the repo's `.gitignore`, so these six files were force-added (`git add -f`). Being
  tracked, changes to them now show up in git; a new preset needs `git add -f` too.
