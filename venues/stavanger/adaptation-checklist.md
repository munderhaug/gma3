# WOT show – adapting WOT_CLEANUP2 to the venue rig

Base show: `WOT_CLEANUP2.show` (grandMA3 2.5). Work in onPC on a copy. Save before every big step.

> **Status 2026-12-03 (Stavanger):** every tool step is done and read back in onPC (`show-check.md`, `reports/patched/README.md`). Open items are all by hand, marked `[ ]` below and collected in **6. Left for Martin**.

> Findings come from decoding the .show file directly. Fixture types and group contents were inferred from the file's internal structure. Confirm them in onPC before relying on them.

**Method:** no donor fixtures and no Clone commands. Copy-paste in the Patch clones a fixture's show data when you leave the Patch, and marks the pasted units *Cloned <FID>* in cyan ([manual, 2.0](https://help.malighting.com/grandMA3/2.0/HTML/operate_clone_patch.html)). The old fixtures stay in the show. Renumber them, paste where the count grows, then change the fixture type.

---

## 1. Decisions

| Role | Base rig | Venue rig | FIDs |
| --- | --- | --- | --- |
| WASH | 6 × Robin Spiider, LX (101–106) | 8 × Clay Paky Mini-B, LX | 101–108. The old six become 102–107; 101 and 108 are pasted from 102 and 107 |
| SPOT | 6 × Robin MegaPointe, LX (201–206) | 5 × MAC Viper Profile + 1 dummy | 201/202 riser cols 5/13, 203/204/205 floor cols 1/9/17 (204 = centre), 206 dummy in col 10. Layout: `rig.md` |
| STROBE | 4 × Martin Atomic 3000 LED, beam part, LX (301–304) | 5 × Atomic 3000 LED (3 riser, 2 floor) + 1 dummy | 301/302/303 riser cols 1/9/17 (302 = centre), 304/305 floor cols 5/13, 306 dummy in col 10 |
| BLINDER | 4 × 1-ch blinders, LX (401–404) | 12 × VDO Atomic Bold, beam part | 401–404 LX, 405–408 riser, 409–412 floor, each row in cols 3/7/11/15 |
| PLATE | 40 × XLED (701–740) | The same 12 VDO beams | Patch unchanged: only the PLATE groups are overwritten with 401–412 |
| BEAM | Empty | Empty | – |

- **Why this split:** the Atomics match the old strobes in family and count, so strobe cues keep their density. Blinding is what the VDO Bold is built for.
- **Blinder vs plate colour:** blinder cues play the VDO beams in **WARMWHITE** (Preset 4.20, was amber; Martin 2026-12-03), plate cues in the other colours. The VDO backlight isn't used: it isn't strong enough.
- **VDOs as strobes in specific cues:** add a recipe line with a BLINDER group and SHUTTER FAST, or use a `STROBE ALL` group (all the Atomics: 301–305, dummy 306 and 401–412). The VDO Bold strobe matches the Atomic 3000's DMX layout, so the shutter presets carry over.
- **FID numbering:** within a role, riser first, then floor, each left to right. The dummy (fixture type Dummy, no DMX) takes the next FID after the real units and sits in column 10, beside the centre unit in column 9.
- **Spot dummy 206:** in position order (203, 201, 204, 206, 202, 205) the centre spot 204 pairs with the dummy, so the spot groups keep 6 entries and spot effects behave as before.
- **Strobe dummy 306:** in position order (301, 304, 302, 306, 305, 303) the centre strobe 302 pairs with the dummy, so the strobe groups have an even 6 entries.

---

## 2. Adapt the show

### 2.1 Prepare
- [x] Save as `WOT2026 - <venue> PRE`.
- [x] Import the Clay Paky Mini-B (mode 6 Basic RGBW, 17 ch) and the Martin MAC Viper Profile (mode 2 Extended, 34 ch). The library only has MAC Viper XIP and Mac Viper Performance.
- [x] Modes for the types already in the library: VDO Atomic Bold 5 Basic (27 ch), Atomic 3000 LED 3 Extended (14 ch). Full patch table: `rig.md`.
- [x] **Test the type change on one wash first.** Change one Spiider to Mini-B, then check what happened to its values in a colour, position and focus preset and in one cue.

### 2.2 Patch: renumber, paste, change type
**Washes, 6 → 8**
- [x] Renumber from the top down so FIDs never collide: 106 → 107, 105 → 106, 104 → 105, 103 → 104, 102 → 103, 101 → 102.
- [x] Copy 102 and paste it as 101. Copy 107 and paste it as 108.
- [x] Leave the Patch with Save and Exit. Check for the cyan *Cloned* labels.
- [x] Change 101–108 to Mini-B.

**Spots, 6 → 5 + dummy** (Martin patched 2026-12-03; checked by `check_patch.py`: all 32 role FIDs at type, mode and DMX. The dummies 206/306 are the role's own type with no DMX, not the Dummy type.)
- [x] Change 201–205 to MAC Viper Profile, mode 2 Extended.
- [x] Change 206 to the Dummy fixture type (no DMX).

**Strobes, 4 → 5 + dummy**
- [x] Renumber 304 → 305 and 303 → 304.
- [x] Paste 302 as 303. Leave the Patch.
- [x] Change 301–305 to Atomic 3000 LED, mode 3 Extended.
- [x] Add 306 as a Dummy fixture (no DMX).

**Blinders, 4 → 12**
- [x] Paste 401–404 as 405–408 (riser row), and again as 409–412 (stage row). Leave the Patch.
- [x] Change all 12 to VDO Atomic Bold. Only the dimmer carries over from the 1-channel blinders.

**Addresses and positions**
- [x] Patch DMX addresses (stage map, last year's patch in FID order: washes from 1.106, spots from 2.001, strobes from 2.171, VDOs from 6.001; confirm with the venue), or take them and the 3D positions from the venue MVR through Show Creator → Partial Show Read. Save first: Partial Show Read can't be oopsed.
- [x] Leave the XLEDs (701–740) in the patch, but remove their DMX addresses if they would clash with the venue patch.
- [x] 701–704 are now arena lights (PL-1): out of scope, Martin handles them.
- [x] **3D positions:** `Plugin "WOT_Tools" "positions"` (dry run), then `"positions apply"`. The targets are `space3d` in `rules.yaml`, from the plot and the 10 × 6 m stage; the deck (`Box 1`) and the truss height are set too. Done 2026-12-03 01:16.
- [ ] **Riser in the 3D (optional):** copy `Box 1` in the Patch, name it `RISER`, then run `positions apply` again.

### 2.3 Groups
Keep every group number and name. Order units by stage position, never by FID: LIN is one row in X order, and XY/SYM/GRID are X × Y grids with the rows LX / riser / floor (`rig.md`, `rules.yaml`).

`WOT_Tools groups` builds all of these from the rules. Done 2026-12-03 07:32 with `groups apply`: every group read back at its target, and a fresh dry run reads all 45 as the same (`reports/patched/README.md`). A store sets the group's Preserve GridPositions to Yes. Recipes are not re-cooked by it.

- [x] **WASH:** add 101 and 108 at the ends of every WASH group. WASH FLOOR stays empty.
- [x] **SPOT:** all layouts = 201–206 by position (LIN: 203, 201, 204, 206, 202, 205). SPOT FLOOR = all, SPOT LX empty. This also fixes the stale SPOT LX/FLOOR groups.
- [x] **STROBE:** all layouts and STROBE FLOOR = 301–306 by position (LIN: 301, 304, 302, 306, 305, 303). STROBE LX empty.
- [x] **BLINDER:** all layouts = 401–412 in a 4 × 3 grid (LIN: one row, by column). BLINDER LX = 401–404, BLINDER FLOOR = 405–412.
- [x] **PLATE:** overwrite every PLATE group (LIN, GRID, XY, SYM, LEFT, RIGHT, LX, FLOOR) with 401–412 in the same grid.
- [x] **COLOR 1 / row1:** washes + 401–412, replacing the XLEDs.
- [x] **COLOR 2 / row2:** spots 201–206.
- [x] **New `STROBE ALL`** (group 67) = all the Atomics: 301–305, dummy 306 and 401–412.

### 2.4 Warm white for blinder cues (was amber)
- [x] A recipe line **BLINDER group + Preset 4."WARMWHITE"** on every cue part with a BLINDER line: 34 parts, off cues skipped (`WOT_Tools colourlines`, applied 15:02; `show-check.md`).
- [x] Plate cues keep their own colours.
- [ ] Check by eye the cues that have both a BLINDER and a PLATE line: both set the dimmer on the same 12 beams, and only one value wins.

### 2.5 Presets for the new types
Start from the carried-over values, then correct them.

- [x] **Dimmer** 0–100: the new types have values (`tools/preset_coverage.py`).
- [x] **Colour:** Mini-B, Viper and PL-1 filled by Martin; the VDO's [Beams] and [Backlights] filled from the SlimPAR (`vdocolour`, 19 presets) and WARMWHITE 4.20 created (RGB 100/60/20). Open by hand: SEA GREEN lacks the Mini-B; trim WARMWHITE by eye.
- [ ] **Position, Mini-B:** touch up, since they stay on the same truss.
- [ ] **Position, Viper:** store everything again for the floor. That covers II, FAN OUT/IN, <>, ><, X1/X2, X SPREAD, FAN OUT SPREAD, <STAGE/STAGE>, CENTER, EDGE and SATELITT SENTER, in both the STAGE and BLIND families.
- [ ] **Gobo** OPEN, <1>–<6>, SLOW/MED/FAST ROT: Viper gobos.
- [ ] **Beam:** PRISME and eye candy on the Viper. SHUTTER SLOW/MED/FAST/OPEN for the Atomic 3000 and the VDO beam. Coverage: only SHUTTER FAST lacks the VDO.
- [ ] **Focus:** OPEN/GOBO NARROW/NORMAL/WIDE. Mini-B zoom is 4–55°; set the Viper zoom and focus.
- [ ] **STUNT presets** in pools 21/22 (STUNT_WASH_PT_FX, STUNT_SPOT_PT_FX, STUNT DIM/COLOR/ZOOM FX).

### 2.6 Cook and verify
- [x] Cook report and red pots: `show-check.md` (failures back to the base show's level; the rest explained, nothing to fix).
- [x] Check the stored-value content after the type change (`strobes.md`: only 302 lacked a value, fixed; non-song check in `show-check.md`):
  - about 24 cues in the four current song blocks
  - SIDEFILL, haz, front col, norge, red, inngang, goborot
  - the six WASH/SPOT STUNT PT sequences and SMOKE TIMER
  - the older SYNTH WAVE and GUILTY FINALE blocks, if still played
- [x] Update the layouts ALL, WASH, SPOT, PLATE, STROBE and BLINDER to the plot's front view: `layout-plan.md`. Done 2026-12-03 01:28 with `WOT_Tools layouts apply`; check the look in onPC.
- [ ] `QUANTUIM` is still in layouts ALL and SPOT (1 and 4): Martin removes it by hand (the layouts apply placed 206 beside 204).
- [ ] Run each song block's timecode in onPC with 3D:
  - NORSK CABARET DEL1 [01]
  - NORSK CABARET DEL2 [01]
  - SYNTH WAVE [07]
  - GUILTY FINALE [08]
  - the older SYNTH WAVE and GUILTY FINALE, if still played
- [ ] Check the busking stacks by eye: DIM-FX per role, POSITION, SPOT-GOBO, SWEEP, G2/G4, RND, COLORSTACKROW1–6 and STUNT-BUTTONS (tools checked their content: `show-check.md`). New bumps to put on executors: BLIND G3 (5121), COL STR G3 (5087), BLIND L/R (5122), COL STR L/R (5088).
- [ ] Save as `WOT2026 - <venue>`.

---

## 3. Effects to check

| Area | What changes | Action |
| --- | --- | --- |
| Spots | Nothing: the dummy 206 keeps 6 entries | None |
| Washes 6 → 8 | Phaser XGroup variants are fixed values, so XGroup 3 splits 3/3/2 | Done: wash-width rules, rotating bumps, 8-cue chases (`bumps.md`) |
| Washes 6 → 8 | The cycle time stays the same, so each unit's step is shorter | Done: `phaser_scaling` (Measure × 4/3 on step-locked shapes, `speeds.md`); check by eye |
| Washes 6 → 8 | STUNT macros and WASH_PT_GROUPS/WINGS/BLOCKS buttons stop at 6 | Not needed: Groups 8 on 8 washes = no Group (Martin) |
| Strobes 4 → 5 + dummy | The dummy 306 keeps the count even (6), but 39 of the 94 strobe lines step over 4 strobes | Done: rules `strobe-*`, read back with cuelit (`strobes.md`, `matricks-review.md`) |
| Blinders 4 → 12 | XY/SYM/G4/LEFT/RIGHT chases now run on a 4 × 3 grid, and hits are much bigger | Done: 4-cue bumps = columns, 3-cue = rows, no dark press (`show-check.md`); levels by eye |
| Plate 40 XLED → 12 VDO beams | Coarser steps and much brighter output | Steps done (plate rules, COL STR G4 columns); levels by eye |
| Blinder + plate share the beams | A blinder cue takes over beams a plate effect is using | Check the moments where both play |
| Colour phasers | Need colour values on the new types | Done (2.5) |

---

## 4. Improve the show for future venues

1. **Convert stored values to recipes.** Rebuild these with recipe lines:
   - the ~24 song cues that hold stored values
   - SIDEFILL, haz, front col, norge, red, inngang, goborot
   - the six STUNT PT sequences and SMOKE TIMER

   After that, any venue is just patch, groups, presets and cook.
2. **Retire or convert the older song blocks.** SYNTH WAVE and GUILTY FINALE without [07]/[08] have no recipe lines at all.
3. **Make the role structure standard.**
   - Every role gets LIN/GRID/XY/SYM/LEFT/RIGHT/LX/FLOOR filled at every venue.
   - Fixed role FID ranges: WASH 1xx, SPOT 2xx, STROBE 3xx, BLINDER 4xx.
4. **Dummy pattern.** Any role with a centre unit gets a Dummy fixture beside the centre by position, numbered after the role's real units, so mirrored effects always see an even count.
5. **Colour by role on shared fixtures.** When one fixture type covers two roles, as the VDO beams do here for blinder and plate, give each role's cues an explicit colour line. Dimmer-only cues then never inherit the other role's colour.
6. **Size-independent effects.**
   - Replace the STUNT 0–6 macros with values driven by a variable or by group size.
   - Decide per look whether the cycle or the step length should stay fixed, and use speed masters accordingly.
7. **Clean up.**
   - Remove the ~40 unused fixture types from earlier tours.
   - Remove the 9999-MISC templates and the empty FRONT folders.
   - Decide whether the BEAM role stays: 12 recipe lines point at empty BEAM groups.
8. **Positions that survive trim changes.** Test storing key positions with XYZ and MArker fixtures, so a new trim or a move to the floor means moving a marker rather than storing every preset again.
9. **Automate the venue swap with Lua plugins:**
   - done: colour lines per role (`WOT_Tools colourlines`), a group and grid builder from the rules (`groups`), a preset coverage report (`tools/preset_coverage.py`), cook report (inventory + `show-check.md`), the rules engine (`tools/recipes.py` + `recipes`/`bumps`/`newbumps`)

---

## 5. Open questions

- [x] What does a fixture type change do to programmed values in 2.5? It keeps preset data; only attributes the new type lacks are lost (`reports/patched/README.md`).
- [x] Are the older SYNTH WAVE / GUILTY FINALE blocks still played? No: only [07]/[08] (Martin).
- [x] Atomic 3000: the LED model. Viper: Profile. Modes as patched (`rig.md`).

## 6. Left for Martin (by hand)
- [ ] Save the show.
- [ ] Put the new bumps on executors: BLIND G3 (5121), COL STR G3 (5087), BLIND L/R (5122), COL STR L/R (5088).
- [ ] Remove `QUANTUIM` from layouts 1 and 4.
- [ ] Presets: SHUTTER FAST for the VDO, SEA GREEN for the Mini-B; trim WARMWHITE by eye.
- [ ] Play the song blocks with 3D and check by eye, first the changed phasers (`speeds.md`: DIM1 LETS GET, the SWEET DREAMS chases, SANG 2, FREAD VERSE 1 KNIPS, KLAPP CHASE FREDAG) and the blinder/plate bumps.
- [ ] Optional: a visible riser in 3D (copy `Box 1`, name it `RISER`, run `positions apply`).
