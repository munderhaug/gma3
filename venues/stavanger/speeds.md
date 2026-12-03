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

## Proposal
- **CIRCLE1 LETS GET [08]:** keep. The cycle isn't tied to the beat.
- **FREAD VERSE 1 KNIPS [01]:** Measure 3 → 4. One group per beat at 110 again, and a full sweep per bar. Check that the song is about 110 BPM: no tempo command in that block.
- **DIM2 FREESTYLA [08]:** keep Measure 2. The sweep stays 2 beats, and 4 steps land on straight 8ths at 160. Measure 2.67 would bring back the triplet steps instead.
- **DIM1 LETS GET [08]:** washes now hit 4 times and spots 3 times per 2 beats. Options:
  - keep (4 against 3)
  - spots Measure 2 → 1.5, so every hit lands on an 8th (the spot sweep repeats every 1.5 beats)
  - washes Measure 2 → 2.67, so hits line up with the spots on triplets (the wash sweep repeats every 2.67 beats)
- Untested: the command form for Measure (`Set … Property "Measure" "4"`). It needs a syntax check before an apply.
