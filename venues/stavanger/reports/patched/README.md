# Patched show: WOT CLEANUP2 Stavanger

- **Run:** `WOT_Inventory` **v0.2.1** on `WOT CLEANUP2 Stavanger`, after Martin's patch, before any group or preset changes. Started over OSC, 2026-12-03 00:12.
- **File:** `WOT_inventory_20261203_001235.json.gz`. Check: `patch-check.md`, made with
  `.venv/bin/python tools/check_patch.py venues/stavanger/rules.yaml <inventory> --baseline <baseline> --out <report>`.
- **v0.2 vs v0.2.1:** v0.2 kept its tables between runs in one onPC session (`ReloadAllPlugins` didn't clear them), so a second run doubled every count. v0.2.1 resets at the start of each run. A single v0.2 run, like the baseline, is unaffected.

## WOT_Tools runs (v0.1.2, over OSC, 2026-12-03 00:50–00:52)
- **`hello`:** the plugin argument arrives in `main(display, argument)`.
- **`stored`** (`WOT_tools_stored_20261203_005116.json`): 26 cue parts with hand-stored values.
  - Strobe values in 3 parts: inngang cue 1, and cue 0 of NORSK CABARET DEL1 [01] and GUILTY FINALE [08]. All three hold 301, 303, 304 and 305, not the new 302.
  - The old XLEDs 701–740, which now include the arena lights 701–704, have values in 10 parts.
- **`layouts`** (`WOT_tools_layouts_20261203_005145.json.gz`): see `../../layout-plan.md`.
- **`positions` dry run** (`WOT_tools_positions_20261203_005227.json`): 32 of 32 fixtures differ from the targets. The syntax check `Set Fixture 206 Property "PosY" "-0.400"` returned `OK` and changed nothing.
- **`positions apply`** (`WOT_tools_positions_20261203_005430.json`, Martin confirmed in onPC): 74 Set commands under one undo (`WOT positions stavanger`), 0 failed. All 32 fixtures read back at their targets.
- **Check:** a fresh `positions` dry run (`WOT_tools_positions_20261203_005440.json`) reads 0 of 32 fixtures off target. `patch-check.md` predates the apply; the next inventory run will show it.
- **Plugin fix:** v0.1.1 compared `Cmd()` results with `Ok`, but onPC returns `OK`. v0.1.2 compares without case and builds the SelFix address explicitly.

## WOT_Tools runs (v0.2.0–v0.2.1, after Martin's 3D review, 2026-12-03 01:05–01:14)
- **Why:** the rig only spanned ±3.6 m of the 10 m stage, and the floor units sat at Y 0, just behind the deck (`Box 1`: 12 × 4 × 1 m centred at Z 0.8, top at 1.3 m). `space3d` now models the 10 × 6 m stage (`rig.md`).
- **`positions` dry run, v0.2.0** (`WOT_tools_positions_20261203_010534.json`): 32 of 32 fixtures and 6 of 7 objects differ (the optional `RISER` box isn't in the patch). The object address from `ToAddr`, `Set Stage 1.2.10.3.2 …`, returned `Illegal object`.
- **`positions` dry run, v0.2.1** (`WOT_tools_positions_20261203_011409.json`): the address built from `CmdlineIndex()`, `Set Stage 1.2.9.2.1 Property "PosY" "-2.100"`, returned `OK` and changed nothing. Changes waiting: X spread over the deck on all 32 fixtures, Y −1 / −3 on the riser and floor units, Z on the washes (5.8 → 5.6), the LX VDOs (6.2 → 6.1) and the riser and floor heads; `Box 1` to 10 × 6 × 0.8 m at (0, −3, 0.4); the five truss segments to Z 5.8. `Box 1#2` (2 × 2 m at Y −15, front of house) is left alone.
- **`positions apply`, v0.2.1** (`WOT_tools_positions_20261203_011646.json`, Martin confirmed in onPC): 84 Set commands under one undo (`WOT positions stavanger`): 74 for the fixtures, 10 for the deck and truss. 0 failed, every value read back at its target, nothing else in the patch changed.
- **Check:** a fresh dry run (`WOT_tools_positions_20261203_011658.json`) reads 0 of 32 fixtures and 0 of 6 objects off target.

## WOT_Tools layouts (v0.3.0, 2026-12-03 01:26)
- **`layouts` dry run** (`WOT_tools_layouts_20261203_012641.json`): ALL 13 to move and 51 to add, WASH 8 to move, SPOT 5, STROBE 12 to move and 3 to add (302 and its parts), BLINDER 36 to move, PLATE 36 to add. The syntax check `Set Layout 1.3 Property "PosY" "95"` returned `OK` and changed nothing. Left alone: the dummy 206 and `QUANTUIM` (no FID) in ALL and SPOT.
- **`layouts apply`** (`WOT_tools_layouts_20261203_012800.json`, Martin confirmed in onPC): 600 commands under one undo, 0 failed. 90 Assigns added every missing fixture and part (a fixture's parts don't come along with it); every element read back at its target; nothing else changed.
- **Check:** a fresh dry run (`WOT_tools_layouts_20261203_012815.json`) reads all 164 elements in place. Only the left-alone 206 and `QUANTUIM` overlap anything (301's spot in ALL).

## WOT_Tools layouts v0.5.0 dry run (2026-12-03 11:00)
- **What changed in the tool:** dummies get a half-width element right beside their centre unit (206 by 204, 306 by 302), and elements named in `layout_view.remove` (QUANTUIM, in ALL and SPOT) are deleted by the apply.
- **Dry run** (`WOT_tools_layouts_20261203_110013.json`): 206 to move (ALL, SPOT), 306 and its parts to add (ALL, STROBE), QUANTUIM to delete (2). The element syntax check passed (`Set Layout 1.1 Property "PosY" "-25"` → OK).
- **Not applied:** it would also move 47 elements that were rearranged in onPC after the 01:28 apply: the BLINDER view (rows 100 apart instead of 200), the STROBE view (shifted about 13 units) and SPOT 201/202 (Y −150). Waiting for Martin.
- **Why they were rearranged:** Martin moved the rows closer by hand, because the single-role views used all six bands of ALL and needed scrolling. Now a rule: each view spaces only the bands it shows (`tools/rig.py`).
- **Dry run with that rule** (`WOT_tools_layouts_20261203_110319.json`): ALL unchanged apart from 206, 306 (+ parts) and QUANTUIM; the single-role views (WASH, SPOT, PLATE, STROBE, BLINDER) move to rows 100 apart, centred. 102 to move, 6 to add, 2 to delete.
- **Apply, 2026-12-03 11:05** (`WOT_tools_layouts_20261203_110553.json`, Martin confirmed in onPC): 181 commands, every move and add read back at its target, nothing else changed. The 2 deletes were refused: `Delete Layout 1.13 /NoConfirmation` and `Delete Layout 4.7 /NoConfirmation` → `Not allowed`. The manual (2.5) documents no command-line removal of a layout element, only the minus tool in the layout window.
- **Check dry run, 11:06** (`WOT_tools_layouts_20261203_110633.json`): 0 to move, 0 to add, 2 to delete (QUANTUIM in ALL and SPOT). Martin removes those two by hand.

## WOT_Tools groups (v0.3.1–v0.4.2, 2026-12-03 01:33–01:54)
- **Discovery, `gridprobe`** (v0.3.1 `WOT_tools_gridprobe_20261203_013305.json.gz`, v0.3.2 `WOT_tools_gridprobe_20261203_013928.json`):
  - The Lua API reads the selection grid (`SelectionFirst`/`SelectionNext`) but can't write it.
  - The command line can: `Grid x/y` (0-based) puts the next selected fixture in that cell, and the cursor then moves on in X.
  - `Fixture 304.1` / `.2` select the parts: [Beam Strb] / [Beam Plate] on the Atomics, [Beams] / [Backlights] on the VDOs.
  - Calling a group brings back its stored grid, gaps and offsets included (STROBE XY: X 7, 9, 10, 12).
- **`groups` dry run, v0.4.0** (`WOT_tools_groups_20261203_014936.json.gz`): a `+` list of parts (`Fixture 301.1 + 304.1`) is refused with `Object not found`. Single parts and `+` lists of fixtures work. v0.4.1 places every cell with its own `Grid x/y` + `Fixture <id>`.
- **`groups` dry run, v0.4.1** (`WOT_tools_groups_20261203_015029.json`): 45 targets. Nothing stored.
  - 41 groups to change, STROBE ALL new (pool 67), SPOT LX to empty. WASH FLOOR and STROBE LX are already right (empty).
  - All 42 target selections built in the programmer read back exactly as their targets (1380 commands, none refused).
  - 22 groups have no rule and are left alone: BEAM, LEDPAR, FRONT, HAZE, SMOKE, SPOT CENTER LX, row3–5, Group 156.
  - The PLATE groups and COLOR 1/row1 still hold 701–740, so they include the arena lights 701–704 until the apply.
- **`groups` dry run, v0.4.2** (`WOT_tools_groups_20261203_015440.json`): the same result.
  - Oops also undoes fixture selections (manual 2.5, `keyword_oops.html`, when the profile's Oops Selection is on), so a plain run would leave hundreds of oops steps.
  - v0.4.2 puts the check's selections in one oops entry (`WOT groups check (selection only)`).
  - The apply runs its selections, stores, read-backs and final clear under one undo (`WOT groups stavanger`), so one Oops reverts it.

## WOT_Tools groups apply (v0.4.2–v0.4.4, 2026-12-03 07:22–07:32, Martin confirmed in onPC)
- **v0.4.2** (`WOT_tools_groups_20261203_072218.json`): the check passed (42 of 42 selections as planned), but the dialog came back as not OK about a second after it opened. Nothing was stored. The old code didn't record what `Confirm` returned. v0.4.3 records it (`confirm`: value, seconds open) and waits half a second before asking. `Time()` returns seconds with fractions.
- **v0.4.3** (`WOT_tools_groups_20261203_072529.json`): OK after 3 s. Five stores, groups empty before first: STROBE FLOOR, BLINDER RIGHT, BLINDER LX, BLINDER FLOOR, PLATE RIGHT. All read back at their targets. Then it stopped, as designed: the store of PLATE RIGHT also set two group properties.
  - **Preserve GridPositions No → Yes.** onPC switches it on by itself when the selection uses a cell other than 0/0/0. Off removes gaps and offsets to the origin (manual 2.5, `operate_selection.html`). Every grid the tool builds uses `Grid x/y`, so every group it stores gets Yes. The targets have no gaps or offsets, so the groups come back the same either way.
  - **Memory Type Uncompressed → Compressed.** Not documented; onPC sets it both ways (SPOT LEFT went Compressed → Uncompressed in the next run). Content read back exactly.
  - v0.4.4 records these two per group (`storeMade`) and goes on. Every other check stays: content, name, all other properties, and the groups outside the targets.
- **v0.4.4** (`WOT_tools_groups_20261203_073210.json`): OK after 9 s. 38 stores, 0 failed, 0 unexpected changes:
  - 36 groups rewritten
  - STROBE ALL new at 67 (42 cells)
  - SPOT LX emptied with `/Remove`
  - Every group read back exactly at its target, with its name.
  - Store-made changes: Preserve GridPositions No → Yes on 17 groups (LIN, SYM, LX/FLOOR, PLATE, COLOR/row), Memory Type on 3.
- **Check** (`WOT_tools_groups_20261203_073241.json`): a fresh dry run reads all 45 targets as the same. Preserve GridPositions is Yes on every target group except the two empty ones (WASH FLOOR, SPOT LX). The 22 groups with no rule are untouched.
- **Undo:** the stores are two oops steps named `WOT groups stavanger` (07:25, 5 groups; 07:32, 38 groups). Each run's check, the check run at 07:32:41, and any selections made by hand in between are oops steps of their own (selection only). Reverting everything takes Oops back through all of them.
- **Not done by the tool:** recipes are not re-cooked, and MAtricks are unchanged. The PLATE XY effects were built for 40 units; the rules engine adapts them.

## WOT_Tools groups: BLINDER/PLATE SYM order (2026-12-03 10:16)
- **Why:** BLINDER SYM and PLATE SYM were built as 4 × 3 grids. Martin's order goes in as BLINDER `sym_order` in `rules.yaml`: 407, 403, 404, 408, 412, 411, 410, 409, 405, 401, 402, 406, a loop from the centre riser in which every pair (1st/12th, 2nd/11th, …) is a mirror image. `tools/rig.py` now warns about any SYM order that isn't a mirror.
- **`groups` dry run** (`WOT_tools_groups_20261203_101648.json`, over OSC): 45 targets, 43 same, 2 to change (30 BLINDER SYM, 26 PLATE SYM). Both selections built as their targets. Nothing stored.
- **`groups apply`** (`WOT_tools_groups_20261203_101759.json`, Martin confirmed in onPC): 2 stores under one undo (`WOT groups stavanger`), 0 failed, 0 unexpected changes, no store-made property changes. Both groups read back at their targets.
- **Check** (`WOT_tools_groups_20261203_101807.json`): a fresh dry run reads all 45 targets as the same.

## WOT_Tools groups: SYM clockwise by rule (2026-12-03 10:47)
- **Why:** the grid conventions (`docs/conventions.md`) make every SYM group clockwise as seen from FOH, derived by `tools/rig.py` instead of a fixed list. The rule reproduces the VDO loop applied at 10:17.
- **`groups` dry run** (`WOT_tools_groups_20261203_104745.json`, over OSC): 43 same, 2 to change: 20 WASH SYM (105, 106, 107, 108, 101, 102, 103, 104) and 22 SPOT SYM (206, 202, 205, 203, 201, 204). Both selections built as their targets. Nothing stored.
- **`groups apply`** (`WOT_tools_groups_20261203_104919.json`, Martin confirmed in onPC): 2 stores under one undo (`WOT groups stavanger`), 0 failed, 0 unexpected changes. Both read back at their targets.
- **Check** (`WOT_tools_groups_20261203_104924.json`): all 45 targets the same.

## Findings
- **Patch matches the rules:** all 32 role FIDs have the right type, mode and DMX address; the dummies 206 and 306 are unpatched.
- **Dummies are the role's own type** (Viper / Atomic 3K LED, no DMX), not the Dummy fixture type from the stage map.
- **Type change keeps preset data (2.5.1.1):** Mini-B 65, MAC Viper Profile 83, VDO Atomic Bold 13 presets now have values. Lost: only the two wash presets `Beam` / `eye candy blue` and `eye candy amber` (Spiider-only attributes).
- **Copy-paste clones show data and group membership:** 107/108 got 24 presets each and are in the WASH groups; 405–412 are in the BLINDER groups.
- **Strobes:** 302 and 306 are new fixtures (not pasted), so they have no data and are in no group. The old 302 is now 303, the old 303 is 304 and the old 304 is 305. Strobe presets are global (one fixture per type, now 304), so presets are fine; stored cue values of the old strobes follow their new FIDs.
- **701–704 are now `PL-1` arena lights** (mode 8 bit, DMX 1.070–1.105): out of scope, Martin handles them (`out_of_scope` in the rules, 2026-12-03). 705–740 are unchanged and unpatched.
- **3D positions (before the apply):** spots and strobes sat in FID order on one line (302 and 306 at 0/0/0), so all 32 role FIDs were off their targets. Set from `space3d` in the rules by `WOT_Tools positions apply`, 2026-12-03 00:54. The group builder takes positions from `rules.yaml`, so they only matter for the visualiser and the layouts.
- **Groups:** before the group builder, 25 groups plus STROBE ALL broke the group rules of 2026-12-03, which also check LEFT/RIGHT by side (`patch-check.md`). For example, STROBE LEFT/RIGHT held a strobe from the wrong side, because renumbering moved the old 302 to 303, on the right. `WOT_Tools groups apply` rebuilt all 43 groups from the rules, order and grid included (done 2026-12-03 07:32, above). `patch-check.md` predates it; the next inventory run will show it.

## 2026-12-03 late morning: 302 strobe values, LEFT/RIGHT tiers, subfixture groups
- **302 values** (`strobes`, details in `../../strobes.md`): read 111503; dry run 111805; first apply 112231 stored 302.2 R/G/B 0 (RGB At is inverted on the Atomic plate; probes 112333, 112403); fixed by copying from 301.2 (dry run 112446, apply 112816: 302.2 white, 0 mismatches, no other stored part changed).
- **LEFT/RIGHT = floor/riser** (Martin): dry run 112537, apply 113940 (the confirm dialog stood open 11 minutes): 4 stores, 0 failed, nothing else changed. STROBE LEFT 304, 305; STROBE RIGHT 301, 302, 306, 303; SPOT LEFT 203, 204, 206, 205; SPOT RIGHT 201, 202.
- **Subfixture groups** (Martin: names STROBE BL / BOLD BL, pool = parent + 72): dry run 114002 (16 new, 0 change, 0 skipped), apply 114430: 16 stores, 0 failed, nothing else changed.

## Inventory refresh, 2026-12-03 11:56
- **File:** `WOT_inventory_20261203_115613.json.gz` (WOT_Inventory v0.2.1, group grids read). Check: `patch-check.md` (rewritten).
- **Patch:** 32 of 32 fixtures as the rules (type, mode, DMX); 701–704 out of scope.
- **Groups:** 44 rule groups match, STROBE ALL exists, and the 16 subfixture groups (STROBE BL / BOLD BL) match the rules cell for cell. `check_patch.py` now applies `row:` and checks `group_mirrors`.
- **Recipe lines:** 1072, as in the baseline inventory (the 1060 in CLAUDE.md came from WOT_RecipeReport, which counts differently).
- **3D:** the 10 floor units (203–206, 304, 305, 409–412) sit at Y −1 instead of the rules' −3, and 206 is rotated 0 / 86 / −9. They were at target after the 01:16 apply, so they were moved in onPC since. Waiting for Martin.
- **Floor depth kept at −1** (Martin, 11:57): `space3d.rows.FLOOR` −3 → −1. Positions dry run 115810 (v0.6.5): 31 of 32 fixtures and all objects at target; only dummy 206's rotation differs (0 / 85.97 / −9.33, target 180 / 0 / 180).
- **206 rotation reset** (12:02, `WOT_tools_positions_20261203_120214.json`): 3 commands, 0 failed; 206 reads back 180 / 0 / 180, nothing else changed. All 32 fixtures and 6 objects at target (RISER box not created yet).

## Final state, 2026-12-03 16:06
- **File:** `WOT_inventory_20261203_160604.json.gz`: 583 sequences (218 Default, 357 STUNT-BUTTONS, 7 OFF PROTECT, 1 IMPORT), 83 groups, 1164 recipe lines. Two runs at 15:58 were discarded: they ran at the same time and each holds everything twice.
- **Patch check** (`patch-check.md`, rewritten): 0 patch problems, 0 fixtures off their 3D target.
- **Rules** (`recipes-dryrun.md`, `recipes-plan.json`): 0 planned line changes; the 4 new bumps (BLIND G3 5121, COL STR G3 5087, BLIND L/R 5122, COL STR L/R 5088) exist; WASH STUNT PT GROUPS has cues 0–7 (cue 8 removed).
- **Preset coverage** (`tools/preset_coverage.py`): 43 flagged lines (51 in the base show). All but two are recipe-based phaser presets with no stored data per type, flagged for every type in the base show too. Real gaps, left for Martin: Beam 'SHUTTER FAST' (VDO) and Color 'SEA GREEN' (Mini-B).
- **Left by hand:** `../../adaptation-checklist.md`, section 6.

