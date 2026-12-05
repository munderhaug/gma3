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

## Wash chases and bumps with an X step (2026-12-03)
Read with `WOT_Tools cuelit` (v0.9.1, read only: select, `At Sequence n Cue c Part p`, read the programmer, ClearAll; report `reports/patched/WOT_tools_cuelit_20261203_131026.json`). Every hit fires as Go+/On then Off 0.1 s later, so each hit is the cue alone (no build-up).

| Sequence | Design (6 washes) | Read on 8 washes | Plan |
| --- | --- | --- | --- |
| INTRO BUMPS SANG 4 [07] (SYNTH WAVE [07], 109 hits) | Group 6, one wash per hit outside-in: 1, 6, 2, 5, 3, 4 | X 1 = 101+107, X 2 = 102+108 (Group 6 is column modulo) | 8 cues, Group 8, `outside_in`: 1, 8, 2, 7, 3, 6, 4, 5 |
| PRE INTRO BUMPS [01] (NORSK CABARET DEL1 [01], 10 hits) | Group 6, per half first, last, middle: 1, 3, 2 / 4, 6, 5 | same pairs | 8 cues, Group 8, `halves_first_last`: 1, 4, 2, 3 / 5, 8, 6, 7 |
| SWEET DREAMS BLACKOUT CLAP [07] (5 hits) | washes Width 4: (1+5), 3, (2+6), 4; strobes single 1, 3, 2, 4 | washes now even pairs (1+5), (3+7), (2+6), (4+8): kept. Strobe X 4 lights only dummy 306 | strobe line: `strobe-steps-width` (Width 6, X map 1, 2, 5, 6, as strobe-steps) |
| WASH 2 BUMP (no timecode) | Group 2 + Wings 6 on the gapped 12-column XY = left / right half | X 1 = 101, 103, 104, 105, 108; X 2 = 102, 107 | `wash-2-bump-halves`: Block 4 + Group 2, Wings 1 (Block semantics to be checked with cuelit after the apply) |

Width steps like Group (column modulo), the open question in `strobes.md`. Unchanged: KEYS BUMPS 2 [07] (A-B-A figure) and STROBE1 SHE BANGS [08] (one cue).

Dry runs 13:12 (v0.9.2): `bumps` (report 131206) 6 sequences, 23 copies and sets (4 new cues, 19 line sets), the four earlier bump sequences read as done; `recipes` (report 131208) 6 lines, 10 sets, 65 same, syntax checks for XWidth, X, XBlock ("None") and XWings all OK.

## Applied 13:16 and 13:21, checked with cuelit 13:21 (v0.9.2)
- `bumps apply` 13:16 (report 131657): 4 cue copies, 27 line sets, 0 failed, 0 mismatches, 0 failed cooks; INTRO BUMPS SANG 4 [07] and PRE INTRO BUMPS [01] have 8 cues; the four earlier bump sequences unchanged.
- `recipes apply` 13:21 (report 132103): 10 sets, 0 failed, 0 failed cooks. The 2 read-back "mismatches" are XWings 1 stored as None: onPC normalises one wing to no wings.
- `cuelit` 13:21 (report 132126), what each hit lights now:
  - INTRO BUMPS SANG 4 [07]: 101, 108, 102, 107, 103, 106, 104, 105 (outside-in, one wash per hit)
  - PRE INTRO BUMPS [01]: 101, 104, 102, 103 / 105, 108, 106, 107
  - SWEET DREAMS BLACKOUT CLAP [07]: washes (101+105), (103+107), (102+106), (104+108); strobes 301, 305, 304, 303 (no dark hit; 302 centre and dummy 306 not used, as in strobe-steps)
  - WASH 2 BUMP: 101–104 / 105–108. Verified: Block 4 + Group 2 gives halves.
- Each of the two applies is one undo (`WOT bumps stavanger`, `WOT recipes stavanger`).

## Later on 2026-12-03: blinder/plate bumps and new bumps
Blinder/plate step bumps follow Martin's rule (4 cues = one column per cue, 3 cues = one row per cue, no dark cue), and four new bumps were made from the rules (`new_bumps`): BLIND G3 (5121), COL STR G3 (5087), BLIND L/R (5122), COL STR L/R (5088). Details and read-backs: `show-check.md`.

## WASH 2 BUMP odd/even (2026-12-04, Martin)
Martin: hit 1 = 101 103 106 108, hit 2 = 102 104 105 107, so it differs from WASH LR BUMP. Rule `wash-2-bump-odd-even`: Group 2 + Wings 2, no Block (was Block 4 + Group 2 = halves). Applied 14:11 in `WOT_Stavanger_26-2` (4 sets, 0 failed); cuelit 14:12: cue 1 = 101 103 106 108, cue 2 = 102 104 105 107.

## Random bumps (2026-12-05, Martin)
Two random bumps each for PLATE and BLINDER, "like the other bumpers": 6 steps of 2 VDOs and 12 steps of 1. Made from the rules (`new_bumps`, `steps: {order: random, per_cue, seed, min_gap, next_gap}`) by `tools/recipes.py` and `WOT_Tools newbumps` (v0.21.0) in `WOT_Stavanger_26-6`. A fixed, seeded random order: every VDO plays once per cycle, the two columns of a press are at least 3 apart, and consecutive presses (wrapping) at least 2 apart for pairs and 3 for singles. Columns are PLATE LIN / BLINDER⍽LIN X order (401 405 409 402 406 410 403 407 411 404 408 412).

| Bump | Seq | Columns per cue |
| --- | --- | --- |
| COL STR RND6 | 5123 | 1+10, 4+7, 2+12, 6+9, 3+11, 5+8 |
| COL STR RND12 | 5124 | 12, 8, 5, 10, 4, 1, 11, 7, 2, 9, 6, 3 |
| BLIND RND6 | 5125 | 2+10, 5+12, 1+7, 3+9, 6+11, 4+8 |
| BLIND RND12 | 5126 | 12, 1, 7, 11, 8, 3, 6, 2, 5, 10, 4, 9 |

Applied 17:51 (report 175102): 4 sequences, 28 commands, 36 assigns, 12 appended lines, 96 sets, 0 failed, all lines at target. cuelit 17:52 (report 175205): every cue lights exactly its columns (parent and both parts), each VDO once per cycle; BLIND cues keep WARMWHITE on all 12. Like the other Next Cue bumps, the pointer is not reset by START_SONG (`venues/improvements.md` T10). Martin: assign to executors, save.
