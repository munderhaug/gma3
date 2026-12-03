# Strobes in Stavanger: clone or not, groups and bumps

Analysis 2026-12-03, from the baseline and patched inventories. The rules are in `rules.yaml` (`groups`, and `effects` with ids `strobe-*`).

## Answer
- **Don't clone.** Rebuild the strobe groups by position, then fix the bump lines with the four `strobe-*` rules.
- **Hand-stored values: 3 cue parts need 302 added** (`WOT_Tools stored`, 2026-12-03). inngang cue 1 and cue 0 of NORSK CABARET DEL1 [01] and GUILTY FINALE [08] hold values for 301, 303, 304 and 305, but not for 302. Copy a neighbour's values to 302 in those three parts only, or turn them into recipe lines. No full clone.

## Why cloning isn't needed
- **302 is the only new strobe.** It's the centre unit on the riser, with no data. 301 and 303–305 are the old four (renumbered), and they keep their data. 306 is the dummy.
- **Every strobe cue is a recipe line on a STROBE group.** There are 94 lines, all in the Default pool and all standard recipes (no phasers). A fixture plays a line when it's in the line's group, so 302 plays everything once the groups contain it.
- **Same fixture type.** 302 is an Atomic 3K LED like the others, so the global strobe presets already cover it.
- **Cloning copies group membership** (verified in 2.5). 302 would land in the donor's slots, on the donor's side, and the group builder rewrites those groups anyway.
- **What cloning would add: hand-stored values.** 26 cue parts in 16 sequences hold values stored outside recipes (patched show; 27 in the baseline, since `inngang` lost one). The largest are GUILTY FINALE (8 parts), SMOKE TIMER (3) and inngang (2); the others are haz, norge, red, goborot, Sequence 43, NORSK CABARET DEL1/DEL2 [01], SYNTH WAVE [07], GUILTY FINALE [08], HAZE, SMOKE, FAN and BLINDER DIM. `WOT_Tools stored` (2026-12-03) found strobe values in three of them (see the Answer). The rest hold washes, spots, VDOs, the old XLEDs (701–740) and the haze, smoke and fan units (501–552).

## Groups (rules.yaml)
- **Six slots, left to right:** 301, 304, 302, 306 (dummy), 305, 303.
  - Used by STROBE LIN, GRID, XY and SYM. SYM was in LIN order in the base show, so it stays that way.
  - GRID and XY: X is the column rank (no empty columns) and Y is the row (riser / floor), until the gap check below is done.
- **LEFT:** 301 and 304. **RIGHT:** 305 and 303. The centre strobe and the dummy are in neither, so L/R bumps stay symmetric and 302 stays dark in them.
- **STROBE ALL (new):** all the Atomics, i.e. 301–305, dummy 306 and the 12 VDOs 401–412. The dummy keeps the grid symmetric: 5 columns on each side of the centre.

## Bumps: what six slots do to each kind of line
| Lines | Kind (sequences) | With 6 slots, unchanged | Fix |
| --- | --- | --- | --- |
| 30 | All strobes at once (STROB ALL, STROBE DIM, …) | Fine | None |
| 10 | LEFT / RIGHT bumps | Fine: 2 per side | None |
| 11 | Random generators (RND FAST / MED) | Fine: random per fixture; the dummy has no output | None |
| 25 | Single-strobe steps, Group 4 (or 5), X = 1…4. GRID: BUMP VERSE1 FREDAG [01], MYSTISK INTRO BUMP [07], SYNTH BUMP SWEET [07], BUMP1 FREESTYLA [01]. LIN: STROBE G4, KEYS BUMP 2 GUILTY GO | **Broken:** X=1 is 301+305, X=2 is 304+303, X=3 is 302, X=4 is the dummy (dark) | `strobe-steps`: Group 6, X 1/2/3/4 → 1/2/5/6. That steps left to right over 301, 304, 305, 303 |
| 4 | The same steps written with Width 4 (SWEET DREAMS BLACKOUT CLAP [07]) | Probably the same problem | `strobe-steps-width`: Width 6, the same X map. Check what Width does first |
| 6 | Thirds, Group 3 without wings, X = 1…3 (KEYS 3 SYNTH WAVE GO; PERC1 [07] with Shuffle 231) | **Lopsided:** X=1 is 301 + dummy, X=3 is 302 + 303 | `strobe-thirds`: add Wings 2. X=1 is the outer pair, X=2 the floor pair, X=3 the centre. Check PERC1's shuffle in onPC |
| 2 | CHORUS BUMPS DANS [01], Group 3 + Wings 2, X=1 and X=3 | Fine: outer pair, then centre | None |
| 4 | DANS PÅ BORDET INTRO, Group 6, X = 1, 1, 3, 4 | **Broken:** X=4 is the dummy | `strobe-dans-pa-bordet`: remap after the gap check |
| 2 | S-BEAM-DIM-FX, Group 4 + Wings 2 and pool MAtricks `WASH STUNT PT` (timing spread only, no X) | Even mirrored spread | None; look at it once |

Total: 94 lines. 39 need a rule (25 + 4 + 6 + 4); the rest work as they are.

### Why "outer four" for the single steps
The bumps are tied to four musical hits, so they keep four steps. Group 6 makes each slot its own group. X 1, 2, 5, 6 lights 301, 304, 305, 303: the same left-to-right walk as the old four strobes, and 302 is left out. A five-step version with 302 would need an extra cue in each bump sequence.

## Open: do MAtricks count empty grid columns? (gap check)
This decides the XY/GRID grids and the DANS PÅ BORDET remap. The old STROBE XY had its strobes at grid X 7, 9, 10 and 12, and the base show points both ways:
- **CHORUS** (Group 3 + Wings 2, X=1 and X=3) only lights two different pairs if gaps count.
- **KEYS 3 SYNTH WAVE GO** (Group 3, X = 1…3) would have a dark X=2 step if gaps count.

**Test (2 minutes, by hand, programmer only).** STROBE XY has no gaps since the group build (2026-12-03 07:32), so build a selection with gaps on the command line:
1. `ClearSelection`
2. `Grid 0/0`, then `Fixture 301.1`
3. `Grid 2/0`, then `Fixture 304.1`
4. `Grid 3/0`, then `Fixture 302.1`
5. `Grid 5/0`, then `Fixture 305.1`

That puts strobes at X 0, 2, 3 and 5, with gaps at 1 and 4. Then set MAtricks X Group 3, step through X with Next, and note which strobes light:
- **Gaps count:** step 1 lights 301 + 302, step 2 is dark, step 3 lights 304 + 305. The grids keep the true stage columns (1, 5, 9, 10, 13, 17), the rules are reworked for those, and `groups` runs again.
- **Gaps don't count:** step 1 lights 301 + 305, step 2 lights 304, step 3 lights 302. The dense grids stand, and so do the rules above.

## Order of work
1. ~~`WOT_Tools stored`~~ done 2026-12-03: three parts. Decide: copy a neighbour's values to 302 there, or convert those parts to recipe lines.
2. Gap check, by hand.
3. ~~Group builder~~ done 2026-12-03 07:32 (`groups apply`, `reports/patched/WOT_tools_groups_20261203_073210.json`): every strobe group holds 301, 304, 302, 306, 305, 303 (the [Beam Strb] parts) in its target cells, and STROBE ALL is group 67. The grids are dense until the gap check (step 2) says otherwise.
4. Rules engine: dry run (a diff per line), then apply `strobe-steps` and `strobe-thirds`, and the two `check` rules once they're settled.
5. Cook, then play the sequences named above and look at them.
