# Rules engine dry run: `WOT_inventory_20261203_115613.json.gz`
Rules: `venues/stavanger/rules.yaml`. Offline (no onPC). 687 recipe lines in Default-pool sequences; skipped: 12 in STUNT-BUTTONS.

Unit counts (design → now): WASH 6 → 8, SPOT 6 → 6, STROBE 4 → 6, BLINDER 4 → 12, PLATE 40 → 12. Dummies count as units.

## wash-width: 24 lines
- Change: set {'XGroup': 4}
- Speed × 0.75 only for step-locked effects; listed so far: none (review the Preset/Speed columns below).

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUMP1 KEYS SANG 3 [07] | 1 | 1 | 1 | WASH SYM | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| BUMP1 KEYS SANG 3 [07] | 1 | 1 | 2 | WASH SYM | std | WHITE | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| BUMP1 KEYS SANG 3 [07] | 2 | 1 | 1 | WASH SYM | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| BUMP1 KEYS SANG 3 [07] | 2 | 1 | 2 | WASH SYM | std | WHITE | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| BUMP1 KEYS SANG 3 [07] | 3 | 1 | 1 | WASH SYM | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 3 | XGroup → 4 |
| BUMP1 KEYS SANG 3 [07] | 3 | 1 | 2 | WASH SYM | std | WHITE | 60.00 BPM | XGroup 3, XWings 2, X 3 | XGroup → 4 |
| BUMP2 SHE BANGS [08] | 1 | 1 | 1 | WASH GRID | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| BUMP2 SHE BANGS [08] | 2 | 1 | 2 | WASH GRID | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 3 | XGroup → 4 |
| BUMP2 SHE BANGS [08] | 3 | 1 | 2 | WASH GRID | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| CIRCLE1 LETS GET [08] | 1 | 1 | 1 | WASH SYM | phaser | Circle | 17.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| DIM1 LETS GET [08] | 1 | 1 | 1 | WASH SYM | phaser | Snap | 60.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| DIM2 FREESTYLA [08] | 1 | 1 | 1 | WASH XY | phaser | Snap | 60.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| FREAD VERSE 1 KNIPS [01] | 1 | 1 | 1 | WASH XY | phaser | Ramp Down | 110.00 BPM | XGroup 3, XWings 2 | XGroup → 4 |
| INTRO BUMP LETS GET [08] | 1 | 1 | 1 | WASH GRID | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| INTRO BUMP LETS GET [08] | 2 | 1 | 2 | WASH GRID | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 3 | XGroup → 4 |
| INTRO BUMP LETS GET [08] | 3 | 1 | 2 | WASH GRID | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| KEYS BUMPS 2 [07] | 1 | 1 | 1 | WASH LIN | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| KEYS BUMPS 2 [07] | 2 | 1 | 1 | WASH LIN | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| KEYS BUMPS 2 [07] | 3 | 1 | 1 | WASH LIN | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| STROBE1 SHE BANGS [08] | 1 | 1 | 2 | WASH GRID | std | Random 3 'RND FAST' | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| STROBE1 SHE BANGS [08] | 1 | 1 | 3 | WASH GRID | std | OPEN WIDE | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| WASH 4 BUMP | 1 | 2 | 1 | WASH XY | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 1 | XGroup → 4 |
| WASH 4 BUMP | 2 | 2 | 1 | WASH XY | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 2 | XGroup → 4 |
| WASH 4 BUMP | 3 | 2 | 1 | WASH XY | std | 100 | 60.00 BPM | XGroup 3, XWings 2, X 3 | XGroup → 4 |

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

## strobe-steps-width (check only): 4 lines
- same bumps written with XWidth 4 (SWEET DREAMS BLACKOUT CLAP); check what XWidth does before applying
- Change: set {'XWidth': 6}, X map {1: 1, 2: 2, 3: 5, 4: 6}

| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| SWEET DREAMS BLACKOUT CLAP [07] | 1 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 1 | check |
| SWEET DREAMS BLACKOUT CLAP [07] | 2 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 3 | check |
| SWEET DREAMS BLACKOUT CLAP [07] | 3 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 2 | check |
| SWEET DREAMS BLACKOUT CLAP [07] | 4 | 1 | 2 | STROBE GRID | std | 100 | 60.00 BPM | XWidth 4, X 4 | check |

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

## colour-by-role BLINDER: add `BLINDER .*` + Preset 4."AMBER" to 43 of 43 cue parts
- Parts that already have a line with that preset on these groups are left alone. Which group the new line uses is still open (the part's own BLINDER group, or BLINDER LIN).
- ALLSANG KLAPP SANG 2 [07] (1), B-DIM-FX (9), BLIND G4#2 (4), BLINDER FB (1), BLINDER RND (1), CLAP 1 [07] (4), CLAP CHASE FYF[01] (1), GUILTY FINALE [08] (2), KLAPP CHASE FREDAG (1), NORSK CABARET DEL1 [01] (3), NORSK CABARET DEL2 [01] (3), SNARE 1 [07] (1), SNARE BUMP2 [07] (1), SYNTH WAVE [07] (9), TRUMPET FULL BUMP (2)

## Not covered yet: MAtricks lines on roles whose count changed
Roles: WASH (6 → 8), STROBE (4 → 6), BLINDER (4 → 12), PLATE (40 → 12). Grouped by group and MAtricks; these need a rule or a look.

### WASH: 35 lines
| Group | MAtricks (without X) | Lines | X steps | Sequences |
| --- | --- | --- | --- | --- |
| WASH GRID | XGroup 6 | 12 | 1, 2, 3, 4, 5, 6 | INTRO BUMPS SANG 4 [07], PRE INTRO BUMPS [01] |
| WASH XY | XGroup 6 | 5 | – | CHORUS CRAZY [08], CRAZY TILT1 [08], SLOW INTRO PT [07], SWEET DREAMS CHASE FASTER [07], SWEET DREAMS CHASE [07] |
| WASH GRID | XWidth 4 | 4 | 1, 2, 3, 4 | SWEET DREAMS BLACKOUT CLAP [07] |
| WASH SYM | XGroup <6>, XWings <2> | 2 | – | W-DIM-FX, W-PT |
| WASH XY | XGroup 2, XWings 6 | 2 | 1, 2 | WASH 2 BUMP |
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

## Plan: 61 line changes from rules that aren't check-only
- wash-width: 24, strobe-steps: 25, strobe-thirds: 6, wash-xy-width: 6
