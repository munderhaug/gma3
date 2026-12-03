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
