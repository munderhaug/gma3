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
  - GRID and XY: X is the column rank (no empty columns) and Y is the row (riser / floor), XY stays dense too (decided 2026-12-03, see the gap check below).
- **LEFT / RIGHT (changed 2026-12-03, Martin):** LEFT holds the floor tier (304, 305) and RIGHT the riser tier (301, 302, 306, 303), so the 10 LEFT/RIGHT bump lines use every strobe. Names and numbers stay. Before: LEFT 301 + 304, RIGHT 305 + 303.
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

## Gap check: MAtricks count empty grid columns (verified 2026-12-03)
**Result: gaps count.** Martin ran the test below in onPC 2.5.1.1 (selection at X 0, 2, 3, 5; X Group 3; Highlight on), stepping with Next:
1. all four (no step yet)
2. 301 + 302 (X 1: columns 0 and 3)
3. none (X 2: the empty columns 1 and 4)
4. 304 + 305 (X 3: columns 2 and 5)
5. 301 + 302 again (Next wraps from the last step to X 1)

With X Group set, the selection grid folds the cells into group positions (301/302 in one cell, 304/305 in another, the empty position between them).

So the base show's gapped grids behaved by stage position: CHORUS lit two different pairs, and KEYS 3 SYNTH WAVE GO really had a dark X=2 step. In the base show only the **XY** groups had gaps (WASH XY at X −2, 0, 2, 5, 7, 9; STROBE XY at 7, 9, 10, 12; BLINDER XY at 0, 2, 4, 6). GRID, LIN and SYM were dense. The groups built on 2026-12-03 are all dense, XY included: deciding whether XY goes back to stage spacing is the next step.

**Decision (Martin, 2026-12-03): XY stays dense.** The base show's gaps helped some lines and broke others:
- **Broken by the gaps:** CLAP 1 [07] (BLINDER XY at 0, 2, 4, 6, Group 4, X 1/3/2/4): X 2 and X 4 fall on empty columns, so 2 of 4 claps were dark. PERC1 [07] (STROBE XY, Group 3): only two of three positions hold strobes, so one hit is dark. Both work dense.
- **Needed the gaps:** CHORUS BUMPS DANS (Group 3 + Wings 2, X 1 and X 3) with 4 strobes. With the 6 dense slots it lights the outer pair, then the centre, so it works anyway.
- **Position-based waves:** the WASH XY phasers with Width 12 matched its 12-column span (one wave across the stage). On 8 dense washes, Width 12 covers 8/12 of a wave, so a rule sets Width to the unit count. The 4 SPOT XY lines with Width 12 were half a wave in the base show too (dense grid): decide them separately.
- Dense grids plus rules behave the same at every venue; stage spacing would tie each effect to the venue's columns.
- Not tested: whether MAtricks count from the leftmost fixture or from grid X 0 (the test started at 0). The findings above hold either way.

An earlier try that set X (the step) instead of X Group gave single strobes per step; ignore it.

**Test (2 minutes, by hand, programmer only).** STROBE XY has no gaps since the group build (2026-12-03 07:32), so build a selection with gaps on the command line:
1. `ClearSelection`
2. `Grid 0/0`, then `Fixture 301.1`
3. `Grid 2/0`, then `Fixture 304.1`
4. `Grid 3/0`, then `Fixture 302.1`
5. `Grid 5/0`, then `Fixture 305.1`

That puts strobes at X 0, 2, 3 and 5, with gaps at 1 and 4. Then set MAtricks X Group 3, step through X with Next, and note which strobes light:
- **Gaps count:** step 1 lights 301 + 302, step 2 is dark, step 3 lights 304 + 305. (This is what happened.)
- **Gaps don't count:** step 1 lights 301 + 305, step 2 lights 304, step 3 lights 302. The dense grids stand, and so do the rules above.

## Order of work
1. ~~`WOT_Tools stored`~~ done 2026-12-03: three parts. Decided (Martin, 2026-12-03): give 302 a neighbour's values in those three parts only.
   - **Values read** (`WOT_Tools strobes` v0.5.4, `reports/patched/WOT_tools_strobes_20261203_111503.json`): select 301 Thru 305, `At Sequence <n> Cue <c> Part 0` into the programmer, read with `GetProgPhaser`.
   - **inngang cue 1:** the four donors' Beam Plate (.2) are the same, white: ColorRGB R/G/B 100, ColorMacro1 0. 302.2 has nothing. Beam Strb (.1) has nothing on any of them.
   - **Cue 0 of NORSK CABARET DEL1 [01] and GUILTY FINALE [08]:** Beam Strb Dimmer 0 on all five, 302 included, and nothing on Beam Plate. So At shows nothing missing for 302 there, although `stored` (SelFix) doesn't list 302 in those parts. Not explained yet.
   - The donors are identical in all three parts, so it doesn't matter which one 302 copies.
   - **How:** no Clone (the manual scopes it to whole sequences only). `WOT_Tools strobes apply` (v0.6.0) sets what 302 lacks and all four donors share in the programmer, then `Store Sequence <n> Cue <c> Part <p> /Merge`, under one undo, and reads back (the 3 parts, plus a SelFix scan of every stored-value part before and after).
   - **Dry run** (`reports/patched/WOT_tools_strobes_20261203_111805.json`): inngang cue 1 only: 302.2 ColorMacro1 0, ColorRGB R/G/B 100. The cue 0 parts need nothing.
   - **First apply, 11:22** (v0.6.0, `WOT_tools_strobes_20261203_112231.json`): the store went in (302 added to the part, no other stored part changed), but 302.2 read back R/G/B **0**. On the Atomic's Beam Plate `Attribute "ColorRGB_R" At 100` gives R 0 (inverted) and pulls in the other colour channels; `At 0` gives 100 (probes 112333, 112403, programmer only). The old read-back counted only missing values, so it missed this.
   - **Applied, 11:28** (v0.6.3, `WOT_tools_strobes_20261203_112816.json`): 302.2 reads back white like 301.2, 0 mismatches, no other stored part changed. Done.
   - **Fix, v0.6.3:** copy instead of typing values: `Fixture 301.2`, `At Sequence 41 Cue 1 Part 0`, `Fixture 302.2 At Fixture 301.2` (verified in the programmer), then `Store … /Merge`. Differing values count as mismatches now. Dry run 112446: 302.2 R/G/B 0 → 100.
2. ~~Gap check, by hand~~ done 2026-12-03: gaps count (above). XY stays dense (decided).
3. ~~Group builder~~ done 2026-12-03 07:32 (`groups apply`, `reports/patched/WOT_tools_groups_20261203_073210.json`): every strobe group holds 301, 304, 302, 306, 305, 303 (the [Beam Strb] parts) in its target cells, and STROBE ALL is group 67. The grids are dense until the gap check (step 2) says otherwise.
4. Rules engine: dry run (a diff per line), then apply `strobe-steps` and `strobe-thirds`, and the two `check` rules once they're settled.
5. Cook, then play the sequences named above and look at them.
