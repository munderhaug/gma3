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
- Software: grandMA3 **onPC 2.5.1** on macOS (Mac mini, Apple silicon).
- Show file: the base show is `WOT_CLEANUP2.show`.
- The current venue work is in `venues/next/` (rename it to the venue name).

## Hard rules
- **Never write or patch `.show` files directly.** The binary format is only partly understood (`docs/showfile-format.md`). The tools in `tools/showfile/` are read-only.
- **All changes happen inside onPC, through Lua plugins or commands, on a copy of the show.** Never touch a live console session.
- **Every plugin that changes anything:**
  - defaults to `DRY_RUN = true`, and in that mode only reports
  - wraps its changes in one undo (`CreateUndo` + `Cmd(cmd, undo)`), so the user can oops it
  - writes a JSON report of what it did
- **grandMA3 2.5 syntax only, never grandMA2.** There is no `Var`/`SetVar`: use `SetUserVariable`/`SetGlobalVariable`. Boolean property values are `"Yes"`/`"No"`.
- **Check every Lua API call** against `docs/lua-api/grandMA3_lua_functions.txt`, the output of `HelpLua` on the user's onPC. If that file is missing, ask the user to run `HelpLua` in onPC and copy the file into the repo before writing plugin code. Don't invent API functions or property names: if unsure, write a discovery step (`:Dump()`, `pcall(h.Get, h, "Prop")`) first.
- **Address show objects by name** (`Group "WASH XY"`, `Preset 4."AMBER"`), not pool number, wherever possible. Pool numbers moved between versions (in 2.5 the Shapes data pool index changed).
- **Lua runs on the UI thread.** Avoid long blocking loops and synchronous `Cmd()` floods. Batch the work and yield where possible.
- **Inferred vs verified:** facts marked *inferred* in the docs came from decoding the show file. Confirm them in onPC (via the report plugin) before building on them.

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
1. Write or edit the plugin in `plugins/`, then copy it into `gma3_library/datapools/plugins/`.
2. The user runs `ReloadAllPlugins` in onPC (or re-pastes the code) and runs the plugin.
3. The plugin writes JSON or CSV to `gma3_library/ma3-show-tools/`. Read it, compare it with the rules, and report.
4. Iterate. Commit plugins, rules and reports to git.

## Show conventions (details in `docs/conventions.md`)
- **Roles and FID ranges:** WASH 1xx, SPOT 2xx, STROBE 3xx, BLINDER 4xx, FX 5xx, BEAM 6xx, LEDPAR/PLATE 7xx.
- **Group families per role:** LIN, GRID, XY, SYM, LEFT, RIGHT, LX, FLOOR, plus COLOR 1/2 and row1–5. Keep group numbers and names stable: the recipes depend on them.
- **Programming is recipe-based:** 683 recipe lines, written as `[group/preset]`. Cues follow groups, so a rig change is mostly patch, groups, presets, then cook.
- **Design width:** effects were tuned for the base counts: WASH 6, SPOT 6, STROBE 4, BLINDER 4, PLATE 40. When a count changes, the MAtricks values (Groups/Wings/Block) and the speed must be adapted per effect (see below).
- **Dummy rule:** a role with a centre unit gets an unpatched dummy at the FID beside the centre, e.g. SPOT 204, so mirrored effects see an even count.
- **Colour per role on shared fixtures:** when one fixture covers two roles, each role's cues set colour explicitly. Current case: VDO beams play amber as BLINDER and other colours as PLATE.

## The effect-width problem (key design problem)
- On 6 washes, Groups 3 + Wings 2 gives 3 even steps. On 8 washes the equivalent is **Groups 4 + Wings 2**: 4 even steps of 2 units.
- The phaser cycle time is fixed, so each step gets shorter: 3/4 of its old length.
- Effects locked to the step need **speed × 3/4**. Effects locked to the bar or cycle keep their speed.
- Squeezing 8 units into 6 grid columns was rejected: it creates uneven 2/4/2 steps.
- This must be handled by rules for every role and every count, not by hand.

## Status and backlog
Done (Dec 2026):
- show reviewed
- venue decisions made (`venues/next/rig.md`)
- read-only show-file inspector written (`tools/showfile/gma3show.py`)
- read-only report plugin written (`plugins/WOT_RecipeReport.lua`, never yet run)

Next, in order:
1. **User runs `WOT_RecipeReport`** in onPC and commits the CSV and the System Monitor property dump to `venues/next/reports/`. That gives the real property names of recipe lines and MAtricks. Then update this file.
2. **Inventory plugin:** full JSON of groups (with fixture lists and grid positions), recipe lines (group, preset, MAtricks, timing), MAtricks pool, preset coverage per fixture type, and cues with stored values.
3. **Rules engine plugin:** reads a rules file converted from `venues/next/rules.yaml` to Lua or JSON. Dry run gives a diff report; apply runs under one undo. First rules:
   - wash width: Groups 3 → 4, speed ×3/4 on step-locked effects
   - spot dummy
   - colour per role: an AMBER line added to blinder cues
4. **Group and grid builder:** rebuilds role groups from 3D positions, left to right, keeping numbers and names.
5. **Cook and report:** cooks every sequence and lists the recipe lines that failed (red pots).
6. **Preset coverage report:** presets with no values for a patched fixture type.

## Open questions
- What does changing a fixture type on a patched fixture do to programmed values in 2.5? Test on one wash.
- Does copy-paste in the Patch clone show data in 2.5? The 2.0 manual says yes; check for the cyan "Cloned" label.
- Are the older song blocks SYNTH WAVE / GUILTY FINALE (without [07]/[08]) still used? They hold only stored values.
- Venue: Atomic 3000 xenon or LED? Which Viper model? DMX modes for VDO Atomic Bold and Mini-B?

## Working with the user
- Be concise. Lead with the answer. The user often reads on a phone.
- Show and cue names are Norwegian. Keep them exactly as in the show, non-breaking spaces included.
- Ask before anything that can't be undone. Prefer dry runs and reports.
