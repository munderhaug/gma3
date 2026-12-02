# Plugins

| Plugin | Status | Changes the show? | What it does |
| --- | --- | --- | --- |
| `WOT_RecipeReport.lua` | v1, not yet run | No | Lists every recipe line (sequences and presets) with group, preset, MAtricks and Group/Wings/Block. Dumps the properties of one recipe line and one MAtricks object to the System Monitor. Writes `WOT_recipe_report.csv` to the gma3_library folder. |

Planned, in order (see CLAUDE.md):
1. inventory
2. rules engine
3. group and grid builder
4. colour per role
5. cook and report
6. preset coverage

## Run WOT_RecipeReport (first time)
1. In onPC, load a **copy** of the show.
2. Open a Plugins pool window. Edit an empty plugin, name it `WOT_RecipeReport`, and add a Lua component.
3. Open the component's code editor and paste in `WOT_RecipeReport.lua`, or use the dev loop in `docs/workflow.md`.
4. Close the editors and tap the plugin.
5. Check the System Monitor output, including the two property dumps.
6. Copy these into `venues/next/reports/`:
    - `~/MALightingTechnology/gma3_library/WOT_recipe_report.csv`
    - the System Monitor text (copy or screenshot) as `sysmon_dump.txt`

If it errors, copy the error line into `venues/next/reports/errors.txt`.
