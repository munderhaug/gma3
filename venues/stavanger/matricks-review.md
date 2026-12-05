# Stavanger: review of the MAtricks lines no rule covers (2026-12-03)

Inventory refreshed after every apply: `reports/patched/WOT_inventory_20261203_132610.json.gz`. Planner: `tools/recipes.py … --baseline reports/baseline/WOT_inventory_20261202_233338.json.gz`. On the fresh inventory it plans **0 changes**: every applied rule reads as done.

## Planner fix: design values from the base show
- The phaser rule used to scale from the values it found. On a fresh inventory (Group 8, Measure 2.67) it planned 11 changes again: a second apply would have scaled them by 4/3 twice. Nothing was sent.
- With `--baseline` it computes every target from the base show's line (same owner and index, same line name) and changes only what differs from the target. On the old inventory it still gives the applied plan; on the fresh one it gives 0.
- Coverage also counts a line as covered when a rule matches its base-show values. Lines a rule already changed no longer show as uncovered.
- **Always pass `--baseline`** from now on.

## What is left, and what each hit lights now
Read with `WOT_Tools cuelit` (v0.9.3, read only; report `reports/patched/WOT_tools_cuelit_20261203_132826.json`). Strobe slots: 1 = 301, 2 = 304, 3 = 302, 4 = 306 (dummy), 5 = 305, 6 = 303. Blinders: 401–404 LX, 405–408 riser, 409–412 floor, left to right.

| Sequence | Design (base show) | Now | Verdict |
| --- | --- | --- | --- |
| CHORUS BUMPS DANS [01] (STROBE XY Group 3 + Wings 2, X 1 / 3; 68 hits in NORSK CABARET DEL1 [01]) | outer pair / inner pair | outer pair 301 + 303 / centre 302 | keep: same as strobe-thirds |
| CLAP 1 [07] (BLINDER XY Group 4, X 1–4; fired only from the old SYNTH WAVE block) | gapped XY: 2 blinders, dark, 2 blinders, dark | one column of 3 VDOs per hit (401+405+409, 403+407+411, 402+406+410, 404+408+412) | keep: 4 even hits on the 4 × 3 grid |
| BLIND G4#2 (BLINDER SYM Group 4 + Wings 2, X 1, 3, 2, 4; no timecode) | outer pair, dark, inner pair, dark | 4, 2, 4, 2 VDOs (406+407+409+412 / 401+404 / 402+403+410+411 / 405+408) | Block 3 applied 14:26, replaced by columns 15:28 (below) |
| SWEET DREAMS BLACKOUT CLAP [07] washes (Width 4) | (1+5), 3, (2+6), 4 | even pairs | keep (decided earlier) |
| W-DIM-FX, W-PT, S-BEAM-DIM-FX, B-DIM-FX, S-PLATE-DIM-FX (busking FX: pool MAtricks Group 6 + Wings 2, or Group 4 + Wings 2) | per unit or pairs per wing | washes 4 steps of pairs; strobes 3; blinder XY 2 column pairs; plate 6 | keep: per-wing groups scale by themselves and split evenly; speed is played live |

## Checks of earlier applies (same read)
- strobe-steps: STROBE G4 lights 301, 305, 304, 303, one strobe per hit (302 and dummy 306 never). BUMP VERSE1 FREDAG [01] lights 301, 304, then 303 + 305: two strobes, as the design's X 3 + X 4.
- strobe-thirds: KEYS 3 SYNTH WAVE GO and PERC1 [07] light outer pair 301 + 303, floor pair 304 + 305, centre 302.

## BLIND G4#2: Block 3 (Martin, 2026-12-03)
- Every cue is a Go cue, pressed by hand (no timecode, no Follow or Time cues), so the design's dark presses are real, not filled by a follow cue.
- Rule `blind-g4-2-block` (rules.yaml): XBlock 3 (12 / 4) on the 4 lines, so each design blinder becomes 3 neighbouring VDOs in the SYM loop.
- Dry run 14:25 (`WOT_tools_recipes_20261203_142555.json`): 4 lines, 4 sets, syntax check OK. Applied 14:26 (`…_142606.json`): 4 sets, 0 failed, all read back at 3; one undo `WOT recipes stavanger`.
- `cuelit` 14:26 (`WOT_tools_cuelit_20261203_142631.json`): press 1 lights 401–404 (LX row) + 406 + 407 (riser centre); press 2 dark; press 3 lights 405 + 408 (riser ends) + 409–412 (floor row); press 4 dark. 6 VDOs per lit press, as planned.
- Cues 2 and 4 now report a failed cook (`Matricks`): their X step selects nothing, which is the dark press. The base show already flagged cue 4 the same way.

## BLIND G4#2: columns instead (Martin, 2026-12-03 15:28)
Superseded: Martin's bump rule (4 cues = one column per cue, no dark cue) replaced Block 3. Now BLINDER XY, XGroup 4, X 1, 3, 2, 4: 401+405+409, 403+407+411, 402+406+410, 404+408+412. Details: `show-check.md` (Blinder/plate bumps).

## Song phaser presets with their own MAtricks (2026-12-04, Martin: "copy both")
Recipe lines inside presets carry MAtricks that sequence lines inherit (shown as `<6>` on the line); `recipes.py` only read line MAtricks, so two SONG-PHASER presets were missed:
- 24.105 'FYFAEN CHORUS KLAPP [01]' (Group 3, Wings 2, Ramp Up, Measure 3, 104 BPM), used on WASH SYM and SPOT SYM in 'FYFAEN CHORUS 1 [01]'.
- 24.106 'FYFAEN BLINDER CLAPP' (Group 3, Ramp Down, Measure 3), used on WASH XY and BLINDER XY in 'CLAP CHASE FYF[01]'.

`WOT_Tools phasercopy apply` (v0.18.1, 2026-12-04 14:40, one undo, 10 commands, 0 failed, read back): copies 24.109 'FYFAEN CHORUS KLAPP [01] W8' and 24.110 'FYFAEN BLINDER CLAPP W8' with Group 4 and Measure 4 (washes keep units per step, step-locked shape Measure × 4/3); only the wash lines point at the copies (Sequence 197 Cue 1 Part 0.2, Sequence 211 Cue 1 Part 0.2), 0 failed cooks. Spot and blinder lines keep the originals. Verified forms: `Copy Preset 24.105 At Preset 24.109 /NoConfirmation`, `Label Preset …`, `Set Preset 24.109.1 Property "XGroup"/"Measure" …`, `Assign Preset 24.109 At Sequence 197 Cue 1 Part 0.2`.
Open: `recipes.py` should read the effective MAtricks (line, else preset line) so the next venue catches these.
