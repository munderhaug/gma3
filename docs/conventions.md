# Show conventions (WOT)

These are the rules the show is built on. Plugins and rules files must respect them.

## Roles and FID ranges
| Role | FID range | Base rig (WOT_CLEANUP2) | Design count |
| --- | --- | --- | --- |
| FRONT | 1–99 | Folders only (FRONT LX / SIDE / SAT), nothing patched | – |
| WASH | 101–199 | 6 × Robe Robin Spiider (inferred), 25 ch | 6 |
| SPOT | 201–299 | 6 × Robe Robin MegaPointe (inferred), 32 ch | 6 |
| STROBE | 301–399 | 4 × Martin Atomic 3000 LED, subfixtures Beam Strb + Beam Plate, 14 ch | 4 |
| BLINDER | 401–499 | 4 × 1-ch blinders | 4 |
| FX | 501–599 | haze 501–502, fog 511–512, fans 551–552 | – |
| BEAM | 601–699 | Empty in the base show | – |
| LEDPAR / PLATE | 701–799 | 40 × XLED (4- and 7-ch modes) | 40 |
| MISC | 9999 | Unpatched templates | – |

## Group families
- **Per role:** `<ROLE> LIN`, `<ROLE> GRID`, `<ROLE> XY`, `<ROLE> SYM`, `<ROLE> LEFT`, `<ROLE> RIGHT`, `<ROLE> LX`, `<ROLE> FLOOR`.
- **Also:** `COLOR 1`, `COLOR 2`, `row1`–`row5`, `ALL LEDPAR`, `LEDPAR STAGE`, `LEDPAR SAT`, `FRONT LX/SIDE/SAT/CAT`, `HAZE`, `SMOKE`, `SPOT CENTER LX`.
- **Exact spelling:** some names contain a non-breaking space (`BLINDER LIN`, `STROBE LEFT`, `BEAM XY` and others). Match them exactly, or normalise when comparing.
- **Stable numbers and names:** recipe lines reference groups by number and name, e.g. `[1 'WASH LIN'/...]`, `[19 'WASH XY'/...]`. Never renumber or rename groups. Only change their contents.
- **Which layouts drive what:**
  - XY and SYM carry most phasers and bumps.
  - LIN carries static looks and dimmer levels.
  - GRID carries 2D bumps.

## Recipes
- **Scale:** 683 recipe lines in the Default data pool. Names follow `[<group no> '<group>'/<preset no> '<preset>']`.
- **Rig change workflow:** cues follow groups and presets, so a rig change is patch → group contents → preset values → cook.
- **Stored values:** cues without recipe lines hold values directly, so check them after any fixture type change (list in the show review).

## Design width and effects
- **Tuned counts:** effects were tuned by eye for WASH 6, SPOT 6, STROBE 4, BLINDER 4, PLATE 40.
- **MAtricks behaviour:** MAtricks Groups/Wings/Block count units. When a role's count changes:
  - Scale the MAtricks so the steps stay even. Example: washes 6 → 8 with Wings 2 means Groups 3 → 4, giving 4 steps of 2 units.
  - The phaser cycle stays the same, so each step gets shorter by old steps / new steps (here 3/4). Effects locked to the step need speed × old/new. Effects locked to the bar or cycle don't.
  - Don't squeeze extra units into fewer grid columns: that gives uneven steps (2/4/2).
- **Hard-coded values:** the "XGroup n" phaser presets (XGroup 1–16 variants of Sine, Linear, Ramp, Snap, Trapeze, Chase, Wipe, Circle, Eight, Flyout, Rainbow and the colour forms) and the STUNT macros (XBLOCK/XWINGS/XGROUP 0–6) have their values written in. Review them when counts change.

## Dummy rule
- **When to use it:** a role whose layout has a centre unit gets an unpatched dummy (same fixture type, no DMX) beside the centre by position. It takes the next FID when free, otherwise the next free FID in the role range.
- **Example (next venue):** spots 201–206 left to right, with the centre spot 203 at floor X5 and the dummy 204 beside it. The centre pairs with the dummy, so mirrored effects stay even.
- **Which old unit each FID inherits:** a renumbered fixture keeps the old fixture's programmed data (selective presets, stored cue values). Assign FIDs so each new unit sits in the same relative slot as the old unit with that FID. The old spots ran 201–206 left to right, so the new spots do too.
- **Example with a taken FID:** strobes 301–305 with the centre 302 at riser X5; 303 is taken, so the dummy is 306. LIN: 301, 304, 302, 306, 305, 303.

## Colour per role on shared fixtures
- **Rule:** if one physical fixture serves two roles, each role's cues set their colour explicitly. Otherwise a dimmer-only cue inherits the other role's last colour.
- **Current venue:** the 12 VDO Atomic Bold beams are both BLINDER (amber) and PLATE (other colours). Every cue part with a BLINDER recipe line gets an extra `BLINDER group + AMBER` line.

## Song system (don't break)
- **How songs are run:** macros use the user variable `MATools_song` to set the song, page, timecode and appearances.
- **Song blocks:** six, each with its own page and timecode show:
  - NORSK CABARET DEL1 [01]
  - NORSK CABARET DEL2 [01]
  - SYNTH WAVE [07]
  - GUILTY FINALE [08]
  - SYNTH WAVE (older version)
  - GUILTY FINALE (older version)
- **Addressing:** sequences, macros and timecodes are addressed by name, so keep their names unchanged.
- **Tempo:** song cues set tempo with commands like `Master 3."SONG" At BPM 160`.
