# WOT show: ranked improvement list (review 2026-12-03)

Read-only review of the loaded show. Nothing was changed in onPC. In the repo, only one read-only discovery tool was added: `WOT_Tools structure`, v0.13.1, not committed.

## Sources
- **Fresh inventory:** `ma3-show-tools/WOT_inventory_20261203_170956.json`.
- **Structure report:** `ma3-show-tools/WOT_tools_structure_20261203_171209.json`. It covers pages and executors, timecode, macros, plugins, masters, appearances and fixture types, plus GetReferences counts.
- **Checks:** `check_patch.py`, `recipes.py --baseline`, `preset_coverage.py`.
- **Manual:** grandMA3 2.5 (help.malighting.com, cited per item as `…/2.5/HTML/<page>`).

## The show today
- **Which show:** the Stavanger copy, confirmed from its data. FIDs 101–108, 201–206, 301–306 and 401–412 are patched as `rig.md`. The new bumps BLIND G3 5121, COL STR G3 5087, BLIND L/R 5122 and COL STR L/R 5088 are present.
- **Drift:** none. The 17:09 inventory is identical to the final 16:06 one, apart from its timestamp.
- **Checks:**
  - 0 patch problems, 0 groups off target, 32/32 fixtures at their 3D targets.
  - The rules engine plans 0 changes.
  - Preset coverage: 2 real gaps (see Q5).
- **Size:** 6 data pools. Default holds 218 sequences, 83 groups, 88 macros, 16 pages, 9 timecodes, 11 layouts and 4 plugins. There are 77 fixture types, 132 appearances and 16 speed masters.

## Already fine (keep as is)
- **Recipe-based programming:** 779 sequence lines in Default. The four song blocks hold stored values only in cue 0, the setup cue. Recipes are the manual's touring tool ([recipes.html](https://help.malighting.com/grandMA3/2.5/HTML/recipes.html)).
- **Preset modes fit touring.** The modes are explained in [presets.html](https://help.malighting.com/grandMA3/2.5/HTML/presets.html).
  - Dimmer and the phaser pools are Universal.
  - Color, Gobo, Beam and Focus are Global: one fixture per type holds the data for every unit of that type, so new units of a known type inherit it.
  - Position is Selective. That is right for positions that differ per unit.
- **Data pools split by purpose:** Default, STUNT (MAtricks), STUNT-BUTTONS (357 command buttons) and OFF PROTECT. The manual describes data pools as separate sets of pools ([datapool.html](https://help.malighting.com/grandMA3/2.5/HTML/datapool.html)).
- **Timecode:** the 4 current shows target sequences by object, not by name. All 84 tracks have a target.
- **Song system:** `START_SONG` works by name through the `MATools_song` variable, and the song macros set the tempo. Nothing in it depends on the rig.
- **BEAM role:** empty, but complete: groups, 12 lines, and 5 BEAM sequences on page 1. A venue with beams only needs patch and groups. Keep it.
- **Page 1 (STUNT):** a complete busking page with 98 executors.

---

## Quick wins (small effort, low risk)

### Q1. Timecode slot of GUILTY FINALE [08] is 0; the others are 1
- **Evidence:** the TCSLOT property is 0 on timecode 4 and 1 on timecodes 1, 2, 3, 7, 17 and 41. The base show `WOT CLEANUP2.show` has the same byte (inferred, show file: `ff` on timecode 4, `00` on the others), so it was like this when the show was tested. Our tools never write timecodes.
- **Why it still plays:** `START_SONG` starts the timecode itself. If slot 0 means the console's own clock, the song runs from the moment the macro fires; it just doesn't chase the incoming LTC (no lock on a restart or pause of the playback). Martin can see which in onPC: Timecode 4, setting TC Slot.
- **Manual:** timecode slot settings are not part of the show file ([timecode_slots.html](https://help.malighting.com/grandMA3/2.5/HTML/timecode_slots.html)). So the slot setup is a per-venue step.
- **Fix, if not on purpose:** press macro `SLOT 1` (it sets every timecode). Then add "timecode slot source" to the venue checklist.
- **Tool:** by hand (one macro) · **Effort:** 1 min · **Risk:** low.

### Q2. Hand steps from Stavanger section 6 are still open in this show
- **Evidence:**
  - The 4 new bumps (5087, 5088, 5121, 5122) have 0 references: no executor and no timecode.
  - `QUANTUIM` is still in layouts 1 ALL and 4 SPOT.
  - SHUTTER FAST still lacks the VDO, and SEA GREEN still lacks the Mini-B.
- **Tool:** by hand (adaptation-checklist §6) · **Effort:** 15 min · **Risk:** low.

### Q3. Song pages: SYNTH WAVE [07] goes to an empty page (closed: fine as is)
- **Evidence:** `START_SONG` runs `Page $"MATools_song"`. Page 13 "SYNTH WAVE [07]" has 0 executors; the 4 [07] busking executors (STROBE TOMS 1, KEY BUMPS, KEYS BUMPS 2, PERC1 [07]) sit on page 26 "SYNTH WAVE", not fixed.
- **Why it's fine:** the song runs entirely from timecode 3 (29 tracks fire the [07] sequences), and 61 of page 1's executors are fixed (`FIX` Yes), so they stay under the faders on every song page (Martin, 2026-12-03).
- **Only if wanted:** copy the 4 busking executors to page 13.

### Q4. Haze, fog and fans have no DMX patch
- **Evidence:** 501/502 (Jem hazer), 511/512 (fog) and 551/552 (fans) have no patch, in the base show too. HAZE, SMOKE, FAN, HAZE FAN and SMOKE TIMER are on page 1.
- **Fix:** add an `fx` block to `rules.yaml` and `check_patch.py`, so every venue flags it before doors. The patch itself stays by hand.
- **Tool:** check = tool (repo only); patch = by hand · **Effort:** S · **Risk:** none.

### Q5. Preset coverage report: 41 of its 43 "gaps" are false
- **Evidence:** they are phaser presets in SHOW PHASERS, SONG-PHASER and Phaser with `DIRECTPROGRAMMERCOOKING` Yes. They cook against the current selection, so their data reads empty. The only real gaps are SHUTTER FAST (VDO) and SEA GREEN (Mini-B).
- **Fix:** skip recipe presets with direct cooking in `tools/preset_coverage.py`, so the venue report shows only real gaps.
- **Tool:** repo only · **Effort:** S · **Risk:** none.

### Q6. Per-venue preset work: re-store only what cues use ★ saves the biggest hand step
- **Evidence (GetReferences):**
  - Position: 14 of 26 presets are referenced. Not referenced: X2 STAGE/BLIND/SPREAD, X SPREAD, FAN OUT SPREAD (1 and 2), <STAGE, STAGE>, STAGE EDGE, <BLIND, BLIND>, Preset 11.
  - Gobo: 7 of 11. The 3 rotations and <STOP> aren't referenced.
  - Beam: 4 of 7. The eye candy presets and PRISME aren't referenced.
- **Why it matters:** checklist §2.5 says "Viper: store everything again" (26 positions × STAGE/BLIND).
- **Fix:** add a "referenced by" column to the coverage report, and limit the per-venue list to referenced presets. First ask Martin which unreferenced presets he uses live.
- **Longer term (one change moves every preset): B7.** Presets that aim at a MArker follow it: "Moving the MArker, makes the light fixtures pointing at the MArker move the beams" ([xyz_marker.html](https://help.malighting.com/grandMA3/2.5/HTML/xyz_marker.html)).
- **Tool:** repo only · **Effort:** S · **Risk:** none.

### Q7. FX colour macros: 4 do nothing, 3 may fail
- **Evidence:**
  - FX_LOW_CTO/CTB and FX_HIGH_CTO/CTB (5102, 5103, 5120, 5121) have an empty copy line.
  - 5105 FX_LOW_LAVENDER and 5122 FX_HIGH_AMBER read `DataPool "DEFAULT"Preset 4.…`, with no space before Preset.
  - 5116 FX_HIGH_BLUE says `DataPool "DEFAULT"` twice.
- **Fix (line 2 of each, same form as the working macros):**
  - 5102 FX_LOW_CTO: `Copy DataPool "DEFAULT" Preset 4."CTO (1/2)" At Preset 4."FX_LOW" "FX_LOW" /Overwrite /NoConfirmation` (or `CTO FULL`, Preset 4.15)
  - 5103 FX_LOW_CTB: the same with `Preset 4."CTB FULL"`
  - 5120 FX_HIGH_CTO, 5121 FX_HIGH_CTB: the same with `FX_HIGH` in place of `FX_LOW`
  - 5105 and 5122: add the space in `DataPool "DEFAULT" Preset`
  - 5116: remove the second `DataPool "DEFAULT"`
- **Then:** press each once on the copy and check FX_LOW/FX_HIGH; a read-only `structure` run confirms the lines.
- **Tool:** by hand in the macro editor (7 lines) · **Effort:** 5 min · **Risk:** low. A tool would need a probe of `Set Macro <n>.2 Property "Command" '…'` first.

### Q8. Fixture names don't match FIDs or roles
- **Evidence:**
  - FID 101 is named "WASH 101#2", 106 "WASH 105" and 108 "WASH 106#2".
  - The Vipers are "SPOT LX 1–6", but they stand on the riser and floor.
  - The arena lights 701–704 (PL-1) are "XLED 3 2–5".
- **Why it matters:** the patch and fixture sheet on show day.
- **Fix:** names from `rig.py` (role + position), set under one undo. The command form needs a probe first.
- **Tool:** yes · **Effort:** S–M · **Risk:** low.

---

## Bigger restructures

### B1. A venue health check that runs every time ★ highest long-term value
- **What:** `WOT_Tools structure` plus a new read-only `tools/show_check.py` in the venue loop. It would flag:
  - sequences not on any executor or timecode
  - the timecode slots (Q1)
  - layouts holding unpatched fixtures (QUANTUIM)
  - unpatched FX (Q4)
  - song pages without executors (Q3)
  - real preset gaps with references (Q5, Q6)
- **Why:** every finding in this list would have been caught automatically.
- **Tool:** yes, read only · **Effort:** M · **Risk:** none.

### B2. Convert the remaining stored values to recipe lines (checklist §4.1, narrowed)
- **Evidence:** 28 parts still hold stored values (`stored` report 15:15). Only these touch rig units in shows that are still played:
  - cue 0 of the 4 song blocks (26–32 units each)
  - inngang (2 parts, 59 and 8 units)
  - red
  - norge
- **Keep:** the FX cues (HAZE, SMOKE, FAN, SMOKE TIMER: fixed FIDs) and BLINDER DIM.
- **Dead content:** Sequence 43 holds only the unpatched XLEDs 701–740, and goborot part 0 holds 0 units.
- **Why:** with a new unit count, these parts are what needs hands (302 in inngang did this time).
- **Tool:** yes. Read with `At` + GetProgPhaser, map the values to presets, then `part:Append` + `Assign Group/Preset` (all verified). Dry run, undo, cuelit read-back.
- **Effort:** M–L · **Risk:** medium (the look can shift; read back with cuelit).

### B3. Bump groups instead of inline MAtricks (CLAUDE.md "Later", now with numbers)
- **Evidence:** 156 standard lines step with an inline X across 28 bump sequences (STROBE G4, WASH 4 BUMP, BLIND G4#2, KEY BUMPS [07] …).
- **Today:** rules recompute those MAtricks per venue. That worked in Stavanger (strobe, wash, plate and bump rules, 0 failed), but each new count needs rule review.
- **Bump groups:** they move that work into the group builder, which is already rules-driven.
- **Recommendation:** pilot it on 2 sequences (STROBE G4, WASH 4 BUMP). Keep phasers on MAtricks.
- **Tool:** yes (groups + Assign Group per line) · **Effort:** L · **Risk:** medium. After the venue setup, as decided.

### B4. Archive the old song blocks and dead timecodes (checklist §4.2 and §4.7)
- **Evidence:**
  - Old SYNTH WAVE (108, 57 cues) and GUILTY FINALE (107, 52 cues, 10 of the 28 stored parts), with macros 7/8, timecodes 7/8 and page 27 (empty).
  - Timecode GLITTER_OPENING (38): 13 tracks, none with a target, from another show.
  - SYNTH WAVE [07]#2 (17): an uncalled copy. SYNTHWAVE (41).
  - Empty pages 2–10 and empty layouts 35–38 and 53.
- **How:** Export to the library first ([keyword_export.html](https://help.malighting.com/grandMA3/2.5/HTML/keyword_export.html)), then delete on a saved copy. Do Q3 first, because page 26 carries the [07] executors.
- **⚠ Never run `CleanUp Sequence Thru`.** It deletes every unassigned sequence ([keyword_cleanup.html](https://help.malighting.com/grandMA3/2.5/HTML/keyword_cleanup.html)), and that includes the stunt-button targets fired by name (SPOT-GOBO, SPOT STUNT PT BLOCKS/WINGS/GROUPS) and the 4 new bumps.
- **Tool:** a list from the tool; deletes by hand · **Effort:** M · **Risk:** low–medium.

### B5. Unused fixture types (checklist §4.7)
- **Evidence:**
  - 52 of 77 types have no fixture.
  - There are duplicates: Atomic 3000 LED ×3, VDO Atomic Bold ×2, MegaPointe ×3, LEDBeam 350 ×2, Dimmer ×2 …
  - FIXTURE BANK keeps 10 template units (Spiider, MegaPointe, LEDBeam, Aura Raven, Cyclone, ACME pixel line, XLED, Quantum …). Keep the bank: its units hold Global preset data for future rigs.
- **How:** delete only types with no fixture and no preset data. Check each first.
- **Tool:** check = tool; delete = by hand · **Effort:** M · **Risk:** medium (Global preset data lost).

### B6. Name cleanup
- **Typos:**
  - PALTE DIM
  - STR0BE (a zero)
  - STUTN FORM
  - FREADG CHORUS#2
  - FREAG STROBES [01]
  - FREDAG INTRO [O1] (the letter O, so it won't match `[01]`)
  - Color Phaser Recipies
  - Gobo `‹<4>`, `‹<6>` (a stray ‹)
- **NBSP:** 15 group names and 3 gobo presets hold an NBSP.
- **Risk:** macros and stunt buttons call sequences by name, so rename only what nothing calls by text. Check that against the inventory first.
- **Tool:** yes · **Effort:** M · **Risk:** medium.

### B7. Spot positions by MArker/XYZ (checklist §4.8): update one point, every preset follows
- **What:** the Viper floor positions are the largest hand job per venue (14 referenced position presets). With XYZ on, a preset can store "point at MArker n" instead of Pan/Tilt. Move the MArker and every fixture and preset aiming at it follows ([xyz_marker.html](https://help.malighting.com/grandMA3/2.5/HTML/xyz_marker.html)).
- **Why it fits this repo:** `positions apply` already puts every fixture at its 3D place from the rules. XYZ turns that into aim: Pan/Tilt are computed from the fixture's 3D position and rotation.
- **Needs:** XYZ activated in the Viper fixture type; a few still MArkers (e.g. CENTRE, DS LEFT, DS RIGHT, BLIND) with the MArker IDType, a CID and a DMX address; the 14 referenced presets stored once as MArker + XYZ. The 3D positions and rotations must match the real rig, or every preset is off by the same error (then fix the position, not the presets).
- **Plan:** pilot on one preset (SATELITT SENTER) in the test copy: activate XYZ, patch MArker 1, store, move the MArker, check the 3D view. Then decide.
- **Fallback without XYZ:** a plugin that shifts all of one fixture's position presets by the same Pan/Tilt change. Only right for small moves; XYZ is the real fix.
- **Pilot result (2026-12-04, test copy, `WOT_Tools xyz pilot apply`):** works. XYZ on (Viper Extended), MArker 1 (Still, CID 1, no DMX needed for a still target), Preset 2.29 "SATELITT SENTER XYZ" (converted by `On FeatureGroup "Position"."XYZ"`) and 2.30 "SENTER MK1" (`XYZ_MArker` = 1). Martin checked in 3D: the beams follow MArker 1 when it moves. Next, if chosen: a MArker per aim point and the 14 presets stored as MArker presets.
- **Effort:** L · **Risk:** low for the mechanism (pilot passed); the 3D rig must match the real one.

### B8. Role remapping review (CLAUDE.md "Later", unchanged)
- **What:** STROBE XY Group 3 lines on PLATE GRID (3 rows of 4 VDOs). It still fits the 4 × 3 VDO grid.
- **When:** after the venue setup, as decided.

---

## Small notes (no action proposed)
- **Executors:** 18 executors on page 1 have key settings but no object (325–330, 410–415, 425–430). They are harmless.
- **Speed masters:** SONG BPM (12) and BPM (16) aren't used by any line or sequence. 20 lines use the SONG master override; 7 sequences use the FX/PT masters. Only [07] and [08] set a song tempo, so the DEL1/DEL2 phasers run at their own speed, which is fine under timecode.
- **Plugins:** WOT_RecipeReport is superseded by WOT_Inventory and can leave the plugin pool. Myelin Live Sync, RandomPOS (STUNT) and ENCORE (IMPORT) have no references. MA doesn't support Lua plugins ([plugins.html](https://help.malighting.com/grandMA3/2.5/HTML/plugins.html)), so keep the tools optional on show day.
- **Number ranges:** `START_SONG` switches off `Sequence 101 Thru 4000`. The new bumps (5087+) sit outside that range, like the other stunt bumps, as intended.
- **Saving and backups:** onPC keeps up to 10 automatic backups per show file ([sfh_backup.html](https://help.malighting.com/grandMA3/2.5/HTML/sfh_backup.html)). Save as a new name before each tool apply, as now.

## Earlier ideas, updated
| Source | Item | Now |
| --- | --- | --- |
| Checklist §4.1 | Stored values → recipes | Narrowed to 8 parts: B2 |
| Checklist §4.2 | Old song blocks | B4 (do Q3 first) |
| Checklist §4.3 | Standard role groups | Done by the rules. The 12 LX/FLOOR groups have 0 references: keep them for programming |
| Checklist §4.4 | Dummy pattern | Done |
| Checklist §4.5 | Colour per role | Done (colourlines) |
| Checklist §4.6 | Size-independent effects | Done (`phaser_scaling`). Stunt 0–6 not needed (Martin) |
| Checklist §4.7 | Clean up | B4 and B5. BEAM role: keep |
| Checklist §4.8 | XYZ/MArker positions | B7 |
| Checklist §4.9 | Automate | Done. Next: B1 |
| CLAUDE.md "Later" | Bump groups | B3 (156 lines, 28 sequences) |
| CLAUDE.md "Later" | Role remapping | B8 |

## Suggested order
1. **Quick wins:** Q2 (open hand steps), then Q1 if it is not on purpose, Q7, Q5, Q6, Q4 and Q8.
2. **B1:** so the next venue gets these checks for free.
3. **Then:** B2, B4, B6. B3, B7, B8 and B9 come after the venue setup.

### B9. Tools directly in a session (Martin, 2026-12-04, later)
Run the tools with onPC in a session with the console, so changes can be tested on the rig at once without moving show files. Today the rule is standalone only (CLAUDE.md): in a session the shared show is live, and onPC took no OSC commands (the console's show had Receive Command off). To explore: which station's OSC settings apply, whether a plugin run from onPC writes into the console's show, Oops across stations, and a "programming time only, dry run first" rule.

---

## Timecode review (2026-12-05): backlog T1–T14
Read-only analysis of timecodes 1–4 in `WOT_Stavanger_26-4`; evidence, times and fixes in `venues/stavanger/timecode-review.md` (section in brackets). Nothing changed. Status per item: **open** unless noted.

### Fix first (bugs)
- **T1. 699 FREESTYLA INTRO STROBE 1 [08] is never switched off** ★ (A1). HTP under HTP main 104, so the spots may stay in its look from 0:35 to the end of GUILTY. Check in onPC (play from 2:20, dark at 2:27.258?), then add an Off at about 0:35.1–0:36. · By hand, timecode editor · 2 min.
- **T2. Two HTP phasers masked at 100 %** (A2): CHORUS CRAZY [08] (710) and FEM FINE PRE CHORUS 2 [01] (249). Fix: Priority Swap; watch the Off fade (it goes back up to the main's 100). · By hand · 5 min + watch.
- **T3. DEL2 cue 1 spot line changed from CTO (1/2) to WHITE** (A3). Martin: on purpose? WHITE has no Viper values until re-stored.
- **T4. WHITE 4.1 gap shows in 6 places in the songs** (A4): closes when Martin re-stores WHITE (Mini-B + Viper). Re-run `colourtable` after.

### Natural additions (dead marks)
- **T5. GUILTY FINALE [08] cues 26–42 have no timecode content** ★ (B1): 17 empty cues, 8:01–14:17; the old block 107 had looks here. Martin: busked on purpose? If not, port from the old TC 8 (B4 must keep 107 until then).
- **T6. DEL2 FEM FINE: 84 s of one look** ★ (B2), cues 3–5; plus HITS cue 10 without a hit and BUILD END.
- **T7. DEL1 DANS PÅ BORDET second pass: cues 26–29 empty** ★ (B3); copy from the first pass (20–23). END NY SANG (cue 17): washes pop to RED for 2.2 s, add WASH LIN 0 with a 1 s fade.
- **T8. SYNTH WAVE [07]** (B4): SYNTH BUMP SANG 4 (597) empty but fired 34 times (strong: the SNARE 3 [07] line); BUMP3 KEYS SANG 3 (593) empty, 12 hits; song-4 CHORUS 21.5 s without events; six STROBE TOMS fills not ported.
- **T9. Smaller, by eye** (B5): DEL2 CRAZY sub 248 empty; GUILTY CRAZY chorus 1 end fill; DEL1 ROLIG static washes; DEL2 verse-1 wash snap; DEL2 FREDAG spots dark.

### Improvements
- **T10. Next Cue bumps start mid-cycle at the next show** (C1). Fix: first event of each track a `Top` (or destination Cue 1). Decide on 589 BUMP1 KEYS SANG 3 [07]: back to 3 steps, or a reset per figure. Test the pointer across a show load first. **Also applies to the new random bumps (5123–5126).**
- **T11. Tempo and Assert** (C2): SONG BPM 126 in Seq 103 cue 0.5; test ASSERTPREVEVENTS Yes on TC 4 (after Q1).
- **T12. Macros and executors** (C3): OFFSET TC (macro 31) wipes the per-song LTC offsets; ViewButton 1.220 runs OLD START SONG; SONG-TEMPLATE (36) points at a missing pool; COL STR G3 (14.106) not FIX; executors 295/315 fixed on two pages; INTRO TRUMPET BUMP (194) on two executors. Supersedes the executor part of Q2.
- **T13. Timing** (C4): AVSLUTNING (103 cue 15) peaks at ~60 % (5 s fade, off after 3 s); soft bump fades (598, 199/206/570) probably deliberate.
- **T14. Clean-up input for B4/B6** (C5): old-only sequences 628–637 and 659–668; CLAP 1 [07] still in `rules.yaml`; name errors (TC 2 track 1, 103 cue 22, song tags on 590/701/597, typos 702/602/251; rename 251 in `TEMPO_SEQUENCES` too).

**Order:** the onPC checks in `timecode-review.md` (bottom) first, then T1, T2, T3/T4, T10; T5–T9 with Martin by ear; T11–T14 with B1/B4/B6.

---

## Equipment review (2026-12-05): backlog E1–E8
Read-only review of what the rig can do that the show doesn't use. Five lenses (washes, spots, strobes/VDO, LED pars and atmosphere, show structure), each checked by a skeptical reviewer, then ranked. Data: inventory 163450, structure 163400, stored 163401, beamprobe 12-04. Spot-checked by hand on 2026-12-05: `check_patch.py` now reports 22 DMX mismatches (201–205, 301–305, 401–412 moved universes) and 24 patched units outside the rules (Auras 1–8/51–54, Power Spots 752–763). 751 is unpatched but sits in LEDPAR STAGE cell 0. Teppe cue 1 stores 751–762, so 763 gets nothing. W-COL-FX, S-COL-FX and S-PLATE-COL-FX don't exist. SPOT POS#8/9/10/18/19/20 all fire S-DIM-FX cue 1. WASH POS#12/15 and DIM/COLOR/ZOOM STUNT ON/OFF have no command. W-PT has no speed master. Dropped by the reviewers: Mini-B white/CTO from its own channels, VDO shutter presets, fixture built-in strobe macros, VDO backlights keeping the song colour, a show-start reset button.

### E1. Put the Atomic plates under the Grand Master and Blackout, and fix the dead STROBE fader
- **Add:** change the Master on the Atomic 3K LED fixture type, by hand in the Patch fixture-type editor:
  - [Beam Plate] Dimmer: from None to Grand (or Group, if a GM pull confirms that Group still follows the Grand Master).
  - [Beam Strb] Dimmer: from Grand to Group. Only then does page 1 exec 226 'STROBE LIN' do anything. Otherwise relabel 226 as cosmetic.
  - Also set the VDO Beam Dimmer default to 0 in the onPC copy and the base show, to match the console.
- **Evidence:**
  - beamprobe 20261204_175321: 301.2 Dimmer master None, 301.1 Grand, VDO parts Group.
  - Group 9 'STROBE LIN' holds only 301.1–306.1, Mode Positive, on exec 226 (structure 163400).
  - The plates get intensity from stored values only: 'STROBE BL' Seq 7 (page 14 exec 410) and ACROBAT cue 1 (stored 163401).
- **Why:** a GM pull or Blackout does not take out the Atomic plates. That is a show-day safety gap, and one busking fader is dead.
- **Test:** turn 'STROBE BL' on and pull the GM: the plates must go dark. Raise 226: the strobes must react. Confirm with the read-only beamprobe.
- **Effort** S. **Risk** low; output at GM 100 % is unchanged. **By hand** (`Set FixtureType … Property` is refused). **Extends** B1: add a check for intensity channels with Master None and part dimmers whose default is not 0.

### E2. Repair the mis-wired and dead STUNT busking buttons
- **Add:**
  - **Layout 18:** SPOT POS#8/9/10/18/19/20 (labelled X2 STAGE, X SPREAD, FAN OUT SPREAD…) all run `$STUNTGO Sequence "S-DIM-FX" Cue 1`. Point them at position cues instead. WASH POS#12 and #15 have no command: point them at the existing cues 'FAN OUT BLIND' and '<> BLIND' in WASH POSITION (5022). Hide #18–20, because presets 2.26–2.28 are empty.
  - **Layout 3 ramp buttons:** STUNT-BUTTONS 512 'RAMP' and 513 'RAMP +' both call Stunt Ramp Up, and macro 5057 'STUNT RAMP DOWN' is called by nothing: point the ramp-down button at it (check which layout text is which). 511 'RAMP -' has the garbled command `Call Macro "Stunt Sine"call Macro "Stunt Linear"`.
  - **Layout 18:** DIM/COLOR/ZOOM STUNT ON/OFF (1503–1508) have empty commands. Give them macros 5126–5131.
  - **Layout 4:** GOBO4/5/6 play '<3>'/'<4>'/'<5>', and '<6>'/'<7>' can't be reached. Shift these buttons to cues 5–7, or relabel them.
  - **Colour-FX rows (layout 9):** 30 buttons call W-COL-FX, S-COL-FX and S-PLATE-COL-FX, which exist in no pool and were never in the base show either. Wiring COLOR STUNT ON already enables the 'COL' line inside SHOW PHASERS 22.101–110 during the DIM FX. Build separate COL-FX sequences (from colour-only copies of 22.101–110) only if Martin wants colour without the dimmer chase. Otherwise hide the 30 buttons.
- **Evidence:** STUNT-BUTTONS commands in inventory 163450 and STUNT layout elements in structure 163400. The FX_LOW/FX_HIGH colour presets (4.18/4.19) hold values for every rig type.
- **Why:** these are the live surfaces. Today a press either does nothing or fires the wrong effect.
- **Effort** S. **Risk** low; no song content changes. **Tool:** button commands by hand (about 15 min; setting Command on an existing part is not probed). New cues and sequences can be built with WOT_Tools. **Extends** Q6 (the "unreferenced" presets have labelled buttons that were never wired), Q7 and B1 (add a check that each button's target exists and matches its label).

### E3. Bring rules.yaml up to the real rig: patch drift, the Power Spots, front light, and 751/763
- **Add:**
  - Update the patch blocks in rules.yaml: 22 addresses moved with the per-tier universes (201–205, 301–305 and 401–412 now sit on U2, U3 and U4). Update rig.md line 9 too.
  - Add role blocks for **FRONT** (MAC Aura 1–4 and 51–54, Aura XIP 5–8) and **LEDPAR STAGE** (Power Spot 9 Q5 752–763). Get the Power Spots' stage positions from Martin.
  - Take 751 out of group 31 'LEDPAR STAGE'. It is a 12P Hex with PATCH None in cell x0. The block 5.001–5.060 holds exactly 12 pars; the Aura XIP starts at 5.061.
  - Rebuild group 13 'ALL LEDPAR' from the patched units. 28 of its 40 entries are unpatched, as are 24 of the 40 in row4 (147).
  - Run `positions`, `layouts` and `groups`: the pars sit at 0/0/0, are on no layout, and their grid is in FID order.
  - 'Teppe' (Seq 3) cue 1 stores 751–762, so 763 stays dark. Copy 762's values to 763 with At, copy and `/Merge`, the verified blinderdim pattern. Martin decided to keep 'ACROBAT' (Seq 1) as stored, so only ask him about 763 there.
  - Store Color values for the two Aura types. Today they have 0 Color presets, so the picker and colour lines never reach the front light.
- **Why:** the venue loop starts with `check_patch.py`, which would now report 22 false problems and miss 24 real units. One Power Spot never lights, and any chase on LEDPAR STAGE would have a dead step (MAtricks count empty cells).
- **Effort** S–M. **Risk** low; the tools are verified and read back. **Tool:** WOT_Tools positions, layouts and groups from the new rules. Teppe and the Aura presets by hand. **Extends** Q4 and B1. Also fix the 7xx = 40 XLED line in conventions.md.

### E4. Tap and fader for the FX and PT speed masters; give W-PT a master
- **Add:**
  - Put MasterSpeed 1 'FX' and 2 'PT' on fixed page-1 executors as LearnSpeed key + fader.
  - Set W-PT (5020) to SpeedMaster PT, like S-PT.
  - Optional: an 'FX = SONG' button.
- **Evidence:**
  - Six DIM-FX sequences run on FX; S-PT runs on PT; W-PT has no speed master (base show too).
  - The only speed handle on any page or layout is page 14 exec 405 'SONG'. No button or macro sets FX or PT.
- **Why:** the busked FX can't be matched to the band, and the wash PT circles can't be slowed.
- **Effort** S. **Risk** low; label the faders so FX and SONG aren't confused. **By hand.**

### E5. Tech controls: Viper lamp on/off, resets, and a rig-check chase
- **Add:**
  - Store Viper Control1 sets 'Lamp On' and 'Lamp Off' into STUNT Control 1/2 with /Merge. Today these presets hold only MegaPointe LampControl data and have refs 0.
  - Add RESET presets: Viper Reset PT and Reset All; Mini-B FixtureGlobalReset; Atomic and VDO parent Control1 (reset only, as both are LED).
  - Play each from a small sequence that returns Control to Idle after about 6 s, on a separate TECH layout, never on busking.
  - Add a 'RIG CHECK' chase: one cue per role group at 100 % in a neutral colour (wait for the T4 WHITE re-store).
- **Evidence:**
  - Default pool 7 'Control' has 0 presets. No preset in any pool holds Control1, FixtureGlobalReset or Function for a patched type.
  - The macros include no lamp or reset macro.
  - Viper GDTF Control1 values: Lamp On 40, Lamp Off 45, Reset All 10, Reset PT 30.
- **Why:** the 5 Vipers are the rig's only discharge lamps. Today a lamp that didn't strike, or a unit that lost position, means walking to the fixture.
- **Effort** S. **Risk** low–medium. Never store a control value in a cue, always return to Idle, and keep Lamp Off away from busking (hot restrike). The fixture menu may need DMX reset enabled; check on the real units. **Tool:** presets by hand. The sequences and RIG CHECK can be built with WOT_Tools.

### E6. Use the whole Viper: prism, iris, frost, animation, per-gobo rotation, CTO
- **Add:**
  - Viper presets with /Global /Merge: PRISME on Prism1/Prism1Pos (today's Beam 11 'PRISME' is EFFECTWHEEL, MegaPointe and Quantum only), PRISME ROT, BEAM (Iris + narrow Zoom), FROST, and ANIM (Gobo3 + AnimationWheel1PosRotate).
  - A SPOT-BEAM busk sequence like SPOT-FOCUS, whose OPEN cue clears prism, frost and iris.
  - Per-gobo ROT variants: Gobo2 in that gobo's rotation slot (35/40/45/50/55) plus a rotation speed. The current ROT presets 3.8–3.11 also select a gobo, so they can't spin whichever gobo is in.
  - Re-store 4.14 'CTO (1/2)' and 4.15 'CTO FULL' on the Viper's own CTO filter instead of an RGB mix. Do it in the same pass as T4.
- **Evidence:**
  - Prism1, Iris, Frost1, Gobo3, AnimationWheel and CTO appear in 0 presets across 84 pools.
  - Only the Mini-B uses its CTO channel.
  - Four spot lines use CTO (1/2): DEL1 [01] cues 0.5 and 18, SYNTH WAVE [07] cues 9 and 31.
- **Why:** the Vipers are the only profiles in the rig, and haze is in the show. Today none of their beam looks can be called up.
- **Effort** M. **Risk** low, as everything is new. Watch LTP leftovers: no song line resets prism or frost, so add an OPEN beam line to each song's SETUP cue. **Tool:** presets by hand. Sequence and lines with WOT_Tools. **Extends** checklist §2.5, Q6 (ask first which Beam presets Martin uses live), B2/B4 (goborot, Seq 42 on exec 402, now stores values for 201–206, so it is live, not dead) and T6/T9 (spot texture for the static sections).

### E7. Busking intensity for the Power Spots and Atomic plates
- **Add:**
  - `Set Group 31 Property "Mode" "Scaling"` plus a fixed page-1 group master. Same for 139 'STROBE BL ALL' once E1 is done.
  - Copies of S-PLATE-DIM-FX and COL STR G4/RND12/L-R on LEDPAR STAGE (`new_bumps`, `Assign Group`), and an L-DIM-FX row on Layout 19, whose PLACEHOLDER row at y 40 is free.
- **Evidence:**
  - Group 31 has no Mode and is on no executor.
  - 0 intensity lines on groups 31, 49 and 81–139.
  - In the base show the 29 PLATE lines played on the LED pars. Now they play on the VDOs only.
  - The Power Spots are 5-channel with a virtual dimmer: use dimmer FX, not shutter FX.
- **Why:** 12 RGBWA pars and 6 plates are "busked by design" but can only change colour.
- **Effort** M. **Risk** low; all new sequences. **Tool:** WOT_Tools (groups, newbumps). Executors by hand. **Depends on** E1 and E3.

### E8. Pilot: Atomic RGB plates in one song
- **Add:** a colourlines-style rule. In chosen cues of one song (pick them by look: the COLOR 1 hook gives only 3 parts in GUILTY FINALE [08]), add [81 'STROBE BL LIN'/<song colour>] plus a low static dimmer line. Read back with cuelit.
- **Evidence:** 0 recipe lines on any group holding Atomic .2. The plates have values in 16 of 21 Color presets. The base show never used them in songs either, so this is a design choice, not a regression.
- **Why:** 5 more RGB surfaces at the strobe positions, partly replacing the 40 XLEDs the base show had.
- **Effort** M. **Risk** medium (a look change): one song first, and only after E1. **Tool:** WOT_Tools (part:Append + Assign, dry run, one undo).

**Order (E items):**
1. E1, E2 and E4: safety and dead controls; small, mostly by hand, no song changes.
2. E3, then E5: tools in sync with the real rig, and show-day tech controls.
3. E6, E7, E8: new looks, each after Martin's design call.

---

## Generic: what carries to every venue (2026-12-05)
Martin runs Stavanger tonight as is (`WOT_Stavanger_26-6`). Next week has a different rig. Below, every backlog item sorted by **where** it is done. G1 is done once, in onPC on a copy of the base show (or of the show the next venue starts from), and every venue inherits it. G2 is done once in the repo. G3 is re-derived from the rules at each venue.

### G1. Once in the base show (venue-independent show content)
- **Busking surfaces:** E2 (mis-wired/dead STUNT buttons, colour-FX rows), E4 (FX/PT speed handles, W-PT speed master), Q7 (FX colour macros). The base show has the same faults.
- **Songs and timecode:** T1 (699 never off), T2 (Swap on 710/249), T10 (Next Cue bumps start on cue 1), T11 (SYNTH WAVE tempo in cue 0.5), T12 (OFFSET TC, the OLD START SONG button, SONG-TEMPLATE), T5–T9 by ear with Martin.
- **Fixture types (bank and patched):** E1 as a rule for every type: each intensity channel reacts to the Grand Master (Master Grand or Group, never None), and part dimmers default to 0. Atomic 3K LED needs it now: plate Master None, strobe Master Grand. The VDO Beam Dimmer default goes to 0.
- **Tech:** E5. Control presets (lamp on/off, reset) per fixture type, stored on the bank units so any venue inherits them, played from a TECH layout. RIG CHECK chase from the role groups (tool-built, so it follows every rig).
- **Clean-up:** B4, B5, B6, Q8.

### G2. Once in the tools (repo)
- **B1 health check, plus today's lessons:**
  - Every button command's target exists and matches its label (E2).
  - Intensity masters and part defaults per patched type (E1).
  - No group holds an unpatched unit or an empty cell: 751 gave LEDPAR STAGE a dead step (E3).
  - No stored part covers a role group except one unit: Teppe 751–762 left 763 dark (E3).
  - Every patched unit belongs to a role in the rules: `check_patch.py` already lists them, make it a gate (E3).
  - Preset coverage per patched type: a type with 0 presets in a pool its role uses (Q5, Q6).
- **Turn today's Stavanger-only tools into rules:**
  - `washform`: role, layouts, and values = divisors of the unit count; today it is hard-wired to 8 washes. The spot form buttons can use the same tool.
  - `picker`: row → role group in rules.yaml.
  - `newbumps` random: already rules-driven. The planner refuses a count that doesn't divide (`cues` = units / `per_cue`).
- **XYZ positions (B7) and bump groups (B3):** both cut per-venue hand work. Decide after the next venue.

### G3. Per venue, from the rules (the venue loop)
- patch, roles, `space3d` (truss trims), groups, layouts (E3: every patched unit in a role, FRONT included)
- count-dependent rules: wash-width and `phaser_scaling`, strobe steps, blinder/plate columns, random bumps, PT FORM values
- colour per role on shared fixtures, picker rows
- design items (E6–E8) per rig

### Next week's rig (Martin, 2026-12-05; no drawing yet)
Rig: 8 Aura XB, 8 Quantum Profile, 6 Atomic 3000 LED, 12 Two-Lights, 20 LED cans ("Ledkanner"). One back truss on chain hoists (trosseløftere), plus the venue's own front-light truss.

| Role | Base show | Stavanger | Next week | What it means |
| --- | --- | --- | --- | --- |
| WASH | 6 Robin Spiider | 8 Clay Paky Mini-B | 8 Aura XB | **Aura XB replaces the Mini-Bs** (Martin): change the fixture type of 101–108 in the Patch. Presets keep the values of shared attributes (verified in 2.5.1.1). Type 57 'Mac Aura XB' is in the show with 0 presets, so check the colours (RGBW vs XB) and store what's missing. The count stays 8: wash-width, `phaser_scaling` and the 1, 2, 4, 8 form buttons fit as they are. |
| SPOT | 6 MegaPointe | 5 Viper + dummy 206 | 8 Quantum Profile | 6 slots → 8: scale like the washes did in Stavanger (`phaser_scaling` for spots, spot PT FORM 1, 2, 4, 8, groups 8 wide, no dummy without a centre unit). Type 58 'Mac Quantum Profile' already has full preset data via the bank: 23 positions, 11 gobos, 18 colours, 5 beam, 6 focus. |
| STROBE | 4 Atomic 3K LED | 5 Atomic + dummy 306 | 6 Atomic 3000 LED | Same 6 slots: the strobe rules stay; 306 becomes a real unit. E1 applies to this type. |
| BLINDER | 4 ACME 2-lite | 12 VDO Atomic Bold | 12 Two-Lights | Same 12 columns: blinder columns and the RND6/RND12 bumps fit. The VDO-only structures don't (VDO MASTER/PARTS/BEAMS, BOLD BL, `vdomaster` lines, WARMWHITE colour lines if the Two-Light has no colour). Types 9 and 16 (2-channel blinders) are in the show. |
| PLATE / LEDPAR | 40 XLED | VDOs (PLATE groups) + 12 Power Spots | 20 LED cans | Martin decides: PLATE on the 20 cans (base design 40 → 20: columns halve), or kept on the blinders. |
| FRONT | — | Auras 1–8/51–54 (not in the rules) | the venue's front truss | Add a FRONT role this time (E3). |

**Open (from Martin):** venue name; make and DMX mode of the Two-Lights and the LED cans; the drawing (positions, truss trims); PLATE mapping; which show to start from. Starting from `26-6` keeps today's fixes, and its wash, strobe and blinder counts match, but the VDO structures must be mapped to the Two-Lights. Starting from the base show has no VDO leftovers but redoes all of Stavanger.
