# Stavanger: speed review of the wash-width phasers (2026-12-03)

The wash-width rule (applied 12:42) moved 4 phaser lines from XGroup 3 to XGroup 4 (6 → 8 washes). This file looks at each one to decide whether it needs its timing adjusted. Sources: inventory `WOT_inventory_20261203_115613.json.gz`, `WOT_Tools tempo` (report `reports/patched/WOT_tools_tempo_20261203_124655.json`), MA manual.

## How the timing works (manual)
- **Measure** = beats per phaser cycle. Cycle = Measure × 60 / speed (phaser page, 2.0 manual: 4 beats at 120 BPM repeat every 2 s).
- MAtricks Group spreads the phase over the groups, so each group fires once per cycle. Step = cycle / groups. On 3 → 4 groups the cycle stays the same and each step gets 3/4 as long.
- To keep the old step length, set Measure × 4/3 instead of speed × 3/4. That works the same on lines driven by a speed master, where the line's own speed may not count. (The manual doesn't say how a speed master and the line's speed combine. At 60 BPM both readings give 1:1 with the master.)
- Adaptive Measure (2.4 feature: measure = grid positions on X) is off on all four lines.

## Song tempo
- Only GUILTY FINALE [08] sets tempo: part commands `Master 3."SONG" At BPM …` at cue 0.5 SETUP (160), cue 6 INTRO CRAZY (103) and cue 12 FADE LETS GET LOUD (132).
- When the GUILTY FINALE [08] song cues fire (timecode): cue 2 VERSE 70.97 s, cue 3 CHORUS 94.52 s, cue 6 137.68 s, cue 12 238.71 s, cue 13 INTRO 253.55 s, cue 15 REF 275.19 s, cue 17 CHORUS 320.12 s, cue 18 BREAK 347.39 s.
- NORSK CABARET DEL2 [01] has no tempo command. Its phasers run at their own speed.

## The four lines

| Sequence | Runs (timecode) | Line | Speed source | Measure | Old step | New step (Group 4) | Reading |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CIRCLE1 LETS GET [08] | 238.8–297.5 s, 319.8–345.8 s (Let's Get Loud, 132) | WASH SYM Circle, Mirror, XINVW; also SPOT SYM (Group 3) | own 17 BPM, no master | not set | cycle 3.53 s (7.8 beats at 132) | same cycle | free-running movement, not on the beat: **keep** |
| DIM2 FREESTYLA [08] | 71.1–94.6 s (VERSE; SONG 160) | WASH XY Snap | SONG master (line 60 BPM) | 2 | 2/3 beat (quarter-note triplets) | 1/2 beat (8ths) | cycle = 2 beats either way; steps move from triplets to straight 8ths |
| DIM1 LETS GET [08] | 253.1–260.1, 274.9–298.1, 319.8–346.7 s (INTRO, REF, CHORUS; SONG 132) | WASH SYM Snap + SPOT SYM Snap (spots stay Group 3) | SONG master | 2 | both 2/3 beat, in unison | washes 1/2 beat, spots 2/3 beat | washes and spots no longer hit together (4 against 3 per 2 beats) |
| FREAD VERSE 1 KNIPS [01] | 253.6–286.3 s (NORSK CABARET DEL2 [01]) | WASH XY Ramp Down | own 110 BPM | 3 | 1 beat at 110 (3 groups in 3 beats) | 3/4 beat | step-locked: Measure 3 with 3 groups = one group per beat |

## Decision: one rule for every changed phaser (Martin, 2026-12-03: base it on what we adjusted, then "do what you think is the absolute best solution")
Spots are unchanged (6 = 5 + dummy 206), so their lines are the reference and stay as they are. Only roles whose count changed are adjusted: washes 6 → 8. Blinders 4 → 12 have one phaser, and it stays. The rule is `phaser_scaling` in `rules.yaml`, planned by `tools/recipes.py`:
- **Width:** keep the design's units per step. Group 3 → 4 and Group 6 → 8 on washes (Group 6 on 8 washes would pair units 1 + 7 and 2 + 8 by column modulo). Lines without Group spread per unit already. Group 5 (FREDAG INTRO), Group 2 + Wings 2 (CIRCLE FAST SHE BANGS) and Group 3 on 4 blinders (KLAPP CHASE FREDAG) never split evenly, so they stay.
- **Timing:** step-locked shapes (Snap, Ramp Down, Ramp Up, Flyout, Trapeze) keep the design's step length: Measure × 4/3. DANS PÅ BORDET BUILD has no Measure and no master, so it gets speed 120 → 90. Smooth shapes (Sine, Relative Sine, Circle) keep their cycle: the wave still crosses the rig once per cycle, with each wash breathing at the same rate.
- So DIM1 LETS GET hits with the spots again (both every ⅔ beat), and FREAD VERSE 1 KNIPS plays one group per beat again.
- Full table, with every kept line and its reason: `reports/patched/recipes-dryrun.md` (section phaser-scaling).

## Dry run 13:01 (`WOT_Tools recipes` v0.9.0, `reports/patched/WOT_tools_recipes_20261203_130104.json`)
- 19 lines, 25 property sets: XGroup 6 → 8 on 12 lines, 3 → 4 on 1; Measure × 4/3 on 10 (2 → 2.6667, 2.5 → 3.3333, 3 → 4, 8 → 10.6667); SpeedX 120 → 90 on 1.
- The 46 lines applied at 12:42 read as same (the plan is idempotent). 0 differ, 0 missing.
- Syntax checks, a no-op per property, read back unchanged: `Set Sequence <n> Cue <c> Part <p>.<line> Property "XGroup"|"Measure"|"SpeedX" "<number>"` all OK (Measure reads " 2.00", SpeedX "120.00 BPM").
- Open: how many decimals onPC keeps for Measure 2.6667. The read-back accepts ±0.006 and records the value. If it is 2.67, the drift against the spots is about 0.06 beat over DIM1's longest run (27 s).

## Applied 13:08 (v0.9.0, `reports/patched/WOT_tools_recipes_20261203_130818.json`)
- Confirmed by Martin in onPC (dialog open 164 s). One undo: `WOT recipes stavanger`.
- 25 property sets, 0 failed, 0 read-back mismatches, 0 failed cooks; the 46 earlier lines unchanged.
- Measure reads back with 2 decimals: 2.6667 → " 2.67", 3.3333 → " 3.33", 10.6667 → "10.67". Whether onPC keeps more internally is not known. At worst 2.67 runs 0.1 % slow against the spots (about 0.06 beat over DIM1's longest run).
- To do: Martin plays the changed songs and checks by eye: DIM1 LETS GET (washes with spots), the SWEET DREAMS chases, SANG 2, FREAD VERSE 1 KNIPS, KLAPP CHASE FREDAG.
