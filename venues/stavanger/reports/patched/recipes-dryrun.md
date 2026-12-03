# Rules engine dry run: `WOT_inventory_20261203_143854.json.gz`
Rules: `venues/stavanger/rules.yaml`. Offline (no onPC). 730 recipe lines in Default-pool sequences; skipped: 12 in STUNT-BUTTONS.

Unit counts (design → now): WASH 6 → 8, SPOT 6 → 6, STROBE 4 → 6, BLINDER 4 → 12, PLATE 40 → 12. Dummies count as units.

## wash-width: 0 lines
- Change: set {'XGroup': 4}
- Speed × 0.75 only for step-locked effects; listed so far: none (review the Preset/Speed columns below).

## stunt-matricks-range (manual)
- STUNT macros/buttons set XBLOCK/XWINGS/XGROUP 0-6; add 8 for washes

## strobe-steps: 0 lines
- single-strobe bumps (X = 1..4 on 4 strobes) step over the 4 outer strobes, left to right; 302 is left out
- Change: set {'XGroup': 6}, X map {1: 1, 2: 2, 3: 5, 4: 6}

## strobe-steps-width: 0 lines
- same bumps written with XWidth 4 (SWEET DREAMS BLACKOUT CLAP). cuelit 2026-12-03: Width steps like Group (column modulo); today X 4 lights only dummy 306
- Change: set {'XWidth': 6}, X map {1: 1, 2: 2, 3: 5, 4: 6}

## wash-2-bump-halves: 0 lines
- WASH 2 BUMP: X 1/2 = left/right half. Base: Group 2 + Wings 6 on the gapped 12-column XY gave halves; on the dense 8 it lights 5 vs 2 (cuelit). Halves = Block 4 (units / 2) + Group 2, one wing
- Change: set {'XBlock': 4, 'XWings': 1}

## blind-g4-2-block: 4 lines
- BLIND G4#2 (pressed by hand): base = outer pair, dark, inner pair, dark on 4 blinders. Block 3 (12 / 4) makes each design blinder 3 VDOs: outer 6, dark, inner 6, dark (Martin, 2026-12-03)
- Change: set {'XBlock': 3}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BLIND G4#2 | 1 | 1 | 1 | BLINDER SYM | std | 100 | 60.00 BPM | XGroup 4, XWings 2, XBlock 3, X 1 | none |
| BLIND G4#2 | 2 | 1 | 1 | BLINDER SYM | std | 100 | 60.00 BPM | XGroup 4, XWings 2, XBlock 3, X 3 | none |
| BLIND G4#2 | 3 | 1 | 1 | BLINDER SYM | std | 100 | 60.00 BPM | XGroup 4, XWings 2, XBlock 3, X 2 | none |
| BLIND G4#2 | 4 | 1 | 1 | BLINDER SYM | std | 100 | 60.00 BPM | XGroup 4, XWings 2, XBlock 3, X 4 | none |

## strobe-thirds: 0 lines
- XGroup 3 without wings: add Wings 2, so X=1 outer pair, X=2 floor pair, X=3 centre
- Change: set {'XWings': 2}

## strobe-dans-pa-bordet: 4 lines
- XGroup 6 on the old gapped XY (DANS PÅ BORDET INTRO); remap X once the gap check is done
- Change: set {'XGroup': 6}, X map {1: 1, 3: 3, 4: 6, 6: 6}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DANS PÅ BORDET INTRO | 1 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 1 | none |
| DANS PÅ BORDET INTRO | 2 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 3 | none |
| DANS PÅ BORDET INTRO | 4 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 4 | X → 6 |
| DANS PÅ BORDET INTRO | 5 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 1 | none |

## wash-xy-width: 0 lines
- WASH XY phasers with Width 12 matched the base show's 12-column gapped XY (one wave across). Dense XY: Width = unit count
- Change: set {'XWidth': 8}

## spot-xy-width (check only): 4 lines
- 4 SPOT XY lines with Width 12 were half a wave in the base show too (dense grid): decide separately

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| CHORUS CRAZY [08] | 1 | 1 | 3 | SPOT XY | phaser | Sine | 60.00 BPM | XWidth 12, XShuffle 543 | check |
| DIM1 CRAZY [08] | 1 | 1 | 1 | SPOT XY | phaser | Sine | 60.00 BPM | XWidth 12, XShuffle 543 | check |
| DIM2 FAST SHE BANGS [08] | 1 | 1 | 1 | SPOT XY | phaser | Snap | 60.00 BPM | XWidth 12 | check |
| FREADG CHORUS#2 | 1 | 1 | 2 | SPOT XY | phaser | Flyout | 60.00 BPM | XWidth 12 | check |

## plate-xy-rows: 9 lines
- Base: 40 plates in one row; Group 4 + Wings 2 (COL STR G4) and Group 3 + shuffle (KEY BUMPS [07]) lit an even quarter/third spread across the width per press. PLATE XY is now 4 columns x 3 rows, so columns split unevenly (X 3/4 dark, or 6/3/3). Rows split evenly: YGroup 3, the step moves from X to Y (row 1 LX, row 2 riser, row 3 floor; 4 VDOs per press, symmetric). Recommended 2026-12-03
- Change: set {'YGroup': 3, 'XGroup': 'None', 'XWings': 'None', 'XShuffle': 'None'}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| COL STR G4 | 1 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 1 | YGroup → 3, XGroup → None, XWings → None, Y → 1, X → None |
| COL STR G4 | 2 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 2 | YGroup → 3, XGroup → None, XWings → None, Y → 2, X → None |
| COL STR G4 | 3 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 3 | YGroup → 3, XGroup → None, XWings → None, Y → 3, X → None |
| COL STR G4 | 4 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 2 | YGroup → 3, XGroup → None, XWings → None, Y → 2, X → None |
| KEY BUMPS [07] | 1 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 1, XShuffle 354 | YGroup → 3, XGroup → None, XShuffle → None, Y → 1, X → None |
| KEY BUMPS [07] | 2 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 2, XShuffle 354 | YGroup → 3, XGroup → None, XShuffle → None, Y → 2, X → None |
| KEY BUMPS [07] | 3 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 1, XShuffle 354 | YGroup → 3, XGroup → None, XShuffle → None, Y → 1, X → None |
| KEY BUMPS [07] | 4 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 2, XShuffle 354 | YGroup → 3, XGroup → None, XShuffle → None, Y → 2, X → None |
| KEY BUMPS [07] | 5 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 3, XShuffle 354 | YGroup → 3, XGroup → None, XShuffle → None, Y → 3, X → None |

## plate-g4b-cols: 2 lines
- PLATE G4B#2 (2 presses, X 1 / X 4): Group 4 + Wings 2 on 4 columns leaves X 4 dark. Without wings, X 1 = left column, X 4 = right column: a quarter of the VDOs per press, mirrored pair. Recommended 2026-12-03
- Change: set {'XWings': 'None'}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| PLATE G4B#2 | 1 | 2 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 1 | XWings → None |
| PLATE G4B#2 | 2 | 2 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 4 | XWings → None |

## plate-xy-4x3 (check only): 1 lines
- Remaining PLATE XY Group 3/4 lines (S-PLATE-DIM-FX busking phaser): keep, a phaser has no dark step

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| S-PLATE-DIM-FX | 9 | 1 | 1 | PLATE XY | std | RND3 | 60.00 BPM | XGroup 4, XWings 2 | check |

## spot-sym-no-wings (check only): 1 lines
- SPOT SYM keeps dummy 206; a line without Wings steps over it (1/6 gap), e.g. INTRO SIN SANG 4 [07]

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INTRO SIN SANG 4 [07] | 1 | 1 | 1 | SPOT SYM | phaser | Sine | 60.00 BPM | XShuffle 3214 | check |

## phaser-scaling: 29 phasers on WASH, BLINDER, 0 to change
- Width keeps the design's units per step; step-locked shapes keep the design's step length (Measure x new/old steps); smooth shapes keep their cycle. Spots are the reference and stay.

| Sequence | Cue | Group | Shape | Kind | Group (Wings) | Steps | Measure | Speed | Change | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUILD CHASE 2 | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | 4.0 | 120 | keep |  |
| CHORUS CRAZY [08] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 7.5 | keep |  |
| CHORUS CRAZY [08] | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | 6.0 | 60 SONG | keep |  |
| CHORUS DANS [01] | 1 | WASH LIN | Ramp Up | step | 6 -> 8 | 6 -> 8 | 2.0 | 120 | keep |  |
| CIRCLE FAST SHE BANGS [08] | 1 | WASH SYM | Circle | smooth | 2 (W2) | 2 -> 2 | – | 22 | keep | Group 2 doesn't split 6 units evenly: width left as is |
| CIRCLE1 LETS GET [08] | 1 | WASH SYM | Circle | smooth | 3 -> 4 (W2) | 3 -> 4 | – | 17 | keep |  |
| CRAZY TILT1 [08] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 7.5 | keep |  |
| DANS PÅ BORDET BUILD | 1 | WASH XY | Ramp Down | step | per unit | 6 -> 8 | – | 120 | keep |  |
| DIM1 LETS GET [08] | 1 | WASH SYM | Snap | step | 3 -> 4 (W2) | 3 -> 4 | 2.0 | 60 SONG | keep |  |
| DIM2 FAST SHE BANGS [08] | 1 | WASH XY | Snap | step | per unit | 6 -> 8 | 2.0 | 60 SONG | keep |  |
| DIM2 FREESTYLA [08] | 1 | WASH XY | Snap | step | 3 -> 4 (W2) | 3 -> 4 | 2.0 | 60 SONG | keep |  |
| DIM3 SHE BANGS | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | – | 60 SONG | keep |  |
| FEM FINE SLOW SIN [01] DEL2 | 1 | WASH XY | Sine | smooth | 6 -> 8 | 6 -> 8 | 4.0 | 40 | keep |  |
| FREAD VERSE 1 KNIPS [01] | 1 | WASH XY | Ramp Down | step | 3 -> 4 (W2) | 3 -> 4 | 3.0 | 110 | keep |  |
| FREADG CHORUS#2 | 1 | WASH XY | Flyout | step | per unit | 6 -> 8 | 3.0 | 60 | keep |  |
| FREDAG INTRO [O1] | 1 | WASH XY | Sine | smooth | 5 | 5 -> 5 | 2.0 | 120 | keep | Group 5 doesn't split 6 units evenly: width left as is |
| FREESTYLA DIM1 [08] | 1 | WASH XY | Sine | smooth | 6 -> 8 | 6 -> 8 | 2.0 | 60 SONG | keep |  |
| INTRO DIM 2 SANG 2 [07] | 1 | WASH XY | Trapeze | step | 6 -> 8 | 6 -> 8 | 2.5 | 60 SONG | keep |  |
| INTRO DIM SANG 2 [07] | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | 2.0 | 60 SONG | keep |  |
| KLAPP CHASE FREDAG | 1 | BLINDER GRID | Ramp Down | step | 3 | 3 -> 3 | 3.0 | 104 | keep | Group 3 doesn't split 4 units evenly: width left as is |
| KLAPP CHASE FREDAG | 1 | WASH XY | Ramp Down | step | 3 -> 4 | 3 -> 4 | 3.0 | 104 | keep |  |
| SANG 2 CHORUS [07] | 1 | WASH XY | Flyout | step | 6 -> 8 (W2) | 3 -> 4 | 8.0 | 60 | keep |  |
| SANG 5 SIN [07] | 1 | WASH GRID | Sine | smooth | per unit | 6 -> 8 | 6.0 | 60 SONG | keep |  |
| SANG5 CHOURS [07] | 1 | WASH LIN | Relative Sine | smooth | per unit | 6 -> 8 | – | 7.5 | keep |  |
| SLOW INTRO PT [07] | 1 | WASH XY | Circle | smooth | 6 -> 8 | 6 -> 8 | – | 7.5 | keep |  |
| SWEET DREAMS CHASE FASTER [07] | 1 | WASH XY | Ramp Down | step | 6 -> 8 | 6 -> 8 | 2.0 | 60 SONG | keep |  |
| SWEET DREAMS CHASE FASTER [07] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 30 | keep |  |
| SWEET DREAMS CHASE [07] | 1 | WASH XY | Snap | step | 6 -> 8 | 6 -> 8 | 3.0 | 60 SONG | keep |  |
| SWEET DREAMS CHASE [07] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 12 | keep |  |

## bumps: rotating bump sequences, each role on its own step count
- Each hit plays the next cue (Go+ then Off, Restart Mode Next Cue). Steps per role = grid columns / XWings; cues = lcm(steps). New cues are copies of cue 1 with Group and X set per line.

### BUMP1 KEYS SANG 3 [07]: 4 → 4 cues (sequential; WASH SYM 4 steps)
| Cue | WASH SYM |
| --- | --- |
| 1 | X 1 |
| 2 | X 2 |
| 3 | X 3 |
| 4 | X 4 |

### WASH 4 BUMP: 4 → 4 cues (sequential; WASH XY 4 steps)
| Cue | WASH XY |
| --- | --- |
| 1 | X 1 |
| 2 | X 2 |
| 3 | X 3 |
| 4 | X 4 |

### BUMP2 SHE BANGS [08]: 12 → 12 cues (outer_centre; SPOT GRID 3 steps, WASH GRID 4 steps)
| Cue | SPOT GRID | WASH GRID |
| --- | --- | --- |
| 1 | X 1 | X 1 |
| 2 | X 3 | X 4 |
| 3 | X 2 | X 2 |
| 4 | X 1 | X 3 |
| 5 | X 3 | X 1 |
| 6 | X 2 | X 4 |
| 7 | X 1 | X 2 |
| 8 | X 3 | X 3 |
| 9 | X 2 | X 1 |
| 10 | X 1 | X 4 |
| 11 | X 3 | X 2 |
| 12 | X 2 | X 3 |

### INTRO BUMP LETS GET [08]: 12 → 12 cues (outer_centre; SPOT GRID 3 steps, WASH GRID 4 steps)
| Cue | SPOT GRID | WASH GRID |
| --- | --- | --- |
| 1 | X 1 | X 1 |
| 2 | X 3 | X 4 |
| 3 | X 2 | X 2 |
| 4 | X 1 | X 3 |
| 5 | X 3 | X 1 |
| 6 | X 2 | X 4 |
| 7 | X 1 | X 2 |
| 8 | X 3 | X 3 |
| 9 | X 2 | X 1 |
| 10 | X 1 | X 4 |
| 11 | X 3 | X 2 |
| 12 | X 2 | X 3 |

### INTRO BUMPS SANG 4 [07]: 8 → 8 cues (outside_in; WASH GRID 8 steps)
| Cue | WASH GRID |
| --- | --- |
| 1 | X 1 |
| 2 | X 8 |
| 3 | X 2 |
| 4 | X 7 |
| 5 | X 3 |
| 6 | X 6 |
| 7 | X 4 |
| 8 | X 5 |

### PRE INTRO BUMPS [01]: 8 → 8 cues (halves_first_last; WASH GRID 8 steps)
| Cue | WASH GRID |
| --- | --- |
| 1 | X 1 |
| 2 | X 4 |
| 3 | X 2 |
| 4 | X 3 |
| 5 | X 5 |
| 6 | X 8 |
| 7 | X 6 |
| 8 | X 7 |

## colour-by-role BLINDER: add `BLINDER .*` + Preset 4."WARMWHITE" to 34 of 43 cue parts
- Parts that already have a line with that preset on these groups are left alone. Which group the new line uses is still open (the part's own BLINDER group, or BLINDER LIN).
- ALLSANG KLAPP SANG 2 [07] (1), B-DIM-FX (9), BLIND G4#2 (4), BLINDER FB (1), BLINDER RND (1), CLAP 1 [07] (4), CLAP CHASE FYF[01] (1), GUILTY FINALE [08] (1), KLAPP CHASE FREDAG (1), NORSK CABARET DEL1 [01] (1), NORSK CABARET DEL2 [01] (2), SNARE 1 [07] (1), SNARE BUMP2 [07] (1), SYNTH WAVE [07] (5), TRUMPET FULL BUMP (1)
- Skipped 9 parts whose BLINDER lines only go to 0 (off cues): NORSK CABARET DEL1 [01] cue 13, NORSK CABARET DEL1 [01] cue 14.1, NORSK CABARET DEL2 [01] cue 25, SYNTH WAVE [07] cue 15.1, SYNTH WAVE [07] cue 27, SYNTH WAVE [07] cue 29, SYNTH WAVE [07] cue 31, GUILTY FINALE [08] cue 6, TRUMPET FULL BUMP cue 2
- New line per part: the part's own BLINDER group (one line per group, appended last).

## Not covered yet: MAtricks lines on roles whose count changed
Roles: WASH (6 → 8), STROBE (4 → 6), BLINDER (4 → 12), PLATE (40 → 12). Grouped by group and MAtricks; these need a rule or a look.

### WASH: 7 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| WASH GRID | XWidth 4 | 4 | 1, 2, 3, 4 | SWEET DREAMS BLACKOUT CLAP [07] |
| WASH SYM | XGroup <6>, XWings <2> | 2 | – | W-DIM-FX, W-PT |
| WASH XY | XGroup 4, XWings 2 | 1 | – | W-DIM-FX |

### STROBE: 4 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| STROBE XY | XGroup 3, XWings 2 | 2 | 1, 3 | CHORUS BUMPS DANS [01] |
| STROBE SYM | XGroup <6>, XWings <2> | 1 | – | S-BEAM-DIM-FX |
| STROBE XY | XGroup 4, XWings 2 | 1 | – | S-BEAM-DIM-FX |

### BLINDER: 5 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| BLINDER XY | XGroup 4 | 4 | 1, 2, 3, 4 | CLAP 1 [07] |
| BLINDER XY | XGroup 4, XWings 2 | 1 | – | B-DIM-FX |

### PLATE: 1 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| PLATE SYM | XGroup <6>, XWings <2> | 1 | – | S-PLATE-DIM-FX |

## Plan: 12 line changes from rules that aren't check-only
- strobe-dans-pa-bordet: 1, plate-xy-rows: 9, plate-g4b-cols: 2
