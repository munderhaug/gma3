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

## Before copying a plugin
- **Generated data:** blocks between `-- BEGIN GENERATED: <name>` and `-- END GENERATED: <name>` come from the venue rules. Regenerate them, don't edit them: `.venv/bin/python tools/rig.py lua venues/<venue>/rules.yaml --write plugins/WOT_Tools.lua`.
- **Syntax check:** `.venv/bin/python -c "from luaparser import ast; ast.parse(open('plugins/X.lua').read())"`. It catches syntax errors only, not wrong API names.
- **One plugin for new tools:** `WOT_Tools` picks its tool from the plugin argument (`Plugin "WOT_Tools" "positions apply"`). A new tool is a new argument, so it needs a file update and `ReloadAllPlugins`, not a new import into the plugin pool.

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

## Run commands from Claude: `tools/ma3cmd.py` (OSC)
`tools/ma3cmd.py` sends command-line strings to onPC over OSC: address `/cmd`, one string argument (type `s`), UDP to `127.0.0.1:8000`. onPC runs each string as if it were typed on its command line.

```bash
python3 tools/ma3cmd.py 'ReloadAllPlugins'
python3 tools/ma3cmd.py 'ReloadAllPlugins' 'Plugin "WOT_RecipeReport"' --wait WOT_recipe_report.csv
python3 tools/ma3cmd.py 'Plugin "WOT_Inventory"' --wait 'ma3-show-tools/WOT_inventory_*.json' --timeout 300
python3 tools/ma3cmd.py --dry-run 'ClearAll'
```

- `--wait GLOB` waits for a new file (relative to `gma3_library`) and prints its path, so Claude can read the report straight away.
- **Dependency:** python-osc, installed in the repo's `.venv` (`python3 -m venv .venv && .venv/bin/pip install -r tools/requirements.txt`). Homebrew Python refuses user installs (PEP 668). Plain `python3` works because the script re-runs itself with `.venv`.
- **Host:** the host is fixed to loopback. The tool refuses any other address.
- **Pop-ups:** plugins that ask something (e.g. `Confirm()` in `WOT_Inventory`) still wait for a click in onPC.
- **No reply:** OSC over UDP gives no answer. Check the System Monitor (`OK:` / `Illegal Command`), or use `--wait` for a report file.

### Safety
- **Only on the onPC copy of the show, never on a live console session.** The one planned exception, live programming through onPC in the console's session, is described (and not yet tested) in `docs/live-programming.md`.
- In onPC, turn on OSC input with **Receive Command** for `127.0.0.1:8000` only while you use the tool (onPC: Menu → In & Out → OSC; check the exact column names in 2.5).
- **Turn Receive Command off afterwards.** onPC listens on `*:8000`, all network interfaces (seen with `lsof -nP -iUDP:8000` on 2026-12-02), not only loopback. While it is on, any device on the network that can reach this Mac on UDP 8000 can run commands. Don't leave it on when the Mac is on a shared network.
- **Check:** `lsof -nP -iUDP:8000` shows `app_gma3 … UDP *:8000` while input is on.
- **Tested 2026-12-02** on `WOT CLEANUP2 TEST` (OSC line 2: 127.0.0.1, UDP 8000, no prefix, Receive and Receive Command on). `HelpLua` sent over OSC rewrote `grandMA3_lua_functions.txt`, which shows the commands run.
