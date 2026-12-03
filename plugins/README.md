# Plugins

| Plugin | Status | Changes the show? | What it does |
| --- | --- | --- | --- |
| `WOT_Tools.lua` | v0.4.4, imported (plugin slot 4) | Only with `apply`: it asks first, then works under one undo | One plugin, several tools: the plugin argument picks the tool (see below). Writes `ma3-show-tools/WOT_tools_<tool>_<timestamp>.json`. |
| `WOT_Inventory.lua` | v0.2.1, run 2026-12-03 | No (clears the programmer selection if you allow group reading) | Full JSON of every data pool: groups with fixtures and grid x/y/z, sequences → cues → parts → recipe lines (non-default properties only), presets with recipe lines and `GetPresetData` coverage keys, the MAtricks pool, and a property schema per object class. Writes `ma3-show-tools/WOT_inventory_<timestamp>.json`. |
| `WOT_RecipeReport.lua` | v1, run 2026-12-02 | No | Lists every recipe line (sequences and presets) with group, preset, MAtricks and Group/Wings/Block. Dumps the properties of one recipe line and one MAtricks object to the System Monitor. Writes `WOT_recipe_report.csv` to the gma3_library folder. |

Planned, in order (see CLAUDE.md):
1. inventory (done)
2. rules engine
3. group and grid builder
4. colour per role
5. cook and report
6. preset coverage

## Run WOT_Tools
**Once:** in onPC, on the copy `WOT CLEANUP2 Stavanger`, import `WOT_Tools.xml` from the library (`gma3_library/datapools/plugins/`) into an empty plugin slot, as for `WOT_Inventory`. New tools come as new arguments, so there's no second import; `ReloadAllPlugins` loads new versions.

| Command | Changes the show? | What it does |
| --- | --- | --- |
| `Plugin "WOT_Tools"` (or an unknown argument) | No | Help: writes a report that echoes the argument it received |
| `Plugin "WOT_Tools" "stored"` | No (changes the programmer selection, then clears it) | Runs SelFix on each cue part with hand-stored values and lists its fixtures |
| `Plugin "WOT_Tools" "layouts"` | One no-op command, under its own undo | Dry run: current vs target per layout element (`layout_view` in the rules), fixtures to add, other elements; a compact list of every element |
| `Plugin "WOT_Tools" "layouts apply"` | Yes: asks first, one undo (`Oops` reverts it) | Adds missing fixtures (`Assign Fixture <id> At Layout <no>`), then moves and sizes the elements, then reads them back. Deletes nothing |
| `Plugin "WOT_Tools" "layouts dump"` | No | Dumps the Layout pool (every element and all its properties) and the Plugin pool |
| `Plugin "WOT_Tools" "groups"` | No (changes the programmer selection, then clears it; one oops entry) | Dry run: each group's content and grid vs the rules (`groups`, `group_select`; targets from `tools/rig.py`). Builds each target selection in the programmer (`Grid x/y` + `Fixture <id>` per cell) and reads it back |
| `Plugin "WOT_Tools" "groups apply"` | Yes: asks first, one undo (`Oops` reverts it) | Stores each group from its built selection (`Store Group <no> /Overwrite`; new: `Store Group <no> "<name>"`; empty: `/Remove`), reads it back right away and stops at the first surprise (content, name or any other group property). onPC's own store changes to Preserve GridPositions and Memory Type are recorded (`storeMade`), not a stop. Groups that are empty now go first. Selections, stores and read-backs share the one undo. Ran 2026-12-03 07:32 |
| `Plugin "WOT_Tools" "gridprobe"` | No (changes the programmer selection, then clears it) | Discovery for the group builder: where `Grid x/y` and part addresses put fixtures in the selection grid |
| `Plugin "WOT_Tools" "positions"` | No-op commands, each under its own undo | Dry run: current vs target 3D position per fixture and per scene object (stage deck, truss). Sets one dummy's PosY, and one scene object's property, to the value it already has, to check the command syntax and find the object address form |
| `Plugin "WOT_Tools" "positions apply"` | Yes: asks first, one undo (`Oops` reverts it) | Sets PosX/Y/Z and RotX/Y/Z of the rig fixtures, and position and scale of the scene objects, to the targets (`space3d` in the rules), then reads them back |

The targets are a GENERATED block in `WOT_Tools.lua`, made by `tools/rig.py` from `venues/<venue>/rules.yaml`.

## Run WOT_Inventory (first time)
1. In onPC, load the copy `WOT CLEANUP2 TEST`.
2. Import the plugin from the library (`WOT_Inventory.xml` is in `gma3_library/datapools/plugins/`) into an empty plugin slot, the same way as `WOT_RecipeReport`.
3. Tap it. When it asks about group fixtures, answer **Yes**: that reads the fixture lists and grid positions, and clears the programmer selection.
4. Screenshot the System Monitor from `WOT_Inventory v0.1` to `done`. The `trace line` rows sit next to the `RND FAST/MED/SLOW` warnings.
5. The JSON lands in `gma3_library/ma3-show-tools/`. Claude reads it from there.

## Run WOT_RecipeReport (first time)
1. In onPC, load a **copy** of the show.
2. Open a Plugins pool window. Edit an empty plugin, name it `WOT_RecipeReport`, and add a Lua component.
3. Open the component's code editor and paste in `WOT_RecipeReport.lua`, or use the dev loop in `docs/workflow.md`.
4. Close the editors and tap the plugin.
5. Check the System Monitor output, including the two property dumps.
6. Copy these into `venues/stavanger/reports/`:
    - `~/MALightingTechnology/gma3_library/WOT_recipe_report.csv`
    - the System Monitor text (copy or screenshot) as `sysmon_dump.txt`

If it errors, copy the error line into `venues/stavanger/reports/errors.txt`.
