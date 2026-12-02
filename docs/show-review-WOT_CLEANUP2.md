# Show review – WOT_CLEANUP2.show

This review was decoded from the show file on 2026-12-02 with `tools/showfile/gma3show.py`. Fixture types and group contents marked *inferred* come from the file's structure, so confirm them in onPC.

## Summary
- **Programming style:** the show is recipe-based. There are 683 recipe lines in the Default data pool that reference role groups and named presets.
- **What the recipes cover:** they drive about half the cues in the four current song blocks, 100 of the 114 timecode FX sequences, and the busking stacks.
- **Stored values:** about 24 song cues hold values directly, as do several small sequences and the two older song blocks. These are listed in Appendix B.
- **Data pools:** Default, STUNT, OFF PROTECT, IMPORT, STUNT-BUTTONS (357 small command sequences for busking), Preview.

## Patch
| Role | FIDs | Type (inferred) | Qty | Footprint |
| --- | --- | --- | --- | --- |
| WASH | 101–106 | Robe Robin Spiider, Mode 3 | 6 | 25 ch |
| SPOT | 201–206 | Robe Robin MegaPointe, w/gobos Mode 2 | 6 | 32 ch |
| STROBE | 301–304 | Martin Atomic 3000 LED (Beam Strb + Beam Plate) | 4 | 14 ch |
| BLINDER | 401–404 | 1-channel dimmer | 4 | 1 ch |
| FX | 501–502, 511–512, 551–552 | Haze, fog, fans | 6 | 1–3 ch |
| LEDPAR / PLATE | 701–740 | XLED | 40 | 4–7 ch |

- **Empty or unused:** the FRONT folders and 601-BEAM hold no patched units. 9999-MISC holds unpatched templates.
- **Fixture type library:** about 40 types from earlier tours, worth cleaning up.

## Groups (65 in Default)
- **What the populated groups contain (inferred):**
  - WASH: the 6 washes
  - SPOT: the spots. The selection count is 7, which may include a dummy or gap.
  - STROBE: the Atomic Beam Strb parts
  - BLINDER: the 4 blinders
  - PLATE / ALL LEDPAR / LEDPAR STAGE / LEDPAR SAT: the 40 XLEDs
  - COLOR 1 and row1: washes + XLEDs
  - COLOR 2 and row2: the spots
- **Empty:** every BEAM group, FRONT LX/SIDE/SAT/CAT, STROBE/BLINDER/PLATE LX & FLOOR, WASH FLOOR, PLATE RIGHT, BLINDER RIGHT, row3–5.
- **Stale:** SPOT LX and SPOT FLOOR hold the same 4 spots.
- **Not grouped:** the Atomics' Beam Plate parts.

## Recipe lines by role
| Role | Groups | Lines |
| --- | --- | --- |
| WASH | LIN 136, XY 40, GRID 25, SYM 14, LEFT/RIGHT 2 | 217 |
| SPOT | LIN 111, XY 29, SYM 18, GRID 15 | 173 |
| STROBE | LIN 33, XY 25, GRID 21, LEFT/RIGHT 10, SYM 4 | 93 |
| Colour stacks | COLOR 1/2, row1–3, plus preset-only colour lines | 116 |
| BLINDER | LIN 19, XY 15, SYM 7, GRID 2 | 43 |
| PLATE | XY 21, LIN 4, SYM 3, GRID 1 | 29 |
| BEAM | XY 5, LIN 3, SYM 3, GRID 1 (groups empty) | 12 |

**Wash effects by group:**
- **WASH XY:** most wash phasers (Sine, Relative Sine, Snap, Flyout, Ramp Down, Circle, Trapeze) in about 20 song FX sequences, plus WASH 2/4 BUMP, WASH SWEEP and the W-DIM-FX spreads (LEFT TO RIGHT, MID TO OUT, OUT TO MID, RIGHT TO LEFT, RND1/3).
- **WASH SYM:** circles (CIRCLE1 LETS GET, CIRCLE FAST SHE BANGS), SYM/USYM CIRCLE in W-DIM-FX, and W-PT (STUNT_WASH_PT_FX).
- **WASH GRID:** 2D bumps (PRE INTRO BUMPS, INTRO BUMPS SANG 4, BUMP2 SHE BANGS…).
- **WASH LIN:** static looks, dimmer levels and positions.

## Sequences (214 in Default)
- **Song blocks with timecode,** run by the song macros:
  - NORSK CABARET DEL1 [01]: 33 named cues, 38 recipe lines
  - NORSK CABARET DEL2 [01]: 24 cues, 21 lines
  - SYNTH WAVE [07]: 42 cues, 77 lines
  - GUILTY FINALE [08]: 43 cues, 44 lines
- **Older blocks without recipe lines:** SYNTH WAVE (53 cues) and GUILTY FINALE (49 cues).
- **Timecode FX:** 114 short bump, strobe and chase sequences. 100 of them use 1–6 recipe or phaser recipe lines.
- **Busking:**
  - W-/S-/B-DIM-FX, BEAM FX, S-PLATE-DIM-FX, S-BEAM-DIM-FX
  - WASH/SPOT POSITION, SPOT-GOBO
  - SWEEP, G2/G4, RND
  - COLORSTACKROW1–6
  - WASH/SPOT STUNT PT BLOCKS/WINGS/GROUPS
- **Cues with stored values:** see Appendix B.

## Presets
- **Preset pools:**
  - **Dimmer:** 0–100 in steps of 10
  - **Position:** STAGE/BLIND families: II, FAN OUT/IN, <>, ><, X1/X2, X SPREAD, FAN OUT SPREAD, <STAGE/STAGE>, CENTER, EDGE, SATELITT SENTER
  - **Gobo:** OPEN, <1>–<6>, rotations
  - **Color:** 17 colours plus FX_LOW/FX_HIGH
  - **Beam:** SHUTTER SLOW/MED/FAST/OPEN, PRISME, eye candy
  - **Focus:** OPEN/GOBO NARROW/NORMAL/WIDE
  - **Other:** STOMP
- **Phaser preset recipes:** dim, movement and colour families, each stored as XGroup 1, 2, 3, 4, 6, 8, 10, 12 and 16 variants (about 250 presets).
- **All 1 / All 2 (21/22):** STUNT PT FX, and STUNT DIM/COLOR/ZOOM FX switched by tag macros (`Assign Shape … If Tag "STUNT DIM FX"`).

## MAtricks, macros, plugins, timecode
- **MAtricks pool:** X=0-360, X=360-0, STUNT PT/BUMP/FX, USYM CIRCLE, SYM CIRCLE, LEFT TO RIGHT, RIGHT TO LEFT, MIDT TO OUT, OUT TO MID, RND1–5.
- **Macros (124):**
  - **Song system:** `MATools_song`, timecode slots, appearances.
  - **STUNT:** controls, including `Set DataPool "STUNT" MAtricks "WASH STUNT PT" Property XBLOCK/XWINGS/XGROUP 0–6`.
  - **Colour copies:** FX_LOW/FX_HIGH (`Copy … Preset 4."RED" At Preset 4."FX_LOW"`).
  - **Lua:** DMX invert pan/tilt.
  - **Addressing:** macros use names and are rig-agnostic, except the STUNT 0–6 values.
- **Plugins:** Myelin Live Sync (two versions).
- **Timecode:** one show per song block, triggering sequences by name.
- **Layouts:** ALL, WASH, SPOT, PLATE, STROBE, BLINDER.
- **Show history:** earlier venue swaps were done with Clone and MVR (preclone, PREMVR/postmvr, WOTPRESWAP/WOTSWAP).

## Appendix A – Groups (Default pool) and recipe-line usage

`empty?` is a heuristic from the file and needs confirming in onPC.

| Group | Recipe lines | Empty? |
| --- | --- | --- |
| WASH LIN | 136 |  |
| WASH GRID | 25 |  |
| SPOT LIN | 111 |  |
| SPOT GRID | 15 |  |
| BEAM LIN | 3 | yes |
| BEAM GRID | 1 | yes |
| PLATE LIN | 4 |  |
| PLATE GRID | 1 |  |
| STROBE LIN | 33 |  |
| STROBE GRID | 21 |  |
| BLINDER LIN | 19 |  |
| BLINDER GRID | 2 |  |
| ALL LEDPAR | 0 |  |
| FRONT LX | 0 | yes |
| FRONT SIDE | 0 | yes |
| HAZE | 0 |  |
| WASH XY | 40 |  |
| WASH SYM | 14 |  |
| SPOT XY | 29 |  |
| SPOT SYM | 18 |  |
| BEAM XY | 5 | yes |
| BEAM SYM | 3 | yes |
| PLATE XY | 21 |  |
| PLATE SYM | 3 |  |
| STROBE XY | 25 |  |
| STROBE SYM | 4 |  |
| BLINDER XY | 15 |  |
| BLINDER SYM | 7 |  |
| LEDPAR STAGE | 0 |  |
| FRONT SAT | 0 | yes |
| FRONT CAT | 0 | yes |
| SMOKE | 0 |  |
| WASH LEFT | 1 |  |
| WASH RIGHT | 1 |  |
| SPOT LEFT | 0 |  |
| SPOT RIGHT | 0 |  |
| BEAM LEFT | 0 | yes |
| BEAM RIGHT | 0 | yes |
| PLATE LEFT | 0 |  |
| PLATE RIGHT | 0 | yes |
| STROBE LEFT | 5 |  |
| STROBE RIGHT | 5 |  |
| BLINDER LEFT | 0 |  |
| BLINDER RIGHT | 0 | yes |
| LEDPAR SAT | 0 |  |
| WASH LX | 0 |  |
| WASH FLOOR | 0 | yes |
| SPOT LX | 0 |  |
| SPOT FLOOR | 0 |  |
| BEAM LX | 0 | yes |
| BEAM FLOOR | 0 | yes |
| PLATE LX | 0 | yes |
| PLATE FLOOR | 0 | yes |
| STROBE LX | 0 | yes |
| STROBE FLOOR | 0 | yes |
| BLINDER LX | 0 | yes |
| BLINDER FLOOR | 0 | yes |
| SPOT CENTER LX | 0 |  |
| COLOR 1 | 13 |  |
| COLOR 2 | 7 |  |
| row1 | 16 |  |
| row2 | 16 |  |
| row3 | 16 | yes |
| row4 | 0 | yes |
| row5 | 0 | yes |

## Appendix B – Sequences (Default pool)

`std` and `ph` are the counts of standard and phaser recipe lines. `stored?` lists named cues with no recipe line and more than 1.5 KB of data, which probably means stored values (heuristic).

| Sequence | Cue records | std | ph | stored? |
| --- | --- | --- | --- | --- |
| SIDEFILL | 3 | 0 | 0 |  |
| haz | 3 | 0 | 0 |  |
| front col | 3 | 0 | 0 |  |
| norge | 3 | 0 | 0 |  |
| red | 3 | 2 | 0 |  |
| inngang | 3 | 0 | 0 |  |
| goborot | 3 | 0 | 0 |  |
| (unnamed) | 3 | 0 | 0 |  |
| NORSK CABARET DEL1 [01] | 35 | 38 | 0 | Start Intro, VERSE, Build, END NY SANG, FADE DOWN, CHORUS |
| NORSK CABARET DEL2 [01] | 28 | 21 | 0 | BUILD END, INTRO ARTISTER, CRAZY |
| SYNTH WAVE [07] | 44 | 77 | 0 | MYSTISK INTRO, VERSE 1, BREAK, CHORUS, PRE ALLSANG, VERSE, WONT YOU SHOW, ENDRING, CHORUS, VERSE |
| GUILTY FINALE [08] | 45 | 44 | 0 | VERSE, CHORUS, INTRO, REF, CONTINUE |
| GUILTY FINALE | 52 | 0 | 0 | 2 FADE UP, 6 FADE DOWN, 9 ENDRING, 10 BREAK, 14 DOWN, 18 HIT NY SANG, 20 FORUS, 21 ENDRING, 22 TRUMPET SEKSJON, 23 CHORUS, 32 BREAK, 35 FASTER, 42 FASTER, 43 BREAK, 44 END SANG, 49 CHORUS, 51 DOWN, 53 CHASE, 58 DOWN, 60 FADE UT CHASE, 62 CHORUS |
| SYNTH WAVE | 57 | 0 | 0 | 29 DOWN, 34 IDK FOR EG HAR INGEN VOKAL, 42 |
| NORSK CABARET DEL1 [01≈] | 3 | 0 | 0 |  |
| INTRO DRUMS FAST [01] | 3 | 2 | 0 |  |
| INTRO DRUMS SLOW [01] | 3 | 1 | 0 |  |
| INTRO TRUMPET BUMP [01] | 4 | 2 | 0 |  |
| KNIPS CHASE [01] | 3 | 1 | 0 |  |
| TRUMPET FULL BUMP | 4 | 2 | 0 |  |
| FYFAEN CHORUS 1 [01] | 3 | 3 | 0 |  |
| FYFAEN FLICKER STROBE | 3 | 4 | 0 |  |
| PRE INTRO BUMPS [01] | 8 | 6 | 0 |  |
| PRE INTRO STROBE | 3 | 1 | 0 |  |
| DANS PÅ BORDET INTRO | 6 | 4 | 0 |  |
| DANS PÅ BORDET BUILD | 3 | 0 | 1 |  |
| CHORUS BUMPS DANS [01] | 4 | 2 | 0 |  |
| CHORUS DANS [01] | 3 | 0 | 1 |  |
| CHORUS PERC DANS [01] | 4 | 2 | 0 |  |
| PIANO BUMPS DANS [01] | 5 | 3 | 0 |  |
| PIANO SLOW CHASE DANS [01] | 3 | 0 | 1 |  |
| PIANO STROBES DANS [01] | 3 | 1 | 0 |  |
| CLAP CHASE FYF[01] | 3 | 2 | 0 |  |
| NORSK CABARET DEL2[01≈] | 3 | 0 | 0 |  |
| BUILD CHASE 2 | 3 | 0 | 1 |  |
| FREADG CHORUS#2 | 3 | 0 | 2 |  |
| CRAZY FREDAG [01] | 3 | 0 | 0 |  |
| FEM FINE PRE CHORUS 2 [01] | 3 | 0 | 1 |  |
| FEM FINE SLOW SIN [01] DEL2 | 3 | 0 | 2 |  |
| FREAD VERSE 1 KNIPS [01] | 3 | 0 | 1 |  |
| FREAG STROBES [01] | 3 | 1 | 0 |  |
| FREDAG INTRO [O1] | 3 | 0 | 1 |  |
| FREDAG SNARE DIM [01] | 3 | 0 | 1 |  |
| KLAPP CHASE FREDAG | 3 | 0 | 2 |  |
| BUMP VERSE1 FREDAG [01] | 5 | 4 | 0 |  |
| 2 | 3 | 0 | 0 |  |
| 3 | 3 | 0 | 0 |  |
| 4 | 3 | 0 | 0 |  |
| 5 | 3 | 0 | 0 |  |
| 6 | 3 | 0 | 0 |  |
| 7 | 3 | 0 | 0 |  |
| MYSTISK INTRO BUMP [07] | 6 | 4 | 0 |  |
| SLOW INTRO PT [07] | 3 | 1 | 1 |  |
| SWEET DREAMS CHASE [07] | 3 | 0 | 4 |  |
| SWEET DREAMS CHASE FASTER [07] | 3 | 0 | 4 | DIM |
| SWEET DREAMS LOW STROBE [07] | 3 | 1 | 0 |  |
| SYMBAL BUMP SANG 2 [07] | 4 | 2 | 0 |  |
| SYNTH BUMP SWEET [07] | 6 | 4 | 0 |  |
| SWEET DREAMS BLACKOUT CLAP [07] | 6 | 8 | 0 |  |
| INTRO DIM SANG 2 [07] | 3 | 0 | 1 |  |
| KEYS BUMP SANG 2 [07] | 5 | 3 | 0 |  |
| SANG 2 CHORUS [07] | 3 | 0 | 2 |  |
| ALLSANG KLAPP SANG 2 [07] | 3 | 1 | 0 |  |
| INTRO DIM 2 SANG 2 [07] | 3 | 0 | 1 |  |
| THUNDER SANG 3 [07] | 3 | 5 | 0 |  |
| BUMP1 KEYS SANG 3 [07] | 5 | 6 | 0 |  |
| SANG3 INTRO STROBE [01] | 3 | 1 | 0 |  |
| SANG3 DIM 1 [07] | 3 | 0 | 1 |  |
| SIN KEYS SANG 3 [07] | 3 | 2 | 0 |  |
| BUMP3 KEYS SANG 3 [07] | 3 | 0 | 0 |  |
| WONT YOU SHOW [07] | 3 | 0 | 1 |  |
| SANG3 END STROBE [07] | 3 | 2 | 0 |  |
| SYNTH BUMP SANG 4 | 3 | 0 | 0 |  |
| INTRO BUMPS SANG 4 [07] | 8 | 6 | 0 |  |
| INTRO SIN SANG 4 [07] | 3 | 0 | 1 |  |
| SANG 4 STROBES [07] | 4 | 2 | 0 |  |
| SANG 5 SIN [07] | 3 | 0 | 1 |  |
| SANG5 CHOURS [07] | 3 | 0 | 2 |  |
| SANG5 CLAP ALLSANG CLAPS [07] | 3 | 1 | 0 |  |
| SYNTH WAVE-> | 3 | 0 | 0 |  |
| STROBE TOMS 1 [07] | 3 | 1 | 0 |  |
| KEY BUMPS [07] | 7 | 5 | 0 |  |
| KEYS BUMPS 2 [07] | 5 | 3 | 0 |  |
| PERC1 [07] | 5 | 3 | 0 |  |
| SNARE 1 [07] | 3 | 1 | 0 |  |
| SNARE 4 [07] | 3 | 1 | 0 |  |
| SYMBAL 1 SYNTH WAVE GO | 3 | 0 | 0 |  |
| SNARE BUMP2 [07] | 3 | 1 | 0 |  |
| SNARE 3 [07] | 3 | 1 | 0 |  |
| GUNSHOT 1 [07] | 3 | 2 | 0 |  |
| KEYS 3 SYNTH WAVE GO | 5 | 3 | 0 |  |
| CLAP 1 [07] | 6 | 4 | 0 |  |
| FULL S#2 | 3 | 2 | 0 |  |
| THUNDER 1 SYNTH WAVE | 3 | 2 | 0 |  |
| HEAVEN ON EARTH STROBE | 3 | 1 | 0 |  |
| KEY BUMP 1 GUILTY GO | 4 | 2 | 0 |  |
| KEYS BUMP 2 GUILTY GO | 7 | 5 | 0 |  |
| SPOT INTRO FADE GUILTY ON OFF | 4 | 4 | 0 |  |
| PERK 1 GUILTY ON/OFF | 3 | 1 | 0 |  |
| PERK 2 GUILTY ON OFF | 3 | 4 | 0 |  |
| DRUM STROBE 1 GUILTY ON OFF | 3 | 2 | 0 |  |
| DRUM STROBE 2 GUILTY ON OFF | 3 | 1 | 0 |  |
| DRUM STROBE 3 GUILTY ON OFF | 3 | 1 | 0 |  |
| DRUM STROBE 4 GUILTY ON OFF | 3 | 1 | 0 |  |
| DRUM STROBE 5 GUILTY ON OFF | 3 | 2 | 0 |  |
| 08 | 3 | 0 | 0 |  |
| FADE UP FREESTYLA [08] | 3 | 2 | 0 |  |
| FREESTYLA DIM1 [08] | 3 | 0 | 1 |  |
| FREESTYLA INTRO STROBE 1 [08] | 4 | 3 | 0 |  |
| STROBE 1 FREESTYLA [08] | 3 | 1 | 0 |  |
| BUMP1 FREESTYLA [01] | 6 | 4 | 0 |  |
| LR BUMP FREESTYLYA [08] | 4 | 2 | 0 |  |
| DIM2 FREESTYLA [08] | 3 | 0 | 1 |  |
| STROBE2 FREESTYLA [08] | 3 | 1 | 0 |  |
| STROBE 3 FREESTYLA [08] | 3 | 1 | 0 |  |
| STROBE PRE CRAZY [08] | 3 | 2 | 0 |  |
| CRAZY TILT1 [08] | 3 | 0 | 2 |  |
| DIM1 CRAZY [08] | 3 | 0 | 1 |  |
| CHORUS CRAZY [08] | 3 | 0 | 4 |  |
| STROBE2 CRAZY [08] | 3 | 1 | 0 |  |
| CIRCLE1 LETS GET [08] | 3 | 0 | 2 |  |
| DIM1 LETS GET [08] | 3 | 0 | 2 |  |
| CIRCLE FAST SHE BANGS [08] | 3 | 0 | 2 |  |
| DIM2 FAST SHE BANGS [08] | 3 | 0 | 2 |  |
| BUMP1 SHE BANGS [08] | 3 | 1 | 0 |  |
| BUMP2 SHE BANGS [08] | 5 | 6 | 0 |  |
| STROBE1 SHE BANGS [08] | 3 | 4 | 0 |  |
| DIM3 SHE BANGS | 3 | 0 | 2 |  |
| INTRO BUMP LETS GET [08] | 6 | 6 | 0 |  |
| BLACK | 3 | 0 | 0 |  |
| SPOT-PT-BLOCKS | 3 | 0 | 0 |  |
| (unnamed) | 2 | 0 | 0 |  |
| (unnamed) | 3 | 0 | 0 | DIM ABSO |
| HAZE | 3 | 0 | 0 |  |
| SMOKE | 3 | 0 | 0 |  |
| UNIQUE-FAN | 3 | 0 | 0 |  |
| FAN | 3 | 0 | 0 |  |
| PT SIZE | 3 | 2 | 0 |  |
| SMOKE TIMER | 5 | 0 | 0 |  |
| HAZE FAN | 3 | 0 | 0 |  |
| FRONT SAGE | 3 | 0 | 0 |  |
| FRONT SIDE | 3 | 0 | 0 |  |
| FRONT SAT | 3 | 0 | 0 |  |
| WASH DIM | 3 | 1 | 0 |  |
| W-DIM-FX | 12 | 10 | 0 |  |
| W-PT | 3 | 1 | 0 |  |
| WASH FOCUS | 6 | 3 | 0 |  |
| WASH POSITION | 17 | 14 | 0 |  |
| RND STROBE WASH | 3 | 1 | 0 |  |
| WASH SWEEP | 4 | 4 | 0 |  |
| WASH FULL BUMP | 3 | 2 | 0 |  |
| WASH 4 BUMP | 5 | 3 | 0 |  |
| WASH 2 BUMP | 4 | 2 | 0 |  |
| WASH LR BUMP | 4 | 2 | 0 |  |
| FULL STROBE WASH | 3 | 1 | 0 |  |
| W-SHUTTER FAST | 3 | 1 | 0 |  |
| SPOT DIM | 3 | 1 | 0 |  |
| S-DIM-FX | 12 | 10 | 0 |  |
| S-PT | 3 | 1 | 0 |  |
| SPOT-FOCUS | 9 | 6 | 0 |  |
| SPOT POSITION | 17 | 14 | 0 |  |
| SPOT-GOBO | 11 | 8 | 0 |  |
| SPOT SWEEP | 4 | 4 | 0 |  |
| SPOT-STROBE | 3 | 2 | 0 |  |
| SPOT FB | 3 | 1 | 0 |  |
| SPOT G4 | 6 | 4 | 0 |  |
| SPOT G2 | 4 | 2 | 0 |  |
| SPOT-RND | 3 | 2 | 0 |  |
| SPOT SHUTTER F | 3 | 1 | 0 |  |
| BEAM DIM | 3 | 1 | 0 |  |
| BEAM FX | 12 | 9 | 0 |  |
| BEAM-PT | 3 | 0 | 0 |  |
| BEAM FOCUS | 3 | 0 | 0 |  |
| BEAM POSITION | 3 | 0 | 0 |  |
| BEAM SHUTTER FAST | 3 | 1 | 0 |  |
| PALTE DIM | 3 | 1 | 0 |  |
| S-PLATE-DIM-FX | 12 | 10 | 0 |  |
| (unnamed) | 2 | 0 | 0 |  |
| PLATE SWEEP | 4 | 4 | 0 |  |
| BEAM SHUTTER FAST#2 | 3 | 1 | 0 |  |
| COL STR FULL | 3 | 1 | 0 |  |
| COL STR G4 | 6 | 4 | 0 |  |
| PLATE G4B#2 | 4 | 2 | 0 |  |
| PLATE RND | 3 | 1 | 0 |  |
| STROBE DIM | 3 | 1 | 0 |  |
| S-BEAM-DIM-FX | 12 | 10 | 0 |  |
| STROBE SWEEP | 4 | 4 | 0 |  |
| BEAM SHUTTER FAST#3 | 3 | 1 | 0 |  |
| STROB ALL | 3 | 1 | 0 |  |
| STROBE G4 | 6 | 4 | 0 |  |
| STROB L/R | 4 | 2 | 0 |  |
| STROBE-RND | 3 | 1 | 0 |  |
| STR0BE | 3 | 3 | 0 |  |
| BLINDER DIM | 3 | 0 | 0 |  |
| B-DIM-FX | 12 | 9 | 0 |  |
| BLINDER-BUMP | 3 | 0 | 0 |  |
| BLINDER FB | 3 | 1 | 0 |  |
| BLIND G4#2 | 6 | 4 | 0 |  |
| BLINDER RND | 3 | 1 | 0 |  |
| COLORSTACKROW1 | 19 | 16 | 0 |  |
| COLORSTACKROW2 | 19 | 16 | 0 |  |
| COLORSTACKROW3 | 19 | 16 | 0 |  |
| COLORSTACKROW4 | 19 | 16 | 0 |  |
| COLORSTACKROW5 | 19 | 16 | 0 |  |
| COLORSTACKROW6 | 19 | 16 | 0 |  |
| WASH STUNT PT BLOCKS | 10 | 0 | 0 | BLOCKS = 6 |
| WASH STUNT PT WINGS | 9 | 0 | 0 |  |
| WASH STUNT PT GROUPS | 10 | 0 | 0 | GROUP = 6 |
| SPOT STUNT PT BLOCKS | 10 | 0 | 0 | BLOCKS = 6 |
| SPOT STUNT PT WINGS | 10 | 0 | 0 | WINGS = 6 |
| SPOT STUNT PT GROUPS | 10 | 0 | 0 | GROUP = 6 |
| PLACEHOLDER | 3 | 0 | 0 |  |
| GOTO | 3 | 0 | 0 |  |
| LOAD | 3 | 0 | 0 |  |

## Appendix C – Presets referenced by recipe lines (top 40)

| Preset | Lines |
| --- | --- |
| 100 | 183 |
| 0 | 45 |
| II STAGE | 17 |
| Sine | 15 |
| OPEN NARROW | 13 |
| OPEN WIDE | 13 |
| SHUTTER FAST | 12 |
| RND1 | 12 |
| WHITE | 11 |
| Relative Sine | 11 |
| RED | 10 |
| OPEN NORMAL | 10 |
| RND3 | 10 |
| FAN OUT BLIND | 9 |
| SATELITT SENTER | 8 |
| CTO (1/2) | 8 |
| SHUTTER MED | 8 |
| Snap | 7 |
| II BLIND | 6 |
| MAGENTA | 6 |
| BLUE | 6 |
| X1 STAGE | 6 |
| USYM CIRCLE | 6 |
| SYM CIRCLE | 6 |
| LEFT TO RIGHT | 6 |
| RIGHT TO LEFT | 6 |
| MID TO OUT | 6 |
| OUT TO MID | 6 |
| 20 | 5 |
| AMBER | 5 |
| Ramp Down | 5 |
| Circle | 5 |
| FAN OUT STAGE | 4 |
| CYAN | 4 |
| STAGE CENTER | 4 |
| YELLOW | 4 |
| X1 BLIND | 4 |
| SHUTTER OPEN | 4 |
| Flyout | 4 |
| 70 | 3 |
