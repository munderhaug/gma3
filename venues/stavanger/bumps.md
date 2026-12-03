# Wash bumps on 8 washes (Stavanger)

2026-12-03. The `wash-width` rule (Group 3 + Wings 2 → Group 4) matches 24 lines; 20 of them are bumps with fixed X steps. On 8 washes Group 4 + Wings 2 gives 4 pairs, so 3-cue bumps would leave a pair dark.

## How they are fired (`WOT_Tools timecode`, `reports/patched/WOT_tools_timecode_20261203_120811.json`)
- Every hit is a timecode `Go+` followed by `Off`. The sequences have Restart Mode **Next Cue** and Wrap Around on, so each hit plays the next cue and the steps **rotate** across phrases; they don't restart at cue 1.
- Hits per phrase vary: BUMP1 KEYS SANG 3 [07] 2, 5 and 24 hits (63 in all, in SYNTH WAVE [07] and its copy #2); BUMP2 SHE BANGS [08] 10; INTRO BUMP LETS GET [08] 33 (GUILTY FINALE [08]).
- KEYS BUMPS 2 [07] and WASH 4 BUMP have no timecode events (fired some other way). STROBE1 SHE BANGS [08] is one cue, On/Off.

## Proposal (Martin, 2026-12-03: "make it 4 cue bumps")
A 4th cue fits: the rotation then covers all 4 pairs evenly, and the timecode stays as it is.

| Sequence | Now (X per cue) | 4-cue version |
| --- | --- | --- |
| BUMP1 KEYS SANG 3 [07] (WASH SYM: 100 + WHITE lines) | 1, 2, 3 | 1, 2, 3, 4 (SYM pairs run centre → outer) |
| BUMP2 SHE BANGS [08] (WASH GRID + SPOT GRID) | 1, 3, 2 (outer, centre, middle) | washes 1, 4, 2, 3 (outer, centre, then the middle pairs); spots: open |
| INTRO BUMP LETS GET [08] (same layout) | 1, 3, 2 | as BUMP2 |
| WASH 4 BUMP (WASH XY, part 2) | 1, 2, 3 | 1, 2, 3, 4 |
| KEYS BUMPS 2 [07] (WASH LIN) | 1, 2, 1 | stays 3 cues (an A-B-A figure, not a rotation): Group 4, X 1 outer pair, X 2 the next |
| STROBE1 SHE BANGS [08] | one cue, X 1 | stays: Group 4, X 1 = outer pair |

Open: the SPOT GRID lines in the two [08] bumps. Spots are still 6 units (3 pairs), so cue 4 needs a spot choice: no spot line (washes only on that hit), or repeat a spot step.
Not yet known: the command form to set a recipe line's X in a copied cue (discovery step before the apply).

## Dry run, 12:27 (`WOT_Tools bumps` v0.7.0, `reports/patched/WOT_tools_bumps_20261203_122734.json`)
- BUMP1 KEYS SANG 3 [07]: 6 XGroup sets + cue 4. WASH 4 BUMP: 3 sets + cue 4. BUMP2 SHE BANGS [08]: 4 sets + cues 4–12 (24 copies and sets in all; syntax check accepted).
- **INTRO BUMP LETS GET [08] skipped:** it has an extra cue 2.1 named "Cue 1", with no values and no lines, triggered on Go. With tracking it repeats cue 2, so the rotation today is outer, centre, centre, middle. BUMP2 SHE BANGS [08] has no such cue.

## Cue 2.1 kept as a hold cue (Martin, 2026-12-03: "do not delete if it is not necessary")
- It isn't a ready cue: no values, no recipe lines, no command, no MIB. Cue 2 and 2.1 differ only in name, number, `RELEASE` (cue 2 Yes, 2.1 unset; meaning not checked in the manual) and own data.
- The 33 timecode hits in GUILTY FINALE [08] (239.2–252.0 s) are an irregular fill, not a bar grid, so 2.1 doesn't pad the cycle to a bar length. It only repeats cue 2's look once per cycle.
- Deleting it isn't needed. `WOT_Tools` v0.7.1 treats a cue with no lines, no own data and no command as a hold cue: it leaves the cue untouched, reports it (`holdCues`), leaves it out of the cue count, and the read-back checks it is still there.
- After the apply, the cycle is 1, 2, 2.1 (repeat of 2), 3 … 12: 13 hits with one repeat, as today.

## Dry run, 12:32 (v0.7.1, `reports/patched/WOT_tools_bumps_20261203_123236.json`)
- 4 sequences, 37 copies and sets, no warnings, syntax check OK.
- BUMP1 KEYS SANG 3 [07] 3 → 4 (6 sets + cue 4); WASH 4 BUMP 3 → 4 (3 + cue 4); BUMP2 SHE BANGS [08] 3 → 12 (4 + cues 4–12); INTRO BUMP LETS GET [08] 3 → 12 (4 + cues 4–12, hold cue 2.1 kept).

## Applied, 12:36 (v0.7.1, `reports/patched/WOT_tools_bumps_20261203_123627.json`)
- Confirmed by Martin in onPC (dialog open 73 s). One undo: `WOT bumps Stavanger`.
- 20 cue copies (cue 1 → new cues), 67 line sets (XGroup/X), 0 failed.
- Read-back: BUMP1 KEYS SANG 3 [07] 4 cues, WASH 4 BUMP 4, BUMP2 SHE BANGS [08] 12, INTRO BUMP LETS GET [08] 12 + hold cue 2.1; 0 sets left, 0 failed cooks, nothing else changed.
- To do: Martin plays the timecode passages (SYNTH WAVE [07], SHE BANGS, GUILTY FINALE [08]) and checks the rotation by eye, then saves the show.
