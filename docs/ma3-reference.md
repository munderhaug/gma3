# grandMA3 reference – verified facts and known unknowns

Only facts checked against the MA manual or MA release notes are listed as verified. Version matters: the user runs **onPC 2.5.1**. Pages from earlier manual versions are marked.

## Patch, Clone and copy-paste
- **Clone keyword (2.5):** `Clone [Object] … At [Object] … (If … /Option)`.
  - Clones a fixture's data throughout the show file. For programmer-only changes, use At instead.
  - When cloning presets and cue data, the presets the destination references are cloned automatically.
  - Options: `/MergeLowPriority`, `/MergeHighPriority`, `/NoDependencies`, `/Overwrite`.
  - Examples:
    - `Clone Fixture 1 At Fixture 2`
    - `Clone Fixture 1 Thru 12 At Fixture 101 Thru 112 If DataPool 1`
    - `Clone Fixture 1 Attribute "Pan" At Fixture 2 Attribute "Tilt"`
  - The page doesn't say how Clone behaves between different fixture types.
  - Source: https://help.malighting.com/grandMA3/2.5/HTML/keyword_clone.html
- **Copy-paste in the Patch (2.0 manual):**
  - Copy and Paste in the Patch create a complete clone of the fixtures' show data.
  - The data is copied when you leave the Patch.
  - Pasted fixtures show cyan *Cloned <FID>* in the Name cell until the Patch menu is reopened.
  - Source: https://help.malighting.com/grandMA3/2.0/HTML/operate_clone_patch.html
  - Still to do: verify on 2.5.
- **Partial Show Read:** can't be oopsed, so save first. MVR import lives in Show Creator → Partial Show Read.
  - Source: https://help.malighting.com/grandMA3/2.5/HTML/sc_psr.html
- **Changing the fixture type of a patched fixture:** not documented on the 2.5 Patch page. **Unknown:** test it on one unit.

## Recipes and cooking
- **What a recipe line references:** a selection or group, a preset, MAtricks, and fade, delay, speed and phase values.
- **When cooking happens:**
  - Cue part recipes must be cooked into the cue part.
  - Preset recipes cook automatically.
  - Editing a recipe line auto-cooks it with Merge Low Priority. Lines without a group don't auto-cook.
- **Cook keyword options:** Merge, MergeLowPriority, Overwrite, Remove.
- **Pot colours:**
  - green: all lines cooked
  - violet: phaser lines cooked
  - red: at least one line failed
  - orange: mixed with uncooked data
- **Priority:** cue part values > cue part recipe. Preset values > preset recipe.
- **Unknown:** whether changing a group's contents re-cooks automatically. Assume you must cook again.
- **Sources:**
  - https://help.malighting.com/grandMA3/2.5/HTML/recipes.html
  - https://help.malighting.com/grandMA3/2.5/HTML/cue_recipe.html

## MAtricks
- **Group:** splits the selection into the set number of groups, alternating through the selection.
  - Example: 10 fixtures with XGroup 2 put fixture 1 in group 1, fixture 2 in group 2, fixture 3 in group 1, and so on.
  - Uneven counts aren't documented.
  - Source: https://help.malighting.com/grandMA3/2.5/HTML/matricks_group.html
- **Properties:** the Grid group has Block, Group, Wings and Width per axis. The Layers group has Fade/Delay/Speed/Phase From/To.
  - Example from the manual: `Set Selection MAtricks "SpeedFromX" 10`.
  - The show's own macros use `Set DataPool "STUNT" MAtricks "<name>" Property XBLOCK|XWINGS|XGROUP <n>`.
  - Source: https://help.malighting.com/grandMA3/2.5/HTML/matricks.html

## XYZ and markers
- **Positions:** fixtures can be programmed with XYZ values instead of Pan/Tilt.
- **Markers:** relative XYZ values are relative to a MArker fixture's movement space. Fixtures need XYZ activated in their fixture type.
- **Unknown:** whether moving a marker updates stored presets. Test it.
- **Source:** https://help.malighting.com/grandMA3/2.5/HTML/xyz.html

## Lua and plugins
- **HelpLua:** writes `grandMA3_lua_functions.txt` to the gma3_library folder. That file is the ground truth for the API.
  - Source: https://help.malighting.com/grandMA3/2.5/HTML/plugins.html
- **Lua version:** the Plugins page says Lua 5.4.8, but the 2.5 release notes say the Lua core was updated to 5.5.0. Check with the `Version` keyword.
- **MA support:** MA doesn't support plugins or Lua scripts, and plugins may need rewriting for future versions.
- **Installed plugins:** a component with Installed = Yes reloads from `gma3_library/datapools/plugins` via `ReloadAllPlugins`. Code can also be pasted into the Lua Input pop-up from an external editor (onPC).
- **Cmd() and undo:**
  - `Cmd()` runs synchronously and blocks the Lua task.
  - `CmdIndirect` / `CmdIndirectWait` don't block in the same way.
  - `Cmd()` accepts an undo handle (`CreateUndo`), so a batch can be oopsed as one step.
- **Exports:** objects have `Export(path, file)` / `Import(path, file)`. Import merges without confirmation.
- **Community references (unofficial):**
  - MA3 Lua API extension for VS Code (Jeremy Dufeux)
  - https://grandma3.bambinito.net (reference generated from current versions)
  - `grandma3-ts-types` (open alpha)

## Remote control
- **OSC:** the whole command line is reachable via the `/cmd` address with type `s`, when Receive Command = Yes on the OSC line.
  - Source: https://help.malighting.com/grandMA3/2.5/HTML/remote_inputs_osc.html
- **Community MCP bridges (prototypes, onPC only):**
  - bdstark/gma3-mcp: raw Lua is off by default
  - juandozuna/grandma3_ai_plugin: change journal and rollback
  - upipibi/MA3-MCP: PIN-protected

## Show files
- **Versions:** a show file's software version can only move forward.
- **Format:** the binary format is described in `showfile-format.md`.
