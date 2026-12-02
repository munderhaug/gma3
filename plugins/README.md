# Plugins

| Plugin | Status | Changes the show? | What it does |
| --- | --- | --- | --- |
| `WOT_Inventory.lua` | v0.1, not yet run | No (clears the programmer selection if you allow group reading) | Full JSON of every data pool: groups with fixtures and grid x/y/z, sequences → cues → parts → recipe lines (non-default properties only), presets with recipe lines and `GetPresetData` coverage keys, the MAtricks pool, and a property schema per object class. Writes `ma3-show-tools/WOT_inventory_<timestamp>.json`. |
| `WOT_RecipeReport.lua` | v1, run 2026-12-02 | No | Lists every recipe line (sequences and presets) with group, preset, MAtricks and Group/Wings/Block. Dumps the properties of one recipe line and one MAtricks object to the System Monitor. Writes `WOT_recipe_report.csv` to the gma3_library folder. |

Planned, in order (see CLAUDE.md):
1. inventory
2. rules engine
3. group and grid builder
4. colour per role
5. cook and report
6. preset coverage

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
