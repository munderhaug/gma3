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

## Findings
- **Patch matches the rules:** all 32 role FIDs have the right type, mode and DMX address; the dummies 206 and 306 are unpatched.
- **Dummies are the role's own type** (Viper / Atomic 3K LED, no DMX), not the Dummy fixture type from the stage map.
- **Type change keeps preset data (2.5.1.1):** Mini-B 65, MAC Viper Profile 83, VDO Atomic Bold 13 presets now have values. Lost: only the two wash presets `Beam` / `eye candy blue` and `eye candy amber` (Spiider-only attributes).
- **Copy-paste clones show data and group membership:** 107/108 got 24 presets each and are in the WASH groups; 405–412 are in the BLINDER groups.
- **Strobes:** 302 and 306 are new fixtures (not pasted), so they have no data and are in no group. The old 302 is now 303, the old 303 is 304 and the old 304 is 305. Strobe presets are global (one fixture per type, now 304), so presets are fine; stored cue values of the old strobes follow their new FIDs.
- **701–704 are now `PL-1` arena lights** (mode 8 bit, DMX 1.070–1.105): out of scope, Martin handles them (`out_of_scope` in the rules, 2026-12-03). 705–740 are unchanged and unpatched.
- **3D positions (before the apply):** spots and strobes sat in FID order on one line (302 and 306 at 0/0/0), so all 32 role FIDs were off their targets. Set from `space3d` in the rules by `WOT_Tools positions apply`, 2026-12-03 00:54. The group builder takes positions from `rules.yaml`, so they only matter for the visualiser and the layouts.
- **Groups still to do (25 + STROBE ALL)** with the group rules of 2026-12-03, which also check LEFT/RIGHT by side (`patch-check.md`, regenerated 2026-12-03). STROBE LEFT/RIGHT now hold a strobe from the wrong side: renumbering moved the old 302 to 303, on the right. Group order and grid positions are not checked yet: that is the group builder's job.
