# gma3 – show tools for adapting the WOT show to each venue

Rules-driven tools for grandMA3 2.5 (onPC on macOS). They move a recipe-based touring show onto a different rig: patch, groups, effects (MAtricks and phasers), colour per role, cook and verify. The work is done through Lua plugins inside onPC, never by editing show files.

## Layout
```
CLAUDE.md                     instructions for Claude Code (read first)
docs/
  show-review-WOT_CLEANUP2.md what is in the base show (patch, groups, recipes, sequences, presets, macros)
  conventions.md              roles, FID ranges, group families, dummy rule, colour per role, design widths
  ma3-reference.md            verified grandMA3 facts with sources + known unknowns
  showfile-format.md          what is known about the .show binary format
  workflow.md                 the plugin dev loop between the repo and onPC
  lua-api/                    put the HelpLua output here (grandMA3_lua_functions.txt)
plugins/                      Lua plugins (read-only reports first, then rule engines)
rules/SCHEMA.md               draft format for venue rules files
tools/showfile/gma3show.py    read-only .show inspector (decode, patch, groups, sequences, recipes)
venues/stavanger/             current venue (Stavanger): rig, decisions, rules draft, checklist, reports
venues/_template/             copy this folder for a new venue
shows/                        local show files (git-ignored)
```

## Quick start
```bash
cd ~/Documents && git clone https://github.com/munderhaug/gma3 && cd gma3
claude --add-dir ~/MALightingTechnology/gma3_library
```

Then in onPC:
1. Type `HelpLua` and copy `~/MALightingTechnology/gma3_library/grandMA3_lua_functions.txt` into `docs/lua-api/`.
2. Run the report plugin (see `plugins/README.md`) and copy the CSV into `venues/stavanger/reports/`.

Inspect a show file offline (read-only):
```bash
python3 tools/showfile/gma3show.py summary "$HOME/MALightingTechnology/gma3_2.5.1/shared/shows/<show>.show"
python3 tools/showfile/gma3show.py recipes <show>.show --group WASH
```

## Safety
- Work on a copy of the show in onPC.
- Every plugin that changes anything runs as a dry run by default, and its changes are wrapped in one undo.
- Never run plugins in a live session.
- MA Lighting doesn't support plugins or Lua scripts, so verify the results in 3D before a show.
