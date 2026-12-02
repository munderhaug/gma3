# Workflow – plugins between this repo and onPC

```
repo/plugins/X.lua --copy--> ~/MALightingTechnology/gma3_library/datapools/plugins/X.lua
                                       │
                         onPC: ReloadAllPlugins, run plugin "X"
                                       │
           ~/MALightingTechnology/gma3_library/ma3-show-tools/X_report.json
                                       │
                 Claude reads it, compares with the venue rules, iterates
```

## One-time setup in onPC (per plugin)
1. Open a Plugins pool window. Edit an empty slot and name it after the file, e.g. `WOT_RecipeReport`.
2. Add a Lua component, then choose one of two options:
    - **Quick:** paste the code into the Lua Input pop-up.
    - **Dev loop:** set the component's file name to `X.lua` and **Installed = Yes**. The code then loads from `gma3_library/datapools/plugins/X.lua`, and `ReloadAllPlugins` picks up new versions without pasting.
3. Tap the plugin to run it. Output appears in the System Monitor and in the report file.

## Plugin conventions
- **Header comment:** what the plugin reads, what it may change, and its version.
- **Dry run:** `local DRY_RUN = true` at the top. Only an explicit edit, or a pop-up confirmation, switches it to apply.
- **Undo:** all changes go through `Cmd(cmd, undo)` with `local undo = CreateUndo("<plugin> <date>")`, closed at the end. One oops reverts the whole run.
- **Report:** write JSON to `gma3_library/ma3-show-tools/<plugin>_<timestamp>.json`, including the pool and sequence names, each change (before → after) and any warnings.
- **Addressing:** resolve objects by name and compare names with the non-breaking space normalised.
- **Unsure names:** when a property or function name is uncertain, check `docs/lua-api/grandMA3_lua_functions.txt`, then use `pcall` around `Get`/`Set` and report what failed instead of crashing.

## After a run
- Copy reports you want to keep into `venues/<venue>/reports/`.
- Commit the plugin and the rules together with the report that shows they worked.
