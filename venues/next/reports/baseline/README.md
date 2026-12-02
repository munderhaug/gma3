# Baseline inventory: unpatched base show

- **Run:** `WOT_Inventory` v0.1 on `WOT CLEANUP2 TEST`, before any venue patching. Started over OSC (`tools/ma3cmd.py`), 2026-12-02 23:26, onPC 2.5.1.1.
- **File:** `WOT_inventory_20261202_232616.json.gz` (11 MB unpacked). Read it with `gzip -dc … | python3 -m json.tool`, or `json.load(gzip.open(...))`.
- **Group fixture lists:** read for the current data pool `Default` only (`groupFixturesRead: true`).

## Counts
| What | Count |
| --- | --- |
| Data pools | Default, STUNT-BUTTONS, STUNT, OFF PROTECT, IMPORT |
| Sequences | 579 (Default 214, STUNT-BUTTONS 357, OFF PROTECT 7, IMPORT 1) |
| Cues | 2302 (Default 1209) |
| Recipe lines | 1072 (658 standard, 414 phaser); Default alone matches the recipe report's 1060 |
| Presets | 469 in 84 preset pools, all with preset data |
| MAtricks | 18: 16 in Default, plus `WASH STUNT PT` and `SPOT STUNT PT` in STUNT (both XGroup 6, XWings 2) |
| Groups | 66 in Default, 41 with fixtures |
| Fixtures/subfixtures seen in groups | 64 |

## Findings
- **The RND warnings are solved.** 48 lines use random generators as values: `GENERATOR = "Random 3 'RND FAST'"`, `"Random 2 'RND MED'"`, and so on. A plain `Get` without a role can't resolve that address, so it printed the warnings. Nothing points at deleted objects.
- **Patch, base show:**
  - WASH 101–106: Robin SPIIDER Mode 3
  - SPOT 201–206: Robin MegaPointe, named `SPOT LX 1–6`
  - Blinders 401–404: ACME Stage Blinder
  - STROBE: subfixtures `[Beam Strb]` with no FID of their own. The FID is on the parent fixture.
  - Plates 701–740: SlimPAR Pro Tri, SnowBAT Pro Quad 9 and 12P Hex
  - Haze 501/502, fog 511/512
- **Group grid positions are real.** For example, WASH LIN has 101–106 at x 0–5. The stored order is 101, 102, 103, 105, 106, 104, but the grid x puts them left to right.
- **Odd groups in the base show:**
  - `PLATE⍽LEFT` holds all 40 plates and `PLATE⍽RIGHT` is empty.
  - `BLINDER⍽LEFT` holds all 4 blinders and `BLINDER⍽RIGHT` is empty.
  - `SPOT FLOOR` and `SPOT LX` hold 4 of the 6 spots each (the stale groups the checklist mentions).
- **Empty groups (25):** all BEAM groups, the FRONT groups, `WASH FLOOR`, `STROBE LX/FLOOR`, `BLINDER LX/FLOOR`, `PLATE LX/FLOOR`, `PLATE⍽RIGHT`, `BLINDER⍽RIGHT`, row3–5 and `Group 156`.
- **NBSP group names (15):** BEAM LIN/GRID/XY/SYM/LEFT/RIGHT, BLINDER LIN/LEFT/RIGHT, FRONT LX/SIDE, PLATE LEFT/RIGHT and STROBE LEFT/RIGHT.

## Limits of v0.1 (fix in v0.2)
- **`PRESET` loses its pool and number.** With the Display role it reads only `SATELITT SENTER `, where the raw value is `2 'Position'.24 'SATELITT SENTER'`. v0.2 should store both the raw handle address (`ToAddr`) and the display string for handle properties (SELECTION, PRESET, MATRICKS, GENERATOR).
- **Strobe subfixtures have no FID.** Record the parent fixture's FID for subfixtures.
- **Preset coverage is keyed by UI channel index** (`GetPresetData(..., by_fixtures=true)`). Mapping a channel to a fixture and fixture type needs a lookup step (`GetUIChannel`).
- **The sequence `No` with the Display role reads `101 (35)`,** and cue numbers are display strings (e.g. `  6`, `3.1`).
