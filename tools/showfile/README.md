# gma3show.py – read-only .show inspector

```
python3 gma3show.py summary   SHOW.show [--json out.json]   # pools, fixtures, groups, sequences, recipe counts, stored-value cues
python3 gma3show.py patch     SHOW.show                     # FID, name, footprint
python3 gma3show.py groups    SHOW.show                     # group names (+ empty heuristic)
python3 gma3show.py sequences SHOW.show [--pool Default]    # cue / recipe / phaser counts per sequence
python3 gma3show.py recipes   SHOW.show [--group WASH]      # recipe lines per group
python3 gma3show.py presets   SHOW.show
python3 gma3show.py decode    SHOW.show OUT.bin             # raw decompressed data
```

Uses only the Python standard library. Tested on two shows: WOT_CLEANUP2 (47 MB decoded) and "wot-pre - the hub" (2.5.1). The format notes are in `docs/showfile-format.md`.

Limits: everything is heuristic.
- Group contents, MAtricks values inside recipe lines and preset values are not decoded. Use the onPC plugins for those.
- Never use this to write show files.
