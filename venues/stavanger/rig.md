# Venue: Stavanger

Base show: WOT_CLEANUP2. These decisions were agreed with Martin on 2026-12-02.

## Venue rig
- **LX:** 8 × Clay Paky Mini-B, 4 × Martin VDO Atomic Bold
- **Floor riser (1 m), upper tier:** 3 × Martin Viper (including the centre spot), 2 × Martin Atomic 3000, 4 × VDO Atomic Bold
- **Stage floor, lower tier:** 2 × Martin Viper, 3 × Atomic 3000 (including the centre strobe), 4 × VDO Atomic Bold
- **Crew swap (2026-12-04):** the local crew rigged the Vipers and Atomics on each other's tiers (the plot had 2 Vipers + 3 Atomics on the riser). FIDs keep the rule riser first, then floor, left to right; patch and DMX unchanged. Groups keep their column order; only 3D, grid rows and layout views change.
- **Haze and fog:** available; no changes needed.

## Layout (from `stage-map.png`, Martin's stage map, 2026-12-02)
Drawn from `plot.png` (front elevation). All three rows share 17 columns, left to right, and **every row shares centre column 9**. The riser is 1 m high.

| Col | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **LX** | | W101 | V401 | W102 | | W103 | V402 | W104 | | W105 | V403 | W106 | | W107 | V404 | W108 | |
| **Riser** | P201 | | V405 | | S301 | | V406 | | P202 | D206 | V407 | | S302 | | V408 | | P203 |
| **Floor** | S303 | | V409 | | P204 | | V410 | | S304 | D306 | V411 | | P205 | | V412 | | S305 |

W = wash, V = VDO, P = spot, S = strobe, D = dummy (fixture type Dummy, no DMX).

- **FID numbering:** within a role, riser units first, then floor units, each tier left to right. The dummy takes the next FID after the real units: spot dummy 206, strobe dummy 306.
- **Dummies:** in column 10, beside the centre unit in column 9 (spot 202 on the riser, strobe 304 on the floor; since the crew swap 2026-12-04).

### Patch (stage map; DMX = last year's patch in FID order, confirm with the venue)
| Role | Fixture type | Mode | Ch | FIDs | DMX start |
| --- | --- | --- | --- | --- | --- |
| Wash | Clay Paky Mini-B | 6 Basic RGBW | 17 | 101–108 | 1.106, then +17 (to 1.225) |
| Spot | Martin MAC Viper Profile | 2 Extended | 34 | 201–205 | 2.001, then +34 (to 2.137) |
| Strobe | Martin Atomic 3000 LED | 3 Extended | 14 | 301–305 | 2.171, then +14 (to 2.227) |
| Blinder / Plate | Martin VDO Atomic Bold | 5 Basic | 27 | 401–412 | 6.001, then +27 (to 6.298) |
| Dummy | Dummy | – | 0 | 206, 306 | none |

- **Not used from the plot:** the other fixtures drawn on the LX truss (the real LX is only the 8 washes and 4 VDOs), the cyan side-tower lights, the small blue backdrop and floor units, and the truss, stairs, set and stands.

### Group rules
- **Order by position, never by FID.**
- **LIN:** one row in column order.
  - SPOT LIN: 203, 201, 204, 206, 202, 205
  - STROBE LIN: 301, 304, 302, 306, 305, 303
  - WASH LIN: 101–108
  - BLINDER LIN and PLATE LIN: 401, 405, 409, 402, 406, 410, 403, 407, 411, 404, 408, 412 (units in the same column go top to bottom: LX, riser, floor)
- **XY, SYM, GRID:** X × Y grids with the rows LX, riser and floor, in the 17 columns shown above.

## Role map
| Role | Base | Venue | FIDs |
| --- | --- | --- | --- |
| WASH | 6 × Spiider (101–106) | 8 × Mini-B, LX | 101–108. Old 101–106 → 102–107; 101/108 pasted from 102/107 |
| SPOT | 6 × MegaPointe (201–206) | 5 × Viper + dummy | 201/202/203 riser cols 1/9/17 (202 = centre), 204/205 floor cols 5/13, 206 dummy in col 10 (riser). Crew swap 2026-12-04; was 2 riser + 3 floor |
| STROBE | 4 × Atomic 3000 LED (301–304) | 5 × Atomic 3000 (2 riser, 3 floor) + dummy | 301/302 riser cols 5/13, 303/304/305 floor cols 1/9/17 (304 = centre), 306 dummy in col 10 (floor). Crew swap 2026-12-04; was 3 riser + 2 floor. Patch: 303/304 → 304/305; 302 pasted as 303 |
| BLINDER | 4 × 1-ch (401–404) | 12 × VDO Atomic Bold, beam part | 401–404 LX, 405–408 riser, 409–412 floor, each row in cols 3/7/11/15; 401–404 pasted twice |
| PLATE | 40 × XLED (701–740) | The same 12 VDO beams | Patch unchanged. Only the PLATE groups are overwritten with 401–412. The backlight isn't used: it isn't strong enough. |
| BEAM | Empty | Empty | – |

## Decisions
- **Method:** renumber the old fixtures, copy-paste in the Patch where a role grows (this clones the show data), then change the fixture type. No donor fixtures.
- **Strobes:** Atomics are the strobes. They match the old strobes in family and count.
- **Blinders and plate:** the VDO beams are the blinders and the plate. Blinder cues are **WARMWHITE** (Preset 4.20, Martin 2026-12-03; was amber) and plate cues use other colours. Each cue part with a BLINDER line gets a `BLINDER group + WARMWHITE` line (off cues skipped; applied 2026-12-03).
- **VDOs as strobes per cue:** add a recipe line with a BLINDER group and SHUTTER FAST, or use a `STROBE ALL` group (all the Atomics: 301–305, dummy 306 and 401–412).
- **Spot dummy:** 206, beside the centre spot (202 since the crew swap; was 204), keeps the spot groups at 6 entries, so spot effects are unchanged. Numbered like the strobes: riser first, then floor, then the dummy. Decided 2026-12-02.
- **Strobe dummy:** 306, beside the centre strobe 302, so the strobe groups have an even 6 entries and mirrored effects stay even. Decided 2026-12-02.
- **Washes:** use Option A, a true 8-wide layout. Effects that were Groups 3 / Wings 2 become **Groups 4 / Wings 2**, which gives 4 even steps of 2 units. Effects locked to the step get **speed × 3/4**. Effects locked to the bar or cycle keep their speed.
- **Blinder grid:** 4 × 3. Effects built for 4 blinders keep their timing, with the three rows moving together.
- **Strobes, no clone (proposed 2026-12-03):** the new 302 plays every strobe cue once it's in the groups. Four MAtricks rules fix the 39 strobe lines that step over 4 strobes. Details: `strobes.md`.
- **3D positions (2026-12-03, revised after Martin's 3D review):** from the plot, in `rules.yaml` (`space3d`). Stage 10 × 6 m (Martin), deck top 0.8 m from the ground; riser 1 m high, 2 m deep at the back; LX truss 5 m above the deck (5.8 m). X = (column − 9) × 10/17 m, so columns 1 and 17 sit 0.29 m inside the deck edges. Y: LX 0 (the deck's back edge), riser −1, floor −1 (Martin moved the floor units from −3 in onPC; kept 2026-12-03). `WOT_Tools positions` sets the fixtures, the deck (`Box 1`: 10 × 6 × 0.8 m, was 12 × 4 × 1 m with its top at 1.3 m) and the truss height.
- **Layout views:** the plot's front view. Plan: `layout-plan.md`.
- **701–704:** arena lights (PL-1), out of scope. Martin handles them (2026-12-03).

## Open
- [x] **Fixture type change in 2.5:** keeps preset data; only attributes the new type lacks are lost (`reports/patched/`).
- [x] **Copy-paste cloning in 2.5:** clones preset data and group membership (`reports/patched/`).
- [ ] Are the older SYNTH WAVE / GUILTY FINALE blocks still played?
- [x] **Atomic 3000:** LED, mode 3 Extended (stage map).
- [x] **Viper:** MAC Viper Profile, mode 2 Extended (stage map).
- [x] **DMX modes:** VDO Atomic Bold 5 Basic, Mini-B 6 Basic RGBW (stage map). Addresses to confirm with the venue.
- [ ] **Dummy fixture type in groups:** check in onPC that a fixture of type Dummy keeps its slot in group grids and MAtricks.
- [ ] **MAtricks and empty grid columns:** do they count? Test by hand (`strobes.md`).
- [ ] Which wash effects are step-locked and which are bar-locked? Tag them in the rules file.
- [x] **BLINDER/PLATE LIN order:** top to bottom within each column (LX, riser, floor). Decided 2026-12-02.
- [x] **Dummy grid cells:** column 10, beside the centre units in column 9 (stage map).
- [x] **Strobe centre:** add a dummy, 306, beside 302. Decided 2026-12-02.
- [x] **Wash columns:** 2, 4, 6, 8, 10, 12, 14, 16 (stage map).

The full step-by-step checklist is in `adaptation-checklist.md`.

The plan with full reasoning is in the Claude doc "WOT show – venue adaptation plan": https://claude.ai/artifact/CYNfE4cKFWGSb5fujrJ2p5
