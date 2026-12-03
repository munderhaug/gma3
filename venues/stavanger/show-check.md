# Stavanger: whole-show check and the last fixes (2026-12-03)

Fresh inventory after every apply: `reports/patched/WOT_inventory_20261203_143854.json.gz`.

## Cook report (FAILEDCOOKEDPART, base show vs now)
| Failure | Base | Now | Why |
| --- | --- | --- | --- |
| GroupPartlyCooked | 1 | 28 | COLOR 1 / row1 lines in NORSK CABARET DEL1/DEL2 [01], SYNTH WAVE [07], GUILTY FINALE [08], COLORSTACKROW1: the colour preset has no VDO values (below) |
| Preset | 8 | 9 | the same gap |
| Matricks | 417 | 414 | the dark X steps: BLIND G4#2 2/4 (by design), COL STR G4, PLATE G4B#2 (fixed by the plate rules below; BLIND G4#2 by the column rule, 15:28) |
| Group | 31 | 31 | unchanged |
New since the base show, besides the above: Phaser 91 'Sinus Bump 1x', 92 'Chase Bump 1x', SONG-PHASER 107 'BUILD DANS PÅ BORDET' (preset recipes, look by hand). Fixed since the base: PERC1 [07], KEYS 3 SYNTH WAVE GO, CLAP 1 [07].

## Preset coverage (`tools/preset_coverage.py`)
- **The VDO Atomic Bold has no values in any Color preset** (pool 4, 19 presets). The PLATE role plays on the VDOs (COLOR 1 and row1 hold them), so the song colour lines leave the VDOs uncoloured. Mini-B, Viper and PL-1 were filled; the VDO was not.
- Beam 'SHUTTER FAST' lacks the VDO (PLATE LIN in BEAM SHUTTER FAST#2); Color 'SEA GREEN' lacks the Mini-B. Left for Martin.
- SONG-PHASER 106 'FYFAEN BLINDER CLAPP' (Selective) holds no data at all, in the base show too: CLAP CHASE FYF[01] plays nothing from it.
- SHOW PHASERS and most SONG-PHASERS are Universal: no gap.

## VDO colour (`WOT_Tools vdocolour`, v0.10.0)
- Each Color preset gets the VDO's [Beams] (.1) and [Backlights] (.2) RGB, copied from the SlimPAR Pro Tri's values in the same preset (as Martin did for the PL-1). Stored with `/Global /Merge`: other types' values stay; the read-back checks every type's channel count.
- **WARMWHITE** (Martin): new Preset 4.20, RGB 100 / 60 / 20 (about 3000 K). Trim by eye.
- Found on the way (colourprobe, programmer only): typed `Attribute "ColorRGB_R" At v` reads back as 100 − v on every type (SlimPAR too), and preset data holds the read-back value, so the tool types 100 − target. `SetProgPhaserValue` changes nothing. The VDO's CTC (2000–11000 K) can't be reached from a command or Lua (lands in "CTC Disable"), so no preset touches CTC.
- Dry run 14:52 (`reports/patched/WOT_tools_vdocolour_20261203_145243.json`): 20 presets to fill, every one loaded into the programmer and read back exactly.

## WARMWHITE lines on blinder cues (`WOT_Tools colourlines`)
- Rule `colour_by_role` (rules.yaml): each cue part with a BLINDER line gets a line `<the part's own BLINDER group> + Preset 4."WARMWHITE"`, appended last. Off cues (blinder lines at Dimmer 0) are skipped: 9 parts. 34 parts get a line.
- Probe 14:58 (`…_145831.json`): `Pt:Append("StandardRecipe", undo)` makes the line; `Assign Group <n> At <line>` and `Assign Preset 4.<n> At <line>` set it (a quoted or unquoted `Set … Property "Selection"/"Preset"` does not). The probe line was deleted again; the part reads as before.
- Dry run: 34 parts to add, 0 missing. Needs WARMWHITE first (vdocolour apply).

## PLATE XY and the strobe intro (`WOT_Tools recipes`)
| Sequence | Base (40 plates in one row) | Now (4 × 3 VDOs) | Change |
| --- | --- | --- | --- |
| COL STR G4 (X 1, 2, 3, 2) | an even quarter, spread over the width | press 3 dark | rows: YGroup 3, step X → Y: LX row, riser row, floor row, riser row |
| KEY BUMPS [07] (Group 3 + shuffle, X 1, 2, 1, 2, 3) | a random third | 6 / 3 / 3 VDOs | rows, as above (4 VDOs per press; the shuffle goes) |
| PLATE G4B#2 (X 1, 4) | a quarter per press | press 2 dark | no wings: left column, right column |
| DANS PÅ BORDET INTRO (STROBE XY Group 6, X 1, 3, 4, 1) | 301, 302, 303, 301 | press 3 = dummy 306 (dark) | X 4 → 6: 303 |
| S-PLATE-DIM-FX (busking phaser) | – | – | keep: a phaser has no dark step |
Dry run 14:51 (`…_recipes_20261203_145116.json`): 12 lines, 48 property sets, every syntax check OK (Y, YGroup, X None included). `cuelit` now reads these four sequences for the read-back.

## Smaller decisions (recommended)
- 4 SPOT XY Width 12 lines: keep. The spots kept their count; the base show played them the same way.
- INTRO SIN SANG 4 [07] (SPOT SYM, no Wings): keep. Dummy 206 holds the sixth spot's phase, so the five spots keep the design's spacing.
- The wash phaser inside a preset: none found in the fresh inventory (no preset line on a WASH group with X MAtricks).

## Applied 2026-12-03 15:01–15:02 (Martin: "send all three"; each confirmed in onPC, each one undo)
- `recipes apply` 15:01 (`…_recipes_20261203_150113.json`): 12 lines, 48 sets, 0 failed, all read back, 0 failed cooks. Undo `WOT recipes stavanger`.
- `vdocolour apply` 15:01 (`…_vdocolour_20261203_150131.json`): 19 Color presets got VDO values (`/Global /Merge`), Preset 4.20 WARMWHITE created (Global). 0 failed; VDO values at target and every other type's channel count unchanged. Undo `WOT vdocolour stavanger`.
- `colourlines apply` 15:02 (`…_colourlines_20261203_150217.json`): 34 lines appended (group and WARMWHITE read back on each), 0 failed. Undo `WOT colourlines stavanger`. (A first try at 15:01 stopped before changing anything: the plugin wasn't reloaded after the probe forms were set.)
- `cuelit` 15:02 (`…_cuelit_20261203_150245.json`): COL STR G4 lights rows LX / riser / floor / riser; KEY BUMPS [07] rows 1, 2, 1, 2, 3; PLATE G4B#2 left column (401 405 409), right column (404 408 412); DANS PÅ BORDET INTRO 301, 302, 303, 301; BLIND G4#2 gives WARMWHITE to all 24 VDO parts; COLORSTACKROW1 now colours all VDO parts (plus the washes) in every colour.
- Fresh inventory 15:03 (`WOT_inventory_20261203_150355.json.gz`): Preset cook failures back to the base show's 8; Matricks 414 → 412 (the dark plate steps). Coverage: the VDO gap is closed; only SHUTTER FAST (VDO) and SEA GREEN (Mini-B) remain.
- GroupPartlyCooked reads 63 (28 before): the 34 new WARMWHITE lines and the COLOR 1 / row1 colour lines. cuelit shows every VDO part getting the colour, so the "partly" is most likely the VDO parent fixtures in these groups (the BLINDER/COLOR groups hold the parent and both parts in one cell, and the parent has no colour channels). Not a missing colour.

## The three "new" preset cook failures (checked 2026-12-03)
Phaser 91 'Sinus Bump 1x', Phaser 92 'Chase Bump 1x' and SONG-PHASER 107 'BUILD DANS PÅ BORDET' read `FAILEDCOOKEDPART` Matricks with `EMPTYLASTCOOKING` Yes. Not a rig problem:
- Their recipe lines have no selection and `DIRECTPROGRAMMERCOOKING` Yes: they cook against whatever is selected when the preset is called. With nothing selected the last cook is empty and reads "Matricks".
- That is the normal state: in the base show 342 such preset lines already read Matricks/empty (340 now). These three were last cooked with a selection in the base show; 5 others went the other way (11 → 13 read clean).
- Their lines are unchanged from the base show (shape, phase, speed, no MAtricks), and no sequence line references them.
Nothing to fix.

## Sequences outside the songs (checked 2026-12-03, Martin: "check sequences not part of a song")
The show has 214 sequences in Default (83 song-tagged, 131 others: busking FX, bumps, colour stacks, stunt targets, smoke/haze), 357 in STUNT-BUTTONS, 7 in OFF PROTECT, 1 in IMPORT.
- **Recipe lines:** every planner run reads all 764 sequence lines in Default, songs or not, so the busking sequences went through every rule. W-DIM-FX, W-PT, S-BEAM-DIM-FX, B-DIM-FX, S-PLATE-DIM-FX were reviewed and kept (`matricks-review.md`); B-DIM-FX got the WARMWHITE line; COLORSTACKROW1–5 now colour the VDOs.
- **Stored values** (`WOT_Tools stored`, `reports/patched/WOT_tools_stored_20261203_151550.json`): 28 parts hold hand-stored values (inngang, red, norge, goborot, Sequence 43, the old GUILTY FINALE block, haze/smoke/fan, BLINDER DIM, the song cue 0s). Every one holds every unit of each role it touches; the only gap is dummy 306 in inngang (no DMX).
- **STUNT-BUTTONS:** 322 buttons, no stored values. They run commands: `$STUNTGO Sequence "<busking sequence>" Cue n`, colour-stack row gotos, and MAtricks setters (below). 12 recipe lines, all on BEAM LIN (the BEAM role is empty here and in the base show).
- **Pool MAtricks:** WASH STUNT PT (STUNT pool, Group 6 + Wings 2) drives WASH SYM, STROBE SYM and PLATE SYM in W-DIM-FX, W-PT, S-BEAM-DIM-FX, S-PLATE-DIM-FX: on 8 washes it still steps one unit per group within each wing, mirrored, as on 6. SPOT STUNT PT is unchanged with the spots. SHOW PHASERS presets use Wings/Shuffle only: count-independent.
- **Stunt MAtricks buttons:** WASH/SPOT STUNT PT GROUPS, WINGS, BLOCKS offer 0–6 (sequences 5162–5167, `Set DataPool "STUNT" MAtricks … Property XGROUP n`). With Wings 2 that still covers one-per-unit on 8 washes (Group 4 and up). With no wings, Groups 6 on 8 washes pairs 1 + 7 and 2 + 8. **Cue 8 'GROUP = 8' added** to WASH STUNT PT GROUPS (Martin, 2026-12-03; `WOT_Tools stuntgroups apply` 15:28: copy of cue 6, part command `… Property XGROUP 8`, read back; cue 7 'Cue 7' stays empty as before). No STUNT-BUTTONS button fires it yet: Martin places one (a copy of WASH_PT_GROUPS_6 with `$STUNTGO Sequence "WASH STUNT PT GROUPS" Cue 8`).
- **Macros** (`WOT_Tools macros`, 88 in Default): none names fixtures, groups or MAtricks values. Only templates (`Assign Group Xkeys At Sequence y Cue 1 Part 0.1`) and Lua DMX-invert helpers.
- **OFF PROTECT, IMPORT:** no lines, no stored values.

## Blinder/plate bumps: columns and rows (Martin, 2026-12-03)
Martin's rule: a 4-cue bump lights one column per cue, left to right (401+405+409 → 402+406+410 → 403+407+411 → 404+408+412) or odd/even (columns 1, 3, 2, 4); a 3-cue bump lights one row per cue, top down. No cue dark.
- Every blinder/plate sequence with an X/Y step (inventory 150355): BLIND G4#2, CLAP 1 [07], COL STR G4 (4 cues each), KEY BUMPS [07] (5 cues), PLATE G4B#2 (2 cues). No 3-cue blinder/plate bump exists.
- Rules (`rules.yaml`): `blinder-plate-columns` (BLIND G4#2, CLAP 1 [07]: odd/even, as the base show ordered them) and `plate-columns` (COL STR G4: left to right). The step comes from the cue's place in the sequence (`steps` rule in `tools/recipes.py`). They replace `blind-g4-2-block` and take COL STR G4 out of `plate-xy-rows`.
- BLIND G4#2 moves from BLINDER SYM to BLINDER XY (`Assign Group 29 At Sequence 5119 Cue c Part 0.1`), XWings and XBlock cleared. The apply re-sends every MAtricks target after the Assign; the preset read back unchanged. Its WARMWHITE line stays on BLINDER SYM (colour on all).
- COL STR G4: rows → columns (XGroup 4, X 1–4; YGroup/Y cleared).
- Kept: CLAP 1 [07] (already odd/even columns), KEY BUMPS [07] (5 cues, rows 1, 2, 1, 2, 3 as designed), PLATE G4B#2 (2 cues: left column, right column).
- Dry run 15:28 (`WOT_tools_recipes_20261203_152801.json`): 8 lines, 24 sets, 0 differ, syntax checks OK. Applied 15:28 (`…_152848.json`, Martin confirmed in onPC): 4 group assigns, 32 sets, 0 failed, 0 read-back mismatches, 0 failed cooks; one undo `WOT recipes stavanger`. A dry run after it (`…_152928.json`) reads all 8 as same.
- `cuelit` 15:29 (`WOT_tools_cuelit_20261203_152910.json`), dimmer per press: COL STR G4 401+405+409, 402+406+410, 403+407+411, 404+408+412; BLIND G4#2 401+405+409, 403+407+411, 402+406+410, 404+408+412. No dark press left (the Block 3 version had presses 2 and 4 dark).

## New 3-row bumps: BLIND G3 and COL STR G3 (Martin, 2026-12-03)
Martin: "create new bumps for plate and blinder based on 3 cues (top and down) in the same way the others are created".
- Rules `new_bumps` (`rules.yaml`), planned by `tools/recipes.py` (GENERATED `newbumps` block), made by `WOT_Tools newbumps` (v0.12.0): a copy of the 4-cue bump (same appearance, timing, WARMWHITE line on the blinder), renamed, cue 4 deleted, the step line set to YGroup 3 + Y 1/2/3 (X and XGroup cleared).
  - **BLIND G3**, Sequence 5121: copy of BLIND G4#2 (5119), BLINDER XY.
  - **COL STR G3**, Sequence 5087: copy of COL STR G4 (5085), PLATE XY.
- Fresh inventory before (`WOT_inventory_20261203_153412.json.gz`): the rules plan 0 changes, so every earlier apply holds.
- Dry run 15:35 (`WOT_tools_newbumps_20261203_153542.json`). Applied 15:35 (`…_153550.json`, Martin confirmed in onPC): 6 commands (`Copy Sequence a At Sequence b /NoConfirmation`, `Label Sequence n "<name>"`, `Delete Sequence n Cue 4 /NoConfirmation`), 24 property sets, 0 failed, every step line at target, 0 failed cooks; one undo `WOT newbumps stavanger`. A dry run after it (`…_153619.json`) reads both as same.
- `cuelit` 15:36 (`WOT_tools_cuelit_20261203_153613.json`), dimmer per press: 401–404 (LX row), 405–408 (riser row), 409–412 (floor row) on both; BLIND G3 also gives WARMWHITE to all 24 VDO parts. No dark press.
- Not on an executor or button: Martin assigns them where he wants them.

## New L/R bumps: BLIND L/R and COL STR L/R (Martin, 2026-12-03)
Martin: "make a 2 cue LR bump for blinder and plate as well".
- Built like WASH LR BUMP and STROB L/R: cue 1 on the LEFT group, cue 2 on the RIGHT group, no MAtricks. Rules `new_bumps` with `groups` (per cue, in cue order): copy of the 4-cue bump, cues 3 and 4 deleted, `Assign Group <n> At <line>`, X and XGroup cleared.
  - **BLIND L/R**, Sequence 5122: copy of BLIND G4#2 (5119), BLINDER LEFT (47) / BLINDER RIGHT (48); keeps the WARMWHITE line.
  - **COL STR L/R**, Sequence 5088: copy of COL STR G4 (5085), PLATE LEFT (43) / PLATE RIGHT (44).
- Dry run 15:39 (`WOT_tools_newbumps_20261203_153904.json`; BLIND G3 and COL STR G3 read same). Applied 15:40 (`…_154054.json`, Martin confirmed in onPC): 8 commands, 4 group assigns, 8 property sets, 0 failed, every line at target, 0 failed cooks; one undo `WOT newbumps stavanger`. A dry run after it reads all four new bumps as same.
- `cuelit` 15:41 (`WOT_tools_cuelit_20261203_154119.json`), dimmer per press on both: 401 402 405 406 409 410 (left half), then 403 404 407 408 411 412 (right half).
- Not on an executor: Martin assigns them.
