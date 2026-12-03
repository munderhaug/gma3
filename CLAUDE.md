# CLAUDE.md – gma3 show tools

## What this repo is
Tools for adapting a touring grandMA3 show to a different rig at each venue. The work covers groups, recipes, phasers/MAtricks, bumps and colour per role. The goal is a rules-driven workflow:

1. **Inventory:** read the show and list everything.
2. **Rules:** describe the venue's differences in one rules file.
3. **Dry run:** show exactly what would change.
4. **Apply:** make the changes in onPC, wrapped in an undo.
5. **Verify:** check the result.

It should work across the whole show file and at every future venue, not as one-off fixes.

- User: Martin, lighting designer and programmer touring the "WOT" show.
- Software: grandMA3 **onPC 2.5.1.1** on macOS (Mac mini, Apple silicon).
- Show file: the base show is `WOT CLEANUP2.show` (with a space). Plugin test runs use the copy `WOT CLEANUP2 TEST`.
- The current venue is **Stavanger**: `venues/stavanger/`. Patched show: `WOT CLEANUP2 Stavanger` (patched by Martin 2026-12-03). New venues get their own folder under `venues/`. FIDs 701–704 are now arena lights (PL-1): out of scope, Martin handles them (`out_of_scope` in the rules).

## Hard rules
- **Never write or patch `.show` files directly.** The binary format is only partly understood (`docs/showfile-format.md`). The tools in `tools/showfile/` are read-only.
- **All changes happen inside onPC, through Lua plugins or commands, on a copy of the show.** Never touch a live console session.
- **Every plugin that changes anything:**
  - defaults to `DRY_RUN = true`, and in that mode only reports
  - wraps its changes in one undo (`CreateUndo` + `Cmd(cmd, undo)`), so the user can oops it
  - writes a JSON report of what it did
- **grandMA3 2.5 syntax only, never grandMA2.** Variables in Lua: `SetVar(UserVars(), name, value)` / `GetVar(...)`, or `GlobalVars()` / `PluginVars()`. There is no `SetUserVariable` function in the 2.5.1.1 API (checked in HelpLua). Boolean property values are `"Yes"`/`"No"`.
- **Check every Lua API call** against `docs/lua-api/grandMA3_lua_functions.txt`, the output of `HelpLua` on the user's onPC. If that file is missing, ask the user to run `HelpLua` in onPC and copy the file into the repo before writing plugin code. Don't invent API functions or property names: if unsure, write a discovery step (`:Dump()`, `pcall(h.Get, h, "Prop")`) first.
- **Address show objects by name** (`Group "WASH XY"`, `Preset 4."AMBER"`), not pool number, wherever possible. Pool numbers moved between versions (in 2.5 the Shapes data pool index changed).
- **Lua runs on the UI thread.** Avoid long blocking loops and synchronous `Cmd()` floods. Batch the work and yield where possible.
- **OSC commands (`tools/ma3cmd.py`) only on the onPC copy, never on a live console.** onPC's OSC Receive Command is on only while the tool is used, and is turned off afterwards. The tool only sends to loopback. Say which commands you send before sending them.
- **Inferred vs verified:** facts marked *inferred* in the docs came from decoding the show file. Confirm them in onPC (via the report plugin) before building on them.

## Verified object model (onPC 2.5.1.1, WOT_RecipeReport run 2026-12-02)
Full dump: `venues/stavanger/reports/recipe-property-dump.md`. CSV: `venues/stavanger/reports/WOT_recipe_report.csv`.

- **Tree:** `DataPool().Sequences` → sequence → cue → part → recipe line. Path example: `Sequences/40 'red'/1 '<cue>'/0 '<part>'/1 '<line>'`.
  - Cue `No` is stored ×1000: `Cue 1000` is cue 1.
  - Part `No` reads empty. Use `Index()` for parts.
  - Preset recipes: `dp.PresetPools` → pool → preset → recipe line.
- **Classes:** `StandardRecipe` and `PhaserRecipe`. `MAtrick` for MAtricks pool objects.
- **Counts:** 214 sequences and 1060 recipe lines. 687 lines are in sequences (635 standard, 52 phaser); 373 are in presets (362 phaser, 11 standard).
- **Recipe line name:** `[<group no> '<group>'/<preset no> '<preset>']`. It has no `NO` property.
- **Content properties:** `SELECTION` (group, e.g. `1 'WASH LIN'`), `SELECTIONMODE`, `PRESET` (e.g. `2 'Position'.24 'SATELITT SENTER'`), `MATRICKS` (pool object reference), `FILTER`, `GENERATOR`, `VALUES`, `ENABLED`, `SELECTIONFROMVALUE`.
  - Read only: `EMPTYLASTCOOKING`, `FAILEDCOOKEDPART`. Use these for the cook report.
- **Timing on the line, per axis:**
  - `SPEEDX/Y/Z`, e.g. `"60.00 BPM"`
  - `PHASEX/Y/Z`, e.g. `" 0.00°"` (leading space)
  - `FADEX/Y/Z`, e.g. `"0.00"`
  - `DELAYX/Y/Z`, e.g. `"0.00"`
  - Plain `Speed`/`Phase`/`Fade`/`Delay` do not exist, so those CSV columns are empty.
- **Inline MAtricks on every recipe line** (the same set as a pool `MAtrick`):
  - `XBLOCK`, `XGROUP`, `XWINGS`, `XWIDTH`, `XSHUFFLE`, `XSHIFT` (and Y/Z). An unset value reads as the string `"None"`.
  - Inversion and alignment: `XINV`/`XINVB`/`XINVG`/`XINVW`, `INVERTSTYLE`, `INVERTX`, `ALIGNRANGEX`
  - Layer ranges: `FADEFROMX`/`FADETOX`, `DELAYFROMX`/`DELAYTOX`, `SPEEDFROMX`/`SPEEDTOX`, `PHASEFROMX`/`PHASETOX` (and Y/Z)
  - Relative flags: `RELATIVEFADE`/`RELATIVEDELAY`/`RELATIVEPHASE`/`RELATIVESPEED`, `RELATIVE`
  - Other: `PHASERTRANSFORM`, `SPEEDMASTEROVERRIDE`, `DOSHUFFLE`, `HASANYMATRICKSDATA` (read only)
- **Width in practice:** most effect width sits inline on the line, not in pool MAtricks. 148 sequence lines set XGroup/XWings inline. Only 6 sequence lines (and 30 preset lines) reference a pool MAtricks.
  - Most common in sequences: XGroup 3 + XWings 2 (47 lines), XGroup 6 (34), XGroup 4 (24), XGroup 4 + XWings 2 (15).
- **MAtricks pool:** 16 objects. Non-default X values: `STUNT BUMP` (XGroup 4, XWings 2), `SYM CIRCLE`, `MIDT TO OUT` and `OUT TO MID` (XWings 2), `X=0-360` (PHASEFROMX 0°, PHASETOX 360°).
  - `WASH STUNT PT` and `SPOT STUNT PT` live in data pool `STUNT` (verified by the inventory: XGroup 6, XWings 2).
- **Group names with non-breaking spaces** (U+00A0), written here with `⍽` for the NBSP. There are 15 (baseline inventory): BEAM⍽LIN/GRID/XY/SYM/LEFT/RIGHT, BLINDER⍽LIN/LEFT/RIGHT, FRONT⍽LX/SIDE, PLATE⍽LEFT/RIGHT, STROBE⍽LEFT/RIGHT. Other groups, e.g. `BLINDER XY`, use a normal space. Normalise the NBSP when comparing names (`docs/workflow.md`), but write names back exactly as stored. In Lua the NBSP is `"\u{00A0}"` (UTF-8 `\xC2\xA0`).
- **Lua API notes (HelpLua 2.5.1.1):**
  - `Get(h, prop[, Enums.Roles.x])` always returns a string when a role is given.
  - `PropertyCount`/`PropertyName`/`PropertyType`/`PropertyInfo` let a plugin dump every property generically.
  - Output: `ExportJson(file, table)`, `GetPath(type, create)`, `CreateDirectoryRecursive`.
  - Batching: `Timer(fn, delay, count)`, plus `StartProgress`/`SetProgress`.
  - Lookup: `GetPresetData(preset)`, `GetReferences`/`GetDependencies`, `ToAddr(h, true)`.
  - `Set(h, prop, value)` takes no undo handle. Property changes go through `Cmd('Set … Property "<prop>" "<value>"', undo)`, so they land in the run's undo. `Confirm(title, message)` returns a boolean.
  - `Cmd()` returns `"OK"` in 2.5.1.1, although HelpLua says 'Ok': compare without case. Verified 2026-12-03 with `WOT_Tools`: `Plugin "<name>" "<argument>"` passes the argument to `main(display, argument)`; `Set Fixture <fid> Property "PosY" "<value>"` is accepted; `SelFix Sequence <n> Cue <c> Part <p>` selects a part's fixtures. `Set Fixture <fid> Property "PosX"/"PosY"/"PosZ"/"RotX"/"RotY"/"RotZ" "<value>"` changes the patch's 3D position from the command line, inside `Cmd(cmd, undo)`, without entering the Patch (read back). `ToAddr(part, false)` gives `Sequence 37.1000.0` (cue ×1000), so build the explicit address from it.
  - **Scene objects without an FID** (stage deck `Box 1`, truss segments; class `Fixture` under `Stage 1` → `Fixtures` → `9999-MISC` → `3D`): `ToAddr` gives `Stage 1.2.10.3.2`, one too high on every `Fixture` level, and the command line refuses it (`Illegal object`). Build the address from `CmdlineIndex()` of each level from the Stage down: `Set Stage 1.2.9.2.1 Property "PosY"/"PosZ"/"ScaleX"… "<value>"` sets the object inside `Cmd(cmd, undo)` and changes nothing else (verified 2026-12-03: `positions apply`, read back). `FromAddr` returns nil for that form.
  - **Layouts:** `DataPool().Layouts` → layout → `Element`. Properties: `OBJECT` (fixture or part), `ID` (the FID, or `304.1` for a part), `POSX`/`POSY`, `WIDTH`/`HEIGHT` (50 × 50 by default), `ASSIGNTYPE`. `POSY` grows upwards (checked in onPC). Command address of an element: `Layout <no>.<CmdlineIndex()>`: `Set Layout 1.3 Property "PosX"/"PosY"/"Width"/"Height" "<value>"` works under `Cmd(cmd, undo)`. `Assign Fixture <fid> At Layout <no>` adds one element; `Delete Layout <no>.<index>` is refused (`Not allowed`, 2026-12-03), and the manual documents no command-line removal (only the minus tool in the layout window); a fixture's parts don't come along, so add each part too (`Assign Fixture 302.1 At Layout 10`). Verified 2026-12-03 (`layouts apply`, read back). Layout names repeat (2 and 35 are both WASH): pick layouts by number and check the name.
  - **Selection grid and groups** (verified 2026-12-03, `gridprobe` and the `groups` dry run):
    - The Lua API only reads the grid: `SelectionFirst`/`SelectionNext` return index, x, y, z.
    - `Grid x/y` (0-based) sets the cell for the next selected fixture; the cursor then moves on in X.
    - `Fixture 304.1`/`.2` select parts (Atomic: [Beam Strb]/[Beam Plate]; VDO: [Beams]/[Backlights]). Several subfixtures can share a cell: the BLINDER groups hold the VDO and both parts in one cell.
    - A `+` list of parts is refused (`Object not found`); `+` lists of fixtures work.
    - `Group <no>` brings back the stored grid, gaps and offsets kept.
    - Oops also undoes fixture selections when the profile's Oops Selection is on (manual 2.5, `keyword_oops.html`). A tool that selects sends its selection commands under an undo too (`Cmd(cmd, undo)`, as in the manual's `CreateUndo` example), so one Oops still reverts the run.
    - Group store options (manual 2.5): `/Overwrite`, `/Merge`, `/Remove`, `/GridMergeMode`. Grid transforms: `Grid "RemoveGaps"`, `Grid "Transpose"`, `Grid "Flip" "X"` and more (`selection-grid-tool-bar.html`).
    - A store sets two group properties itself (verified 2026-12-03, `groups apply`). `PRESERVEGRIDPOSITIONS` becomes Yes when the grid uses a cell other than 0/0/0: onPC switches it on, and off removes gaps and offsets to the origin (manual 2.5, `operate_selection.html`). `MEMORYTYPE` (Compressed/Uncompressed) is undocumented and set by onPC both ways. Compare group content by recalling the group, not by these properties. `Store Group <no> /Overwrite` keeps the name and every other property; `/Remove` with the group's own selection empties it.
    - **MAtricks count empty grid columns** (verified 2026-12-03, gap check): with X Group 3 on cells at X 0, 2, 3, 5, step X 1 lights columns 0 + 3, X 2 is dark, X 3 lights 2 + 5. Next steps from no step to X 1 and wraps from the last step to X 1. `Set Selection MAtricks "<prop>" <value>` and `Reset Selection MAtricks` are the command forms (manual 2.5, `keyword_matricks.html`).
    - `Confirm()` once came back not OK about a second after it opened (2026-12-03 07:22, cause unknown), so `WOT_Tools` records the value and the seconds the dialog was open. `Time()` returns seconds with fractions.
  - **MAtricks Width and Block** (verified 2026-12-03, `WOT_Tools cuelit`): Width w steps like Group w (column modulo); Block b + Group 2 on 8 units gives halves; Wings 1 is stored as None. `cuelit` reads what each cue part lights: select, `At Sequence n Cue c Part p`, read the programmer, ClearAll.
  - **Reading cue values** (verified 2026-12-03, `WOT_Tools strobes`): select the fixtures, `At Sequence <n> Cue <c> Part <p>` (accepted, not in the manual) loads the part's values into the programmer, then `GetProgPhaser(ui, false)` reads them per UI channel (`mask_active_value` ≠ 0 marks a value, step 1 `absolute` holds it). A selected Atomic lists only its parent (Control/Effects channels); its parts are children of class `SubFixture` (`Fixture 301.1`), each with its own UI channels. End with `ClearAll`.
  - **Recipe lines and cues from the command line** (verified 2026-12-03, `bumps probe` on WASH 4 BUMP, read back, restored): `Set Sequence <n> Cue <c> Part <p>.<line> Property "X" "<v>"`, where `<p>` is the last number of the part's ToAddr (`Sequence 5031.1000.1` → part 1) and `<line>` is the line's `CmdlineIndex()`; it changes only that line. `Copy Sequence <n> Cue <c> At Sequence <n> Cue <new> /NoConfirmation` copies a cue with its lines; `Delete Sequence <n> Cue <c> /NoConfirmation` deletes one. `Copy Sequence <a> At Sequence <b> /NoConfirmation` copies a whole sequence to a free pool number (appearance, cues, lines) and `Label Sequence <n> "<name>"` renames it (verified 2026-12-03, `newbumps apply`). In rules.yaml never use the key `no` (YAML reads it as false): use `seq`.
  - **Colour on the Atomic 3K Beam Plate:** `Attribute "ColorRGB_R" At 100` gives R 0 (inverted) and pulls in the other colour channels (2026-12-03). Copy values instead: load the donor (`At Sequence … Cue … Part …`), then `Fixture 302.2 At Fixture 301.2` (verified).
  - **Colour values from Lua** (verified 2026-12-03, `colourprobe`): typed `Attribute "ColorRGB_R" At v` reads back (GetProgPhaser and preset data) as 100 − v on every type tried; type 100 − target. `SetProgPhaserValue` changes nothing. The VDO's CTC Kelvin function can't be reached (typed At stays in "CTC Disable"). `Store Preset 4.<n> /Global /Merge` adds a type's values and keeps the others (verified, vdocolour apply 15:01).
  - **Moving an existing line to another group** (verified 2026-12-03 15:28, `recipes apply`): `Assign Group <n> At Sequence <s> Cue <c> Part <p>.<line>` keeps the line's preset (read back) and the line name follows; whether it keeps the MAtricks is not recorded yet (the apply sends every target after it; v0.11.0 reports the values right after the Assign) (`[29 'BLINDER XY'/11 '100']`). A part's Command can be set with Lua `part:Set("Command", …)` on a part created in the same undo (verified with `stuntgroups` v0.11.0).
  - **New recipe lines** (verified 2026-12-03, `colourlines probe`): `part:Append("StandardRecipe", undo)` adds a line inside the undo; `Assign Group <n> At Sequence <s> Cue <c> Part <p>.<line>` and `Assign Preset <pool>.<n> At …` set it (a `Set … Property "Selection"/"Preset"` returns OK or Failed and changes nothing); `part:Delete(line:Index(), undo)` removes it.
  - **Plugins that yield stall while onPC is in the background** (2026-12-03 15:47–15:58): `WOT_Inventory` (coroutine.yield every 50 objects) didn't finish until onPC got focus, while the non-yielding help tool ran at once. Don't resend a run that hasn't reported: two runs at once share the plugin's module tables and both reports hold everything twice (discarded, `ma3-show-tools/discarded/`). Bring onPC to the front instead.
  - The loaded show's name isn't exposed (ShowData's `NAME` is `ShowData`). Confirm the show from its data instead (patched FIDs, fixture names).
- **Random generators:** 48 lines use `GENERATOR`/`VALUES` = `Random 3 'RND FAST'` (also RND MED/SLOW). A plain `Get` on them prints `Could not resolve object address`; `Get(h, prop, Enums.Roles.Display)` reads them cleanly.
- **Display role caveat:** `Get(..., Enums.Roles.Display)` turns `PRESET` into just the preset name (`SATELITT SENTER `). For addresses, use `ToAddr` on the handle from a plain `Get`.
- **Patch API (verified):** `GetSubfixtureCount`/`GetSubfixture(i)`, `GetUIChannels(i)` → UI indices, `GetAttributeByUIChannel(ui).name`. `GetPresetData(p, false, true)` is keyed by UI channel, plus the meta keys `by_fixtures` and `count`. Atomic parts (`[Beam Strb]`) have no FID: use the parent fixture's (`h:Parent()`).
- **Global presets** store one fixture per fixture type. Unpatched FIXTURE BANK fixtures hold the values for other types.
- **Data pools:** Default, STUNT-BUTTONS (357 sequences), STUNT (MAtricks), OFF PROTECT, IMPORT.
- **Baseline:** `venues/stavanger/reports/baseline/` holds the inventory of the unpatched show (gzipped JSON plus a summary).
- **Patched (Stavanger):** `venues/stavanger/reports/patched/` (inventory, `patch-check.md`, findings). Verified in 2.5.1.1: a fixture type change keeps preset data (only attributes the new type lacks are lost), and copy-paste in the Patch clones preset data and group membership.
- **Plugin state persists between runs** in one onPC session, even after `ReloadAllPlugins` (unless the file changed). Reset all module-level tables at the start of `main()`.

## Paths on the user's Mac
| What | Path |
| --- | --- |
| onPC library | `~/MALightingTechnology/gma3_library/` |
| Plugin files (installed components) | `~/MALightingTechnology/gma3_library/datapools/plugins/` |
| Show files | `~/MALightingTechnology/gma3_2.5.1/shared/shows/` |
| Backups | `~/MALightingTechnology/gma3_2.5.1/shared/backups/` |
| Plugin reports (convention) | `~/MALightingTechnology/gma3_library/ma3-show-tools/` |

Start Claude Code with library access: `claude --add-dir ~/MALightingTechnology/gma3_library`.

## Dev loop (see `docs/workflow.md`)
1. Write or edit the plugin in `plugins/`. Regenerate its GENERATED blocks with `tools/rig.py`, check the syntax with luaparser (`docs/workflow.md`), then copy it into `gma3_library/datapools/plugins/`. New tools go into `WOT_Tools` as a new argument, so Martin imports a plugin only once.
2. Run `ReloadAllPlugins` and the plugin: either the user does it in onPC, or Claude sends it with `python3 tools/ma3cmd.py 'ReloadAllPlugins' 'Plugin "<name>"' --wait <report glob>` (OSC, see `docs/workflow.md`; Receive Command must be on in onPC).
3. The plugin writes JSON or CSV to `gma3_library/ma3-show-tools/`. Read it, compare it with the rules, and report.
4. Iterate. Commit plugins, rules and reports to git.

## Show conventions (details in `docs/conventions.md`)
- **Roles and FID ranges:** WASH 1xx, SPOT 2xx, STROBE 3xx, BLINDER 4xx, FX 5xx, BEAM 6xx, LEDPAR/PLATE 7xx.
- **Group families per role:** LIN, GRID, XY, SYM, LEFT, RIGHT, LX, FLOOR, plus COLOR 1/2 and row1–5. Keep group numbers and names stable: the recipes depend on them.
- **Programming is recipe-based:** 687 recipe lines in sequences (verified), written as `[group/preset]`. Cues follow groups, so a rig change is mostly patch, groups, presets, then cook.
- **Design width:** effects were tuned for the base counts: WASH 6, SPOT 6, STROBE 4, BLINDER 4, PLATE 40. When a count changes, the MAtricks values (Groups/Wings/Block) and the speed must be adapted per effect (see below).
- **Dummy rule:** a role with a centre unit gets a dummy (fixture type Dummy, no DMX) beside the centre unit by position, so mirrored effects see an even count.
- **FID numbering:** within a role, riser units first, then floor, each tier left to right; the dummy takes the next FID after the real units (SPOT 206 beside centre 204, STROBE 306 beside centre 302). Layout and patch: `venues/stavanger/rig.md`, `stage-map.png`.
- **Group order:** by stage position, never by FID, seen from FOH (column 1 left). LIN is one row in X order. XY and GRID are dense X × Y grids with the rows LX / riser / floor. SYM is clockwise: mirror pairs, right half first. One grid per fixture type, no gaps, dummies in their own cell. Details: `docs/conventions.md` (Selection grids and group order).
- **3D positions:** made from the rules (`space3d`) by `tools/rig.py`. The stage is 10 × 6 m, its deck top 0.8 m from the ground. X = (column − 9) × 10/17 m, so the 17 stage-map columns span the deck and X 0 is the centre. Y (depth): LX 0 (the deck's back edge), riser −1, floor −1 (moved from −3 by Martin, kept 2026-12-03). Z: riser top 1.8, LX truss 5.8 (washes hang at 5.6, the LX VDOs sit at 6.1). The deck (`Box 1`, 10 × 6 × 0.8 m) and the truss height are set by name (`space3d.objects`). Rotations follow the base show: hanging heads 0/0/180, standing heads 180/0/180, Atomics 90/0/180, VDOs −90/0/0.
- **Layout views:** the plot's front view, generated from the same rig model (`venues/stavanger/layout-plan.md`).
- **Colour per role on shared fixtures:** when one fixture covers two roles, each role's cues set colour explicitly. Current case: VDO beams play WARMWHITE (Preset 4.20) as BLINDER and other colours as PLATE.

## The effect-width problem (key design problem)
- On 6 washes, Groups 3 + Wings 2 gives 3 even steps. On 8 washes the equivalent is **Groups 4 + Wings 2**: 4 even steps of 2 units.
- The phaser cycle time is fixed, so each step gets shorter: 3/4 of its old length.
- Effects locked to the step need **speed × 3/4**. Effects locked to the bar or cycle keep their speed.
- Squeezing 8 units into 6 grid columns was rejected: it creates uneven 2/4/2 steps.
- This must be handled by rules for every role and every count, not by hand.

## Status and backlog
Done (Dec 2026):
- show reviewed
- venue decisions made (`venues/stavanger/rig.md`)
- read-only show-file inspector written (`tools/showfile/gma3show.py`)
- read-only report plugin written and run (`plugins/WOT_RecipeReport.lua`; output in `venues/stavanger/reports/`, property names above)
- HelpLua output in `docs/lua-api/`
- `WOT_Tools` v0.12.2 (`plugins/WOT_Tools.lua`, plugin slot 4): one plugin, the argument picks the tool: `positions`, `layouts` and `groups` (dry runs), `positions apply`, `layouts apply`, `groups apply`, `layouts dump`, `stored`, `gridprobe`, `strobes` and `strobes probe` (read only), `strobes apply` (gives 302 the donors' stored values: applied 2026-12-03 11:28, inngang cue 1). `groups apply` ran 2026-12-03 07:25 and 07:32. The first run stored 5 groups and stopped when onPC set Preserve GridPositions on a store; v0.4.4 accepts that. Together they made 43 stores: 41 groups rewritten, STROBE ALL new (67) and SPOT LX emptied. 0 failed, every group read back at its target, nothing else changed. A fresh dry run reads all 45 targets as the same. v0.5.0 `layouts apply` ran 2026-12-03 11:05 (dummies beside their centre unit, each view spaces only the bands it shows): 181 commands, all moves and adds at target; a check dry run reads 0 to move or add. The first `layouts apply` ran 2026-12-03 01:28: 90 elements added, 164 at their targets (600 commands, 0 failed, nothing else changed). v0.1.2 ran 2026-12-03 over OSC: `hello`, `stored`, `layouts`, `positions` dry run, then `positions apply` (74 commands, 0 failed, all 32 fixtures read back at target). v0.2.1 adds the scene objects (deck, truss) and the 10 × 6 m stage: `positions apply` 2026-12-03 01:16 (84 commands, 0 failed, all read back, nothing else changed), then a dry run read 0 of 32 fixtures and 0 of 6 objects off target. Reports in `venues/stavanger/reports/patched/`
- `tools/rig.py` (rig model from the rules: units, sides, 3D targets, GENERATED plugin blocks). `tools/check_patch.py` also checks 3D positions and LEFT/RIGHT sides, and skips `out_of_scope`
- Stavanger: strobe analysis (`strobes.md`: no clone, four MAtricks rules) and Layout view plan (`layout-plan.md`)

**Stavanger status (2026-12-03 evening): every tool step is done and read back; what is left is by hand (final inventory `WOT_inventory_20261203_160604.json.gz`: 0 patch problems, 0 planned changes; `venues/stavanger/adaptation-checklist.md`, section 6: save the show, the four new bumps on executors, QUANTUIM out of layouts 1 and 4, SHUTTER FAST (VDO) and SEA GREEN (Mini-B), WARMWHITE trim, play the songs by eye, optional riser).** History of the day:

Now (Stavanger): Martin's 3D review (2026-12-03): spread the rig over the 10 m stage; floor units sat below and behind the deck. `space3d` now models the 10 × 6 m stage, applied 2026-12-03 01:16 (v0.2.1). Martin saves the show and checks the 3D view; for a visible riser, copy `Box 1` in the Patch and name it `RISER` (the next `positions` run sizes it). Layout views before groups (Martin, 2026-12-03), so the groups and the gap check can be checked in the layouts: the layout views are applied (2026-12-03 01:28). Martin checked them in onPC (band order right). Re-applied 2026-12-03 11:05 (v0.5.0): 206 beside 204, 306 beside 302, views compacted. `QUANTUIM` is still in ALL and SPOT: Martin removes it by hand. Groups applied (2026-12-03 07:32, v0.4.4): all 45 targets at the rules' grids; recipes not re-cooked yet. Gap check done (2026-12-03): MAtricks count empty grid columns, so steps over gaps go dark. XY stays dense (Martin, 2026-12-03; reasons in `strobes.md`), so the groups stand. BLINDER SYM and PLATE SYM rebuilt as Martin's mirrored 12-VDO loop (applied 2026-12-03 10:17). Grid conventions written (`docs/conventions.md`, 2026-12-03): from FOH, column 1 left, no gaps, one grid per type, SYM clockwise; `rig.py` now derives every SYM order by that rule (it reproduces the VDO loop), so WASH and SPOT SYM flipped to right-first (applied 2026-12-03 10:49; all 45 groups at target); SPOT SYM keeps dummy 206 (pairs with 204 under Wings; INTRO SIN SANG 4 [07], the one SYM line without Wings, gets a 1/6 gap: rules engine). 302's hand-stored values done (2026-12-03 11:28: only inngang cue 1 lacked one, the Beam Plate white; `strobes.md`). SPOT/STROBE LEFT/RIGHT now hold the floor/riser tiers so every unit plays (Martin; applied 11:39). Subfixture groups STROBE BL * (Atomic plate) and BOLD BL * (VDO backlights) mirror the parents at pool + 72 (`group_mirrors`, applied 11:44; for programming, no recipes). Martin removes QUANTUIM from layouts 1 and 4 by hand. Rotating bumps applied (2026-12-03 12:36, v0.7.1, `bumps apply`): BUMP1 KEYS SANG 3 [07] and WASH 4 BUMP 3 → 4 cues, BUMP2 SHE BANGS [08] and INTRO BUMP LETS GET [08] 3 → 12 (lcm of the role steps); 20 copies, 67 line sets, 0 failed, read back at target. INTRO cue 2.1 (empty, repeats cue 2) kept as a hold cue (Martin: don't delete unless needed). Details: `venues/stavanger/bumps.md`. `WOT_Tools recipes` (v0.8.0) applies the rules engine's plan (GENERATED `recipes` block from `tools/recipes.py --write`): a line changes only while it holds the inventory's value. Dry run 2026-12-03 12:38: 46 lines (strobe-steps 25, strobe-thirds 6, wash-width 9, wash-xy-width 6), 58 property sets, 0 differ, syntax check OK. Applied 2026-12-03 12:42 (`recipes apply`, report 124226): 58 sets, 0 failed, all read back at target, 0 failed cooks; one undo `WOT recipes stavanger`. Speed × 3/4 not applied: `step_locked` is empty until Martin names the step-locked phasers (Circle, Snap ×2, Ramp Down on the wash-width lines). Reviewed one by one in `venues/stavanger/speeds.md` (read-only `WOT_Tools tempo`, v0.8.1: song tempo commands and timecode times). Measure = beats per cycle, step = cycle / groups, so adjust Measure × 4/3, not speed (Snap lines follow the SONG master). Rule `phaser_scaling` (rules.yaml, Martin: "best solution"): washes keep units per step (Group 3 → 4, 6 → 8), step-locked shapes Measure × 4/3, smooth shapes keep their cycle, spots untouched. `WOT_Tools` v0.9.0 dry run 13:01: 19 lines, 25 sets (XGroup, Measure, SpeedX syntax checked), 46 earlier lines same. Applied 2026-12-03 13:08 (report 130818): 25 sets, 0 failed, all read back (Measure shows 2 decimals: 2.67), 0 failed cooks. Wash chases and bumps with an X step (`bumps.md`, read with the read-only `cuelit` tool: Width steps like Group, by column modulo): INTRO BUMPS SANG 4 [07] and PRE INTRO BUMPS [01] become 8-cue single-wash chases (orders `outside_in`, `halves_first_last`), WASH 2 BUMP gets halves (Block 4 + Group 2), and the BLACKOUT CLAP strobe line gets `strobe-steps-width`. Applied 2026-12-03 13:16 (bumps: 4 copies, 27 sets) and 13:21 (recipes: 10 sets), 0 failed; `cuelit` read back every hit as planned (Block 4 + Group 2 = halves, verified; onPC stores XWings 1 as None). Uncovered MAtricks review (`venues/stavanger/matricks-review.md`, fresh inventory 13:26): planner now takes `--baseline` (design values from the base show; a fresh inventory plans 0 changes, no double scaling); every remaining line keeps. BLIND G4#2 (Go cues pressed by hand, no follows) gets Block 3 (Martin): applied 2026-12-03 14:26 (v0.9.4, rule `blind-g4-2-block`, 4 sets, 0 failed); cuelit: press 1 = LX row + riser centre, press 3 = floor row + riser ends, 2 and 4 dark (failed cook `Matricks` on the dark steps, expected). Rules can filter by `sequences`. Whole-show check 2026-12-03 (`venues/stavanger/show-check.md`): the VDO has no values in any Color preset (fix: `vdocolour`, RGB from the SlimPAR, plus new Preset 4.20 WARMWHITE 100/60/20); WARMWHITE lines on 34 blinder parts (`colourlines`, off cues skipped); PLATE XY rows/columns and DANS PÅ BORDET INTRO X 4 → 6 (`recipes`). Applied 2026-12-03 15:01–15:02 (Martin: "send all three"): recipes 48 sets, vdocolour 20 presets, colourlines 34 lines, 0 failed; cuelit read back as planned; Preset cook failures back to the base show's 8. GroupPartlyCooked 63 = the VDO parent fixtures in BLINDER/COLOR groups (no colour channels), not a missing colour. Non-song sequences checked too (show-check.md): stored values cover every unit, pool MAtricks scale, macros hold nothing rig-specific; Stunt Groups 8: not needed (Martin: Groups = unit count is the same as no Group); the cue added 15:28 was removed 15:45 (`stuntgroups apply`, v0.12.2). Blinder/plate bumps (Martin, 2026-12-03): 4-cue bumps = one column per cue (left to right or odd/even), 3-cue bumps = one row per cue top down, no dark cue. Rules `blinder-plate-columns` / `plate-columns` (`steps` rule type in recipes.py: step from the cue's place; optional group switch by `Assign Group`). Applied 15:28 (v0.11.0): BLIND G4#2 → BLINDER XY columns 1, 3, 2, 4 (replaces Block 3), COL STR G4 rows → columns 1–4; 4 assigns, 32 sets, 0 failed; cuelit: every press one column, none dark (`show-check.md`). New 3-row bumps (Martin): BLIND G3 (Sequence 5121, from BLIND G4#2) and COL STR G3 (5087, from COL STR G4), rules `new_bumps`, `WOT_Tools newbumps` (v0.12.0); applied 15:35, 0 failed; cuelit: LX row, riser row, floor row. L/R bumps (Martin): BLIND L/R (5122) and COL STR L/R (5088), like WASH LR BUMP: cue 1 LEFT group, cue 2 RIGHT group (`new_bumps` with `groups`, v0.12.1); applied 15:40, 0 failed; cuelit: left half, right half. Martin assigns all four to executors.

Next, in order:
1. ~~User runs `WOT_RecipeReport`~~ Done 2026-12-02.
2. ~~**Inventory plugin**~~ (`plugins/WOT_Inventory.lua`): v0.2.1 done (v0.2.1 = state reset per run). Patch check: `tools/check_patch.py` (rules vs inventory, plus a baseline diff). The baseline of the unpatched show is in `venues/stavanger/reports/baseline/` (full addresses in `line.refs`, parent FIDs, preset coverage by fixture type). Rerun it on the unpatched copy after any plugin change. Scope: full JSON of groups (with fixture lists and grid positions), recipe lines (group, preset, MAtricks, timing), MAtricks pool, preset coverage per fixture type, and cues with stored values.
3. ~~**Rules engine**~~ done 2026-12-03 for Stavanger: `tools/recipes.py` plans from the rules (always with `--baseline`), `WOT_Tools recipes`/`bumps`/`newbumps`/`colourlines` apply the GENERATED plan under one undo each; a fresh inventory plans 0 changes. Original notes: reads a rules file converted from `venues/stavanger/rules.yaml` to Lua or JSON. Dry run gives a diff report; apply runs under one undo. Offline dry run done 2026-12-03: `tools/recipes.py <rules> <inventory> --baseline <base-show inventory> --out recipes-dryrun.md --plan recipes-plan.json` (always pass `--baseline`) (report and plan in `venues/stavanger/reports/patched/`): 61 planned line changes, 5 check-only rules, and the MAtricks lines no rule covers yet (WASH 35, BLINDER 10, STROBE 4, PLATE 1). Open: 20 of the 24 wash-width lines are 3-hit bumps (Group 4 leaves a fourth pair dark). First rules:
   - wash width: Groups 3 → 4, speed ×3/4 on step-locked effects
   - spot dummy
   - colour per role: an AMBER line added to blinder cues
   - PLATE XY on 4 columns × 3 rows (X steps light a column of 3): Group 4 + Wings 2 leaves X 3/4 dark (COL STR G4 X 3, PLATE G4B#2 X 4, S-PLATE-DIM-FX); Group 3 lights columns 1 + 4 together (KEY BUMPS [07])
   - XY wave width: the WASH XY phasers with Width 12 get Width = unit count (decide the 4 SPOT XY Width 12 lines)
4. ~~**Group and grid builder**~~ done 2026-12-03 07:32: `WOT_Tools groups` (v0.4.4) rebuilds the role groups from the rules' stage-map positions (`groups`, `group_select`; targets by `tools/rig.py groups --inventory <inventory>`), keeping numbers and names. Recipes are not re-cooked by it.
5. ~~**Cook and report**~~ done 2026-12-03: the inventory reads `FAILEDCOOKEDPART` per line; report in `venues/stavanger/show-check.md`.
6. ~~**Preset coverage report**~~ done 2026-12-03: `tools/preset_coverage.py <inventory>`.
7. **Next venue:** copy `venues/stavanger/` as a template (rules.yaml, rig.md), patch, then run the same loop: inventory → `check_patch.py` → `groups`/`positions`/`layouts` → `recipes.py --baseline` → dry runs → applies → cuelit → inventory.

Later, once the venue setup is done as a whole (Martin, 2026-12-03; not before):
- **Role remapping review:** look for lines that would play better on another role's group. First case: the STROBE XY Group 3 lines (PERC1 [07] and the like) moved to PLATE GRID with Group 3, i.e. 3 steps of 4 VDOs top to bottom, in white.
- **Bump groups instead of inline MAtricks:** give each bump step its own group (e.g. a group per hit of a four-hit strobe bump) and point the cue's recipe line at it with no X MAtricks. A new venue then changes group contents, which the rules-driven group builder already does, instead of MAtricks inside cue lists. Fits discrete bumps; phasers and chases keep MAtricks, which scale with the count. Costs: many more groups in the pool, and a one-time conversion of the existing bump lines.
  - Bump groups are derived, never stored by hand: rules in `rules.yaml`, computed by `tools/rig.py`, rebuilt by every `groups` run (plot → role groups → bump groups). Two forms: from a source group + step (`from: STROBE GRID, xgroup: 6, x: 2`, a mechanical conversion of today's lines) or from intent (`from: STROBE LIN, steps: 4, order: left_to_right, skip: centre`; also outer pair, centre, row, half). Convert with the first, switch lines that read wrong to the second. Must scale with the fixture count (Martin, 2026-12-03), so the intent form is the target: the hit count is musical and fixed (cue lines never change), units per hit = units / hits. The rule names order (left_to_right, outside_in, top_to_bottom, fixed random), mirror, centre (skip/include) and a remainder policy for counts that don't divide (leave out, extras to outer or centre hits symmetrically, or wings). The dry run flags every uneven split; none is chosen silently. Compute the step in `rig.py` rather than storing a selection with MAtricks in onPC: groups carry MAtricks properties, so that store may keep the MAtricks instead of the subset (untested).

## Open questions
- ~~Are the older song blocks SYNTH WAVE / GUILTY FINALE (without [07]/[08]) still used?~~ No (Martin, 2026-12-03): only [07]/[08] are used. Leave them in the show, but skip them in the rules engine and in reviews; they hold only stored values.
- ~~The 47 sequence lines with XGroup 3 + XWings 2~~: covered by the wash-width, strobe and phaser rules and the MAtricks review (`matricks-review.md`).
- ~~Does a dummy keep its slot in group grids and MAtricks?~~ Yes: cuelit counts dummy 306 as strobe slot 4 (`matricks-review.md`). The dummies are the role's own type without DMX.
- ~~Do MAtricks count empty grid columns?~~ Yes (verified 2026-12-03, `venues/stavanger/strobes.md`). XY stays dense (decided 2026-12-03).

## Working with the user
- Be concise. Lead with the answer. The user often reads on a phone.
- Show and cue names are Norwegian. Keep them exactly as in the show, non-breaking spaces included.
- Ask before anything that can't be undone. Prefer dry runs and reports.
