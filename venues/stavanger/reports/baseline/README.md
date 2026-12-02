# Baseline inventory: unpatched base show

- **Run:** `WOT_Inventory` **v0.2** on `WOT CLEANUP2 TEST`, before any venue patching. Started over OSC (`tools/ma3cmd.py`), 2026-12-02 23:33, onPC 2.5.1.1.
- **File:** `WOT_inventory_20261202_233338.json.gz` (11.5 MB unpacked). Read it with `json.load(gzip.open(path))`.
- **Group fixture lists:** read for the current data pool `Default` only (`groupFixturesRead: true`).
- **Rerun rule:** after a plugin change, rerun this on the same unpatched copy, so that before and after always come from the same plugin version. Keep `WOT CLEANUP2 TEST` unpatched.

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
| Patch | 117 subfixture entries, all with a fixture type; 869 UI channels, each with an attribute name |

## What v0.2 adds
- **`line.refs`** holds full addresses for SELECTION, PRESET, MATRICKS and GENERATOR. Each has `addr` (by name), `addrNum` (by number), `name` and `class`.
  - Example: `PRESET`: `Preset 'Position'.'SATELITT SENTER'` / `Preset 2.24`
  - Example: `GENERATOR`: `Generator 'RND FAST'` / `Generator 3`, class `Random`
- **`subfixtures[i]`** has `fid` (its own, or the parent fixture's), `fixtureType` and `uiChannels` (UI index → attribute).
  - Example: the Atomic parts `[Beam Strb]` / `[Beam Plate]` get FIDs 301–304.
- **`coverage` per preset** has `byType` (fixture type → fixtures + attributes) and `byFixture` (FID → channel count).
  - Every channel maps to a fixture. `unmapped` counts the two meta keys (`by_fixtures`, `count`) in every preset, so it is 2 per preset and means nothing.
- **Raw numbers:** sequence and cue `no` are raw (cue 1 = `1000`), and `label` is the display string.

## Patch tree (base show)
- **Patched FIDs:**
  - WASH 101–106: Robin SPIIDER Mode 3
  - SPOT 201–206: Robin MegaPointe, named `SPOT LX 1–6`
  - STROBE 301–304: Atomic 3K LED, with parts `[Beam Strb]` and `[Beam Plate]`. Names and FIDs don't line up: `LX STROBE 4` is 303 and `LX STROBE 1` is 301.
  - BLINDER 401–404: ACME Stage Blinder
  - Haze 501/502, fog 511/512
  - PLATE 701–740: SlimPAR Pro Tri, SnowBAT Pro Quad 9 and 12P Hex
- **Folders without channels:** `101 WASH`, `201 SPOT`, `301-STROBE`, `9999-MISC` and so on.
- **FIXTURE BANK (no FID):** LEDBeam 350, MAC Aura Raven XIP, MegaPointe w/gobos Mode 2, MegaPointe, SPIIDER, XLED, Mac Quantum Profile, plus generic and 3D objects. These unpatched fixtures hold preset values for other fixture types.

## Preset coverage (fixture types with data, out of 469 presets)
MegaPointe 86, Mac Quantum Profile 82, SPIIDER 75, MegaPointe w/gobos 57, LEDBeam 350 39, MAC Aura Raven 37, the three plate types 32 each, Moving Head 31, Atomic 3K LED 17, then Cyclone, Universal, Dimmer, ACME Pixel Line, XLED and ACME Blinder 13–15 each.

- **Global presets** (e.g. Color `AMBER`, `RED`) store one fixture per fixture type, so `byType` is the measure that counts, not `byFixture`.
- **None of the venue types have values yet:** Clay Paky Mini-B, Martin Viper, VDO Atomic Bold. Atomic 3000 data exists only as `Atomic 3K LED`. This is the "before" picture for the type-change test and the preset coverage report.

## Findings
- **RND warnings solved.** 48 lines use random generators (`Generator 3 'RND FAST'`, class `Random`). A plain `Get` can't resolve them, which caused the warnings; no objects were deleted.
- **Group grid positions are real.** WASH LIN is stored as 101, 102, 103, 105, 106, 104, but the grid x puts it left to right.
- **Odd groups in the base show:**
  - `PLATE⍽LEFT` holds all 40 plates and `PLATE⍽RIGHT` is empty.
  - `BLINDER⍽LEFT` holds all 4 blinders and `BLINDER⍽RIGHT` is empty.
  - `SPOT FLOOR` and `SPOT LX` hold 4 of the 6 spots each.
- **Empty groups (25):** all BEAM groups, the FRONT groups, `WASH FLOOR`, `STROBE LX/FLOOR`, `BLINDER LX/FLOOR`, `PLATE LX/FLOOR`, `PLATE⍽RIGHT`, `BLINDER⍽RIGHT`, row3–5 and `Group 156`.
- **NBSP group names (15):** BEAM LIN/GRID/XY/SYM/LEFT/RIGHT, BLINDER LIN/LEFT/RIGHT, FRONT LX/SIDE, PLATE LEFT/RIGHT and STROBE LEFT/RIGHT.
- **Display role:** `Get(..., Enums.Roles.Display)` turns PRESET into just the name. Use `refs` for addresses.
