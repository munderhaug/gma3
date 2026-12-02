# Venue: next (rename the folder to the venue name)

Base show: WOT_CLEANUP2. These decisions were agreed with Martin on 2026-12-02.

## Venue rig
- **LX:** 8 × Clay Paky Mini-B, 4 × Martin VDO Atomic Bold
- **Floor riser (1 m), upper tier:** 2 × Martin Viper, 3 × Martin Atomic 3000, 4 × VDO Atomic Bold
- **Stage floor, lower tier:** 3 × Martin Viper (including the centre spot), 2 × Atomic 3000, 4 × VDO Atomic Bold
- **Haze and fog:** available; no changes needed.

## Layout (from `plot.png`, agreed 2026-12-02)
The plot is a front elevation. X runs left to right, and the riser and floor tiers share 9 columns, X1–X9. The VDOs on all three rows stand in the same 4 columns.

| X | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **LX** | | VDO 401 | | VDO 402 | | VDO 403 | | VDO 404 | |
| **Riser** | strobe 301 | VDO 405 | spot 201 | VDO 406 | strobe 302 | VDO 407 | spot 202 | VDO 408 | strobe 303 |
| **Floor** | spot 203 | VDO 409 | strobe 304 | VDO 410 | spot 204 + dummy 205 | VDO 411 | strobe 305 | VDO 412 | spot 206 |

- **LX washes:** 101–108, left to right, spread across the truss. Their exact X columns are not set.
- **Dummy 205:** unpatched, beside the centre spot 204.
- **Not used from the plot:** the other fixtures drawn on the LX truss (the real LX is only the 8 washes and 4 VDOs), the cyan side-tower lights, the small blue backdrop and floor units, and the truss, stairs, set and stands.

### Group rules
- **Order by position, never by FID.**
- **LIN:** one row in X order.
  - SPOT LIN: 203, 201, 204, 205, 202, 206
  - STROBE LIN: 301, 304, 302, 305, 303
  - WASH LIN: 101–108
  - BLINDER LIN and PLATE LIN: 401, 405, 409, 402, 406, 410, 403, 407, 411, 404, 408, 412 (units in the same column go top to bottom: LX, riser, floor)
- **XY, SYM, GRID:** X × Y grids with the rows LX, riser and floor, in the columns shown above.

## Role map
| Role | Base | Venue | FIDs |
| --- | --- | --- | --- |
| WASH | 6 × Spiider (101–106) | 8 × Mini-B, LX | 101–108. Old 101–106 → 102–107; 101/108 pasted from 102/107 |
| SPOT | 6 × MegaPointe (201–206) | 5 × Viper + dummy | 201 riser X3, 202 riser X7, 203 floor X1, 204 floor X5 (centre), 205 dummy (no DMX) beside 204, 206 floor X9 |
| STROBE | 4 × Atomic 3000 LED (301–304) | 5 × Atomic 3000 (3 riser, 2 floor) | 301/302/303 riser X1/X5/X9, 304/305 floor X3/X7. Patch: 303/304 → 304/305; 302 pasted as 303 |
| BLINDER | 4 × 1-ch (401–404) | 12 × VDO Atomic Bold, beam part | 401–404 LX, 405–408 riser, 409–412 floor, each row at X2/4/6/8; 401–404 pasted twice |
| PLATE | 40 × XLED (701–740) | The same 12 VDO beams | Patch unchanged. Only the PLATE groups are overwritten with 401–412. The backlight isn't used: it isn't strong enough. |
| BEAM | Empty | Empty | – |

## Decisions
- **Method:** renumber the old fixtures, copy-paste in the Patch where a role grows (this clones the show data), then change the fixture type. No donor fixtures.
- **Strobes:** Atomics are the strobes. They match the old strobes in family and count.
- **Blinders and plate:** the VDO beams are the blinders and the plate. Blinder cues are **amber** and plate cues use other colours. Each cue part with a BLINDER line gets a `BLINDER group + AMBER` line.
- **VDOs as strobes per cue:** add a recipe line with a BLINDER group and SHUTTER FAST, or use a `STROBE ALL` group (301–305 + 401–412).
- **Spot dummy:** the dummy at 205 sits beside the centre spot 204 and keeps the spot groups at 6 entries, so spot effects are unchanged. (It was planned at 204 with the centre at 203 before the plot was read.)
- **Washes:** use Option A, a true 8-wide layout. Effects that were Groups 3 / Wings 2 become **Groups 4 / Wings 2**, which gives 4 even steps of 2 units. Effects locked to the step get **speed × 3/4**. Effects locked to the bar or cycle keep their speed.
- **Blinder grid:** 4 × 3. Effects built for 4 blinders keep their timing, with the three rows moving together.

## Open
- [ ] Fixture type change on a patched fixture in 2.5: test on one wash.
- [ ] Copy-paste cloning on 2.5: check for the cyan "Cloned" label.
- [ ] Are the older SYNTH WAVE / GUILTY FINALE blocks still played?
- [ ] Atomic 3000: xenon or LED?
- [ ] Which Viper model?
- [ ] DMX modes for VDO Atomic Bold and Mini-B.
- [ ] Which wash effects are step-locked and which are bar-locked? Tag them in the rules file.
- [x] **BLINDER/PLATE LIN order:** top to bottom within each column (LX, riser, floor). Decided 2026-12-02.
- [ ] **Dummy 205 in the grids:** which cell? X5 on the floor row is taken by 204.
- [ ] **Strobe centre:** 302 is a centre unit (riser X5) with 5 strobes. The dummy rule would add a strobe dummy, but none is planned. Keep 5 and check STROBE SYM/XY looks, or add a dummy?
- [ ] **Wash X columns** on the LX relative to X1–X9 (only needed if a wash grid shares columns with other roles).

The full step-by-step checklist is in `adaptation-checklist.md`.

The plan with full reasoning is in the Claude doc "WOT show – venue adaptation plan": https://claude.ai/artifact/CYNfE4cKFWGSb5fujrJ2p5
