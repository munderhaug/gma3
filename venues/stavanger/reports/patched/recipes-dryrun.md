# Rules engine dry run: `WOT_inventory_20261203_115613.json.gz`
Rules: `venues/stavanger/rules.yaml`. Offline (no onPC). 687 recipe lines in Default-pool sequences; skipped: 12 in STUNT-BUTTONS.

Unit counts (design → now): WASH 6 → 8, SPOT 6 → 6, STROBE 4 → 6, BLINDER 4 → 12, PLATE 40 → 12. Dummies count as units.

## wash-width: 9 lines
- Change: set {'XGroup': 4}
- Speed × 0.75 only for step-locked effects; listed so far: none (review the Preset/Speed columns below).

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| CIRCLE1 LETS GET [08] | 1 | 1 | 1 | WASH SYM | phaser | Circle | 17.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| DIM1 LETS GET [08] | 1 | 1 | 1 | WASH SYM | phaser | Snap | 60.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| DIM2 FREESTYLA [08] | 1 | 1 | 1 | WASH XY | phaser | Snap | 60.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| FREAD VERSE 1 KNIPS [01] | 1 | 1 | 1 | WASH XY | phaser | Ramp Down | 110.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| KEYS BUMPS 2 [07] | 1 | 1 | 1 | WASH LIN | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| KEYS BUMPS 2 [07] | 2 | 1 | 1 | WASH LIN | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| KEYS BUMPS 2 [07] | 3 | 1 | 1 | WASH LIN | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| STROBE1 SHE BANGS [08] | 1 | 1 | 2 | WASH GRID | std | Random 3 'RND FAST' | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| STROBE1 SHE BANGS [08] | 1 | 1 | 3 | WASH GRID | std | OPEN WIDE | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |

## stunt-matricks-range (manual)
- STUNT macros/buttons set XBLOCK/XWINGS/XGROUP 0-6; add 8 for washes

## strobe-steps: 25 lines
- single-strobe bumps (X = 1..4 on 4 strobes) step over the 4 outer strobes, left to right; 302 is left out
- Change: set {'XGroup': 6}, X map {1: 1, 2: 2, 3: 5, 4: 6}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUMP VERSE1 FREDAG [01] | 1 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 1 | XGroup → 6 |
| BUMP VERSE1 FREDAG [01] | 2 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 2 | XGroup → 6 |
| BUMP VERSE1 FREDAG [01] | 3 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 3 | XGroup → 6, X → 5 |
| BUMP VERSE1 FREDAG [01] | 3 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 4 | XGroup → 6, X → 6 |
| BUMP1 FREESTYLA [01] | 1 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 1 | XGroup → 6 |
| BUMP1 FREESTYLA [01] | 2 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 3 | XGroup → 6, X → 5 |
| BUMP1 FREESTYLA [01] | 3 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 2 | XGroup → 6 |
| BUMP1 FREESTYLA [01] | 4 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 4 | XGroup → 6, X → 6 |
| KEYS BUMP 2 GUILTY GO | 1 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 5, X 1 | XGroup → 6 |
| KEYS BUMP 2 GUILTY GO | 2 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 5, X 2 | XGroup → 6 |
| KEYS BUMP 2 GUILTY GO | 3 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 5, X 3 | XGroup → 6, X → 5 |
| KEYS BUMP 2 GUILTY GO | 4 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 5, X 4 | XGroup → 6, X → 6 |
| KEYS BUMP 2 GUILTY GO | 5 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 5, X 1 | XGroup → 6 |
| MYSTISK INTRO BUMP [07] | 1 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 1 | XGroup → 6 |
| MYSTISK INTRO BUMP [07] | 2 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 4 | XGroup → 6, X → 6 |
| MYSTISK INTRO BUMP [07] | 3 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 2 | XGroup → 6 |
| MYSTISK INTRO BUMP [07] | 4 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 3 | XGroup → 6, X → 5 |
| STROBE G4 | 1 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 4, X 1 | XGroup → 6 |
| STROBE G4 | 2 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 4, X 3 | XGroup → 6, X → 5 |
| STROBE G4 | 3 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 4, X 2 | XGroup → 6 |
| STROBE G4 | 4 | 1 | 1 | STROBE LIN | std | 100 | 60.00 BPM | XGroup 4, X 4 | XGroup → 6, X → 6 |
| SYNTH BUMP SWEET [07] | 1 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 1 | XGroup → 6 |
| SYNTH BUMP SWEET [07] | 2 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 4 | XGroup → 6, X → 6 |
| SYNTH BUMP SWEET [07] | 3 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 2 | XGroup → 6 |
| SYNTH BUMP SWEET [07] | 4 | 1 | 1 | STROBE GRID | std | 100 | 60.00 BPM | XGroup 4, X 3 | XGroup → 6, X → 5 |

## strobe-steps-width: 4 lines
- same bumps written with XWidth 4 (SWEET DREAMS BLACKOUT CLAP). cuelit 2026-12-03: Width steps like Group (column modulo); today X 4 lights only dummy 306
- Change: set {'XWidth': 6}, X map {1: 1, 2: 2, 3: 5, 4: 6}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| SWEET DREAMS BLACKOUT CLAP [07] | 1 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 1 | XWidth → 6 |
| SWEET DREAMS BLACKOUT CLAP [07] | 2 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 3 | XWidth → 6, X → 5 |
| SWEET DREAMS BLACKOUT CLAP [07] | 3 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 2 | XWidth → 6 |
| SWEET DREAMS BLACKOUT CLAP [07] | 4 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 4 | XWidth → 6, X → 6 |

## wash-2-bump-halves: 2 lines
- WASH 2 BUMP: X 1/2 = left/right half. Base: Group 2 + Wings 6 on the gapped 12-column XY gave halves; on the dense 8 it lights 5 vs 2 (cuelit). Halves = Block 4 (units / 2) + Group 2, one wing
- Change: set {'XBlock': 4, 'XWings': 1}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| WASH 2 BUMP | 1 | 2 | 1 | WASH XY | std | 100 | 60.00 BPM | XGroup 2, XWings 6, X 1 | XBlock → 4, XWings → 1 |
| WASH 2 BUMP | 2 | 2 | 1 | WASH XY | std | 100 | 60.00 BPM | XGroup 2, XWings 6, X 2 | XBlock → 4, XWings → 1 |

## strobe-thirds: 6 lines
- XGroup 3 without wings: add Wings 2, so X=1 outer pair, X=2 floor pair, X=3 centre
- Change: set {'XWings': 2}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| KEYS 3 SYNTH WAVE GO | 1 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 3, X 1 | XWings → 2 |
| KEYS 3 SYNTH WAVE GO | 2 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 3, X 2 | XWings → 2 |
| KEYS 3 SYNTH WAVE GO | 3 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 3, X 3 | XWings → 2 |
| PERC1 [07] | 1 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 3, X 2, XShuffle 231 | XWings → 2 |
| PERC1 [07] | 2 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 3, X 3, XShuffle 231 | XWings → 2 |
| PERC1 [07] | 3 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 3, X 1, XShuffle 231 | XWings → 2 |

## strobe-dans-pa-bordet (check only): 4 lines
- XGroup 6 on the old gapped XY (DANS PÅ BORDET INTRO); remap X once the gap check is done

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DANS PÅ BORDET INTRO | 1 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 1 | check |
| DANS PÅ BORDET INTRO | 2 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 3 | check |
| DANS PÅ BORDET INTRO | 4 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 4 | check |
| DANS PÅ BORDET INTRO | 5 | 1 | 1 | STROBE XY | std | 100 | 60.00 BPM | XGroup 6, X 1 | check |

## wash-xy-width: 6 lines
- WASH XY phasers with Width 12 matched the base show's 12-column gapped XY (one wave across). Dense XY: Width = unit count
- Change: set {'XWidth': 8}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUILD CHASE 2 | 1 | 1 | 1 | WASH XY | phaser | Sine | 120.00 BPM | XWidth 12, XShuffle 915 | XWidth → 8 |
| CHORUS CRAZY [08] | 1 | 1 | 4 | WASH XY | phaser | Sine | 60.00 BPM | XWidth 12, XShuffle 543 | XWidth → 8 |
| DANS PÅ BORDET BUILD | 1 | 1 | 1 | WASH XY | phaser | Ramp Down | 120.00 BPM | XWidth 12, XShuffle 32 | XWidth → 8 |
| DIM2 FAST SHE BANGS [08] | 1 | 1 | 2 | WASH XY | phaser | Snap | 60.00 BPM | XWidth 12 | XWidth → 8 |
| FREADG CHORUS#2 | 1 | 1 | 1 | WASH XY | phaser | Flyout | 60.00 BPM | XWidth 12 | XWidth → 8 |
| FREESTYLA DIM1 [08] | 1 | 1 | 1 | WASH XY | phaser | Sine | 60.00 BPM | XGroup 6, XWidth 12 | XWidth → 8 |

## spot-xy-width (check only): 4 lines
- 4 SPOT XY lines with Width 12 were half a wave in the base show too (dense grid): decide separately

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| CHORUS CRAZY [08] | 1 | 1 | 3 | SPOT XY | phaser | Sine | 60.00 BPM | XWidth 12, XShuffle 543 | check |
| DIM1 CRAZY [08] | 1 | 1 | 1 | SPOT XY | phaser | Sine | 60.00 BPM | XWidth 12, XShuffle 543 | check |
| DIM2 FAST SHE BANGS [08] | 1 | 1 | 1 | SPOT XY | phaser | Snap | 60.00 BPM | XWidth 12 | check |
| FREADG CHORUS#2 | 1 | 1 | 2 | SPOT XY | phaser | Flyout | 60.00 BPM | XWidth 12 | check |

## plate-xy-4x3 (check only): 12 lines
- PLATE XY is 4 columns x 3 rows (X steps light a column of 3). Group 4 + Wings 2 leaves X 3/4 dark; Group 3 lights columns 1 + 4 together

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| COL STR G4 | 1 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 1 | check |
| COL STR G4 | 2 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 2 | check |
| COL STR G4 | 3 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 3 | check |
| COL STR G4 | 4 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 2 | check |
| KEY BUMPS [07] | 1 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 1, XShuffle 354 | check |
| KEY BUMPS [07] | 2 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 2, XShuffle 354 | check |
| KEY BUMPS [07] | 3 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 1, XShuffle 354 | check |
| KEY BUMPS [07] | 4 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 2, XShuffle 354 | check |
| KEY BUMPS [07] | 5 | 1 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 3, X 3, XShuffle 354 | check |
| PLATE G4B#2 | 1 | 2 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 1 | check |
| PLATE G4B#2 | 2 | 2 | 1 | PLATE XY | std | 100 | 60.00 BPM | XGroup 4, XWings 2, X 4 | check |
| S-PLATE-DIM-FX | 9 | 1 | 1 | PLATE XY | std | RND3 | 60.00 BPM | XGroup 4, XWings 2 | check |

## spot-sym-no-wings (check only): 1 lines
- SPOT SYM keeps dummy 206; a line without Wings steps over it (1/6 gap), e.g. INTRO SIN SANG 4 [07]

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INTRO SIN SANG 4 [07] | 1 | 1 | 1 | SPOT SYM | phaser | Sine | 60.00 BPM | XShuffle 3214 | check |

## phaser-scaling: 29 phasers on WASH, BLINDER, 19 to change
- Width keeps the design's units per step; step-locked shapes keep the design's step length (Measure x new/old steps); smooth shapes keep their cycle. Spots are the reference and stay.

| Sequence | Cue | Group | Shape | Kind | Group (Wings) | Steps | Measure | Speed | Change | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUILD CHASE 2 | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | 4.0 | 120 | keep |  |
| CHORUS CRAZY [08] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 7.5 | XGroup -> 8 |  |
| CHORUS CRAZY [08] | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | 6.0 | 60 SONG | keep |  |
| CHORUS DANS [01] | 1 | WASH LIN | Ramp Up | step | 6 -> 8 | 6 -> 8 | 2.0 | 120 | XGroup -> 8, Measure -> 2.6667 |  |
| CIRCLE FAST SHE BANGS [08] | 1 | WASH SYM | Circle | smooth | 2 (W2) | 2 -> 2 | – | 22 | keep | Group 2 doesn't split 6 units evenly: width left as is |
| CIRCLE1 LETS GET [08] | 1 | WASH SYM | Circle | smooth | 3 -> 4 (W2) | 3 -> 4 | – | 17 | keep | Group 3 -> 4 by an earlier rule |
| CRAZY TILT1 [08] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 7.5 | XGroup -> 8 |  |
| DANS PÅ BORDET BUILD | 1 | WASH XY | Ramp Down | step | per unit | 6 -> 8 | – | 120 | SpeedX -> 90 |  |
| DIM1 LETS GET [08] | 1 | WASH SYM | Snap | step | 3 -> 4 (W2) | 3 -> 4 | 2.0 | 60 SONG | Measure -> 2.6667 | Group 3 -> 4 by an earlier rule |
| DIM2 FAST SHE BANGS [08] | 1 | WASH XY | Snap | step | per unit | 6 -> 8 | 2.0 | 60 SONG | Measure -> 2.6667 |  |
| DIM2 FREESTYLA [08] | 1 | WASH XY | Snap | step | 3 -> 4 (W2) | 3 -> 4 | 2.0 | 60 SONG | Measure -> 2.6667 | Group 3 -> 4 by an earlier rule |
| DIM3 SHE BANGS | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | – | 60 SONG | keep |  |
| FEM FINE SLOW SIN [01] DEL2 | 1 | WASH XY | Sine | smooth | 6 -> 8 | 6 -> 8 | 4.0 | 40 | XGroup -> 8 |  |
| FREAD VERSE 1 KNIPS [01] | 1 | WASH XY | Ramp Down | step | 3 -> 4 (W2) | 3 -> 4 | 3.0 | 110 | Measure -> 4 | Group 3 -> 4 by an earlier rule |
| FREADG CHORUS#2 | 1 | WASH XY | Flyout | step | per unit | 6 -> 8 | 3.0 | 60 | Measure -> 4 |  |
| FREDAG INTRO [O1] | 1 | WASH XY | Sine | smooth | 5 | 5 -> 5 | 2.0 | 120 | keep | Group 5 doesn't split 6 units evenly: width left as is |
| FREESTYLA DIM1 [08] | 1 | WASH XY | Sine | smooth | 6 -> 8 | 6 -> 8 | 2.0 | 60 SONG | XGroup -> 8 |  |
| INTRO DIM 2 SANG 2 [07] | 1 | WASH XY | Trapeze | step | 6 -> 8 | 6 -> 8 | 2.5 | 60 SONG | XGroup -> 8, Measure -> 3.3333 |  |
| INTRO DIM SANG 2 [07] | 1 | WASH XY | Sine | smooth | per unit | 6 -> 8 | 2.0 | 60 SONG | keep |  |
| KLAPP CHASE FREDAG | 1 | BLINDER GRID | Ramp Down | step | 3 | 3 -> 3 | 3.0 | 104 | keep | Group 3 doesn't split 4 units evenly: width left as is |
| KLAPP CHASE FREDAG | 1 | WASH XY | Ramp Down | step | 3 -> 4 | 3 -> 4 | 3.0 | 104 | XGroup -> 4, Measure -> 4 |  |
| SANG 2 CHORUS [07] | 1 | WASH XY | Flyout | step | 6 -> 8 (W2) | 3 -> 4 | 8.0 | 60 | XGroup -> 8, Measure -> 10.6667 |  |
| SANG 5 SIN [07] | 1 | WASH GRID | Sine | smooth | per unit | 6 -> 8 | 6.0 | 60 SONG | keep |  |
| SANG5 CHOURS [07] | 1 | WASH LIN | Relative Sine | smooth | per unit | 6 -> 8 | – | 7.5 | keep |  |
| SLOW INTRO PT [07] | 1 | WASH XY | Circle | smooth | 6 -> 8 | 6 -> 8 | – | 7.5 | XGroup -> 8 |  |
| SWEET DREAMS CHASE FASTER [07] | 1 | WASH XY | Ramp Down | step | 6 -> 8 | 6 -> 8 | 2.0 | 60 SONG | XGroup -> 8, Measure -> 2.6667 |  |
| SWEET DREAMS CHASE FASTER [07] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 30 | XGroup -> 8 |  |
| SWEET DREAMS CHASE [07] | 1 | WASH XY | Snap | step | 6 -> 8 | 6 -> 8 | 3.0 | 60 SONG | XGroup -> 8, Measure -> 4 |  |
| SWEET DREAMS CHASE [07] | 1 | WASH XY | Relative Sine | smooth | 6 -> 8 | 6 -> 8 | – | 12 | XGroup -> 8 |  |

## bumps: rotating bump sequences, each role on its own step count
- Each hit plays the next cue (Go+ then Off, Restart Mode Next Cue). Steps per role = grid columns / XWings; cues = lcm(steps). New cues are copies of cue 1 with Group and X set per line.

### BUMP1 KEYS SANG 3 [07]: 3 → 4 cues (sequential; WASH SYM 4 steps)
| Cue | WASH SYM |
| --- | --- |
| 1 | X 1 |
| 2 | X 2 |
| 3 | X 3 |
| 4 | X 4 new |

### WASH 4 BUMP: 3 → 4 cues (sequential; WASH XY 4 steps)
| Cue | WASH XY |
| --- | --- |
| 1 | X 1 |
| 2 | X 2 |
| 3 | X 3 |
| 4 | X 4 new |

### BUMP2 SHE BANGS [08]: 3 → 12 cues (outer_centre; SPOT GRID 3 steps, WASH GRID 4 steps)
| Cue | SPOT GRID | WASH GRID |
| --- | --- | --- |
| 1 | X 1 | X 1 |
| 2 | X 3 | X 4 (was 3) |
| 3 | X 2 | X 2 |
| 4 | X 1 new | X 3 new |
| 5 | X 3 new | X 1 new |
| 6 | X 2 new | X 4 new |
| 7 | X 1 new | X 2 new |
| 8 | X 3 new | X 3 new |
| 9 | X 2 new | X 1 new |
| 10 | X 1 new | X 4 new |
| 11 | X 3 new | X 2 new |
| 12 | X 2 new | X 3 new |

### INTRO BUMP LETS GET [08]: 3 → 12 cues (outer_centre; SPOT GRID 3 steps, WASH GRID 4 steps)
| Cue | SPOT GRID | WASH GRID |
| --- | --- | --- |
| 1 | X 1 | X 1 |
| 2 | X 3 | X 4 (was 3) |
| 3 | X 2 | X 2 |
| 4 | X 1 new | X 3 new |
| 5 | X 3 new | X 1 new |
| 6 | X 2 new | X 4 new |
| 7 | X 1 new | X 2 new |
| 8 | X 3 new | X 3 new |
| 9 | X 2 new | X 1 new |
| 10 | X 1 new | X 4 new |
| 11 | X 3 new | X 2 new |
| 12 | X 2 new | X 3 new |

### INTRO BUMPS SANG 4 [07]: 6 → 8 cues (outside_in; WASH GRID 8 steps)
| Cue | WASH GRID |
| --- | --- |
| 1 | X 1 |
| 2 | X 8 (was 6) |
| 3 | X 2 |
| 4 | X 7 (was 5) |
| 5 | X 3 |
| 6 | X 6 (was 4) |
| 7 | X 4 new |
| 8 | X 5 new |

### PRE INTRO BUMPS [01]: 6 → 8 cues (halves_first_last; WASH GRID 8 steps)
| Cue | WASH GRID |
| --- | --- |
| 1 | X 1 |
| 2 | X 4 (was 3) |
| 3 | X 2 |
| 4 | X 3 (was 4) |
| 5 | X 5 (was 6) |
| 6 | X 8 (was 5) |
| 7 | X 6 new |
| 8 | X 7 new |

## colour-by-role BLINDER: add `BLINDER .*` + Preset 4."AMBER" to 43 of 43 cue parts
- Parts that already have a line with that preset on these groups are left alone. Which group the new line uses is still open (the part's own BLINDER group, or BLINDER LIN).
- ALLSANG KLAPP SANG 2 [07] (1), B-DIM-FX (9), BLIND G4#2 (4), BLINDER FB (1), BLINDER RND (1), CLAP 1 [07] (4), CLAP CHASE FYF[01] (1), GUILTY FINALE [08] (2), KLAPP CHASE FREDAG (1), NORSK CABARET DEL1 [01] (3), NORSK CABARET DEL2 [01] (3), SNARE 1 [07] (1), SNARE BUMP2 [07] (1), SYNTH WAVE [07] (9), TRUMPET FULL BUMP (2)

## Not covered yet: MAtricks lines on roles whose count changed
Roles: WASH (6 → 8), STROBE (4 → 6), BLINDER (4 → 12), PLATE (40 → 12). Grouped by group and MAtricks; these need a rule or a look.

### WASH: 21 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| WASH XY | XGroup 6 | 5 | – | CHORUS CRAZY [08], CRAZY TILT1 [08], SLOW INTRO PT [07], SWEET DREAMS CHASE FASTER [07], SWEET DREAMS CHASE [07] |
| WASH GRID | XWidth 4 | 4 | 1, 2, 3, 4 | SWEET DREAMS BLACKOUT CLAP [07] |
| WASH SYM | XGroup <6>, XWings <2> | 2 | – | W-DIM-FX, W-PT |
| WASH LIN | XGroup 6, XShuffle 468 | 1 | – | CHORUS DANS [01] |
| WASH SYM | XGroup 2, XWings 2 | 1 | – | CIRCLE FAST SHE BANGS [08] |
| WASH XY | XGroup 3 | 1 | – | KLAPP CHASE FREDAG |
| WASH XY | XGroup 4, XWings 2 | 1 | – | W-DIM-FX |
| WASH XY | XGroup 5, XShuffle 915 | 1 | – | FREDAG INTRO [O1] |
| WASH XY | XGroup 6, XShuffle 32 | 1 | – | SWEET DREAMS CHASE [07] |
| WASH XY | XGroup 6, XShuffle 324 | 1 | – | SWEET DREAMS CHASE FASTER [07] |
| WASH XY | XGroup 6, XShuffle 635 | 1 | – | FEM FINE SLOW SIN [01] DEL2 |
| WASH XY | XGroup 6, XShuffle 897 | 1 | – | INTRO DIM 2 SANG 2 [07] |
| WASH XY | XGroup 6, XWings 2 | 1 | – | SANG 2 CHORUS [07] |

### STROBE: 4 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| STROBE XY | XGroup 3, XWings 2 | 2 | 1, 3 | CHORUS BUMPS DANS [01] |
| STROBE SYM | XGroup <6>, XWings <2> | 1 | – | S-BEAM-DIM-FX |
| STROBE XY | XGroup 4, XWings 2 | 1 | – | S-BEAM-DIM-FX |

### BLINDER: 10 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| BLINDER SYM | XGroup 4, XWings 2 | 4 | 1, 2, 3, 4 | BLIND G4#2 |
| BLINDER XY | XGroup 4 | 4 | 1, 2, 3, 4 | CLAP 1 [07] |
| BLINDER GRID | XGroup 3 | 1 | – | KLAPP CHASE FREDAG |
| BLINDER XY | XGroup 4, XWings 2 | 1 | – | B-DIM-FX |

### PLATE: 1 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| PLATE SYM | XGroup <6>, XWings <2> | 1 | – | S-PLATE-DIM-FX |

## Plan: 71 line changes from rules that aren't check-only
- wash-width: 9, strobe-steps: 25, strobe-steps-width: 4, wash-2-bump-halves: 2, strobe-thirds: 6, wash-xy-width: 6, phaser-scaling: 19
