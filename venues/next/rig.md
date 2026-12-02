# Venue: next (rename the folder to the venue name)

Base show: WOT_CLEANUP2. These decisions were agreed with Martin on 2026-12-02.

## Venue rig
- **LX:** 8 × Clay Paky Mini-B, 4 × Martin VDO Atomic Bold
- **Floor riser (1 m):** 2 × Martin Viper, 3 × Martin Atomic 3000, 4 × VDO Atomic Bold
- **Stage floor:** 3 × Martin Viper (including the centre spot), 2 × Atomic 3000, 4 × VDO Atomic Bold
- **Haze and fog:** available; no changes needed.

## Role map
| Role | Base | Venue | FIDs |
| --- | --- | --- | --- |
| WASH | 6 × Spiider (101–106) | 8 × Mini-B, LX | 101–108. Old 101–106 → 102–107; 101/108 pasted from 102/107 |
| SPOT | 6 × MegaPointe (201–206) | 5 × Viper + dummy | 201 riser L, 202 stage L, 203 centre, 204 dummy (no DMX), 205 stage R, 206 riser R |
| STROBE | 4 × Atomic 3000 LED (301–304) | 5 × Atomic 3000 (floor) | 301–305. 303/304 → 304/305; 302 pasted as 303 |
| BLINDER | 4 × 1-ch (401–404) | 12 × VDO Atomic Bold, beam part | 401–404 LX, 405–408 riser, 409–412 stage; 401–404 pasted twice |
| PLATE | 40 × XLED (701–740) | The same 12 VDO beams | Patch unchanged. Only the PLATE groups are overwritten with 401–412. The backlight isn't used: it isn't strong enough. |
| BEAM | Empty | Empty | – |

## Decisions
- **Method:** renumber the old fixtures, copy-paste in the Patch where a role grows (this clones the show data), then change the fixture type. No donor fixtures.
- **Strobes:** Atomics are the strobes. They match the old strobes in family and count.
- **Blinders and plate:** the VDO beams are the blinders and the plate. Blinder cues are **amber** and plate cues use other colours. Each cue part with a BLINDER line gets a `BLINDER group + AMBER` line.
- **VDOs as strobes per cue:** add a recipe line with a BLINDER group and SHUTTER FAST, or use a `STROBE ALL` group (301–305 + 401–412).
- **Spot dummy:** the dummy at 204 keeps the spot groups at 6 entries, so spot effects are unchanged.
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

The full step-by-step checklist is in `adaptation-checklist.md`.

The plan with full reasoning is in the Claude doc "WOT show – venue adaptation plan": https://claude.ai/artifact/CYNfE4cKFWGSb5fujrJ2p5
