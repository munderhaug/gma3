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

## Selection grids and group order
Decided with Martin, 2026-12-03. `tools/rig.py` builds every group from these rules and checks them; the `groups` tool stores them. Groups are rebuilt from the rules at each venue, never ordered by hand.

- **Direction:** everything is seen from FOH. Column 1 of the stage map is on the left from FOH, and X runs left → right.
  - 3D (`space3d`): X left → right, Y negative downstage (Stavanger: LX 0, riser −1, floor −1), Z up.
  - Selection grid: X 0 is the leftmost column of the group. Y follows the row list in the rules, top to bottom: Y 0 = the top row (LX), then riser, then floor.
- **Order comes from positions, not FIDs.** The rules give each unit a row and a stage-map column. FID numbering (riser first, then floor) doesn't decide any order.
- **One grid per fixture type.** A role's grid counts only its own columns (washes X 0–7, VDOs 4 columns × 3 rows). Only mixed groups (STROBE ALL, COLOR 1 / row1) share columns across types, by their combined stage positions.
- **No gaps.** X is the column rank within the group. MAtricks count empty grid columns (verified 2026-12-03), so a gap makes steps go dark. XY is dense too (`venues/stavanger/strobes.md`). Physical spacing (positions divided by the role's pitch) is a later option, together with bump groups.
- **LIN:** one row in column order. Units in the same column go top to bottom (LX, riser, floor), so a chase sweeps all tiers together.
- **SYM: clockwise as seen from FOH.** Every pair (1st/last, 2nd/second last, …) is a mirror image about the centre column, so Wings 2 pairs mirror units, running from the centre out. Without Wings, a chase walks a closed clockwise loop.
  - One row: the right half from the centre out, then the left half from the outside in. WASH SYM: 105, 106, 107, 108, 101, 102, 103, 104.
  - Several rows: a clockwise loop around the right half, starting next to the centre, then the mirror of it back. VDOs: 407, 403, 404, 408, 412, 411, 410, 409, 405, 401, 402, 406.
  - The base show went left first (WASH SYM 103, 102, 101, 106, 105, 104). With Wings the pairs and steps are the same; lines without Wings now run the other way.
- **XY and GRID:** X = column rank, Y = row rank. Next and X MAtricks step through columns, so a column with units on several rows lights together; Y MAtricks step the rows. Both are identical for now.
- **Dummies keep their own cell,** beside the centre unit. MAtricks work on grid positions, so a dummy sharing the centre unit's cell would count as one position and the count would be odd again (inferred from the gap check, not tested directly).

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
- **When to use it:** a role whose layout has a centre unit gets a dummy (fixture type Dummy, no DMX) beside the centre by position.
- **FID numbering:** within a role, number the real units riser first, then floor, each tier left to right. The dummy takes the next FID after the real units.
- **Example (Stavanger):** spots 201/202 on the riser, 203/204/205 on the floor with the centre 204, dummy 206 beside it. LIN: 203, 201, 204, 206, 202, 205.
- **Example:** strobes 301–303 on the riser with the centre 302, 304/305 on the floor, dummy 306 beside 302. LIN: 301, 304, 302, 306, 305, 303.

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
  - SYNTH WAVE (older version, not used: Martin, 2026-12-03)
  - GUILTY FINALE (older version, not used: Martin, 2026-12-03)
- **Addressing:** sequences, macros and timecodes are addressed by name, so keep their names unchanged.
- **Tempo:** song cues set tempo with commands like `Master 3."SONG" At BPM 160`.
