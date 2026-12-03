# Layout views: plan (Stavanger)

Goal: in every layout view, each fixture sits where it is on `plot.png`, and the same rules redo it at the next venue.

## Discovery (2026-12-03, `reports/patched/WOT_tools_layouts_*.json.gz`)
- **11 layouts.** In use: 1 ALL (15 elements), 2 WASH (8), 4 SPOT (7), 10 STROBE (12), 12 BLINDER (36). Empty: 8 PLATE, plus 35 WASH, 36 SPOT, 37 STROBE, 38 BLINDER and 53, which are empty copies and stay as they are.
- **Elements:** class `Element`. `OBJECT` is the fixture or part, `ID` the FID (`304.1` for a part), `POSX`/`POSY` the position in layout units, `WIDTH`/`HEIGHT` 50 × 50.
- **What's there now:**
  - ALL has only the washes and spots, plus `QUANTUIM` (no FID). No strobes or VDOs.
  - SPOT also has `QUANTUIM`.
  - STROBE has 301, 303, 304 and 305, each with its parts `[Beam Strb]` and `[Beam Plate]`. 302 is missing.
  - BLINDER has 401–412, each with its parts `[Beams]` and `[Backlights]`.
  - Elements sit in loose clusters, with each fixture's parts stacked diagonally from it.
- **Names** are still the old ones (`SPOT LX 1`, `WASH 101#2`, `BLINDER 1#3`).

## Target: the plot's front view
- **X:** the stage-map column, 25 layout units per column, X 0 at centre column 9, left to right as on the plot. Elements stay 50 × 50, i.e. 2 columns wide, so neighbours in a band just touch (the washes are 2 columns apart).
- **Parts** (`[Beam Strb]`, `[Beam Plate]`, `[Beams]`, `[Backlights]`) go right under their fixture as two 25 × 25 elements, so you can still click just the strobe tube or just the beams.
- **Y:** six height bands, top to bottom. The bands follow the plot but are evenly spaced; true heights would make the LX rows overlap (the VDOs on the truss sit only 0.4 m above the washes).

| Band | Height (3D Z) | Units |
| --- | --- | --- |
| LX, on the truss | 6.1 m | VDO 401–404 (cols 3, 7, 11, 15) |
| LX, under the truss | 5.6 m | Wash 101–108 (cols 2–16, even) |
| Riser stands | 2.75 m | VDO 405–408 |
| Riser | 1.85–1.9 m | Spot 201, 202; strobe 301, 302, 303 |
| Floor stands | 1.5 m | VDO 409–412 |
| Floor | 0.85–0.9 m | Spot 203, 204, 205; strobe 304, 305 |

**Per layout:**
- **ALL:** the 30 real units.
- **WASH:** 101–108. **SPOT:** 201–205. **STROBE:** 301–305.
- **BLINDER** and **PLATE:** the VDOs, 401–412.
- **Left alone:**
  - the dummies 206 and 306 (no output, so not shown)
  - the arena lights 701–704 (out of scope)
  - every element that isn't a fixture (macros, sequences, text, images)
  - `QUANTUIM` (no FID): listed, deleted only on your word
  - the empty layouts 35–38 and 53

If you'd rather have your stage map's 3 rows × 17 columns (VDOs in the same row as the heads), that's a small change in the rules. The front view lets you drag across a band to select just the VDOs on one tier.

## Steps
1. **Discover (read only).** Done 2026-12-03, see above. At the next venue, `Plugin "WOT_Tools" "layouts"` lists every element compactly; `"layouts dump"` writes `WOT_tools_layouts_<stamp>.json` with each layout, each element and all its properties, plus the property names per element class. From that we learn:
   - which property holds an element's fixture, which properties hold its position and size, and in what units
   - which rig fixtures have no element yet (here: 302 in STROBE, all strobes and VDOs in ALL, everything in PLATE)
   - which elements belong to fixtures outside the rig (here: `QUANTUIM`)
2. **Rules.** Done 2026-12-03 (`layout_view`; `tools/rig.py layouts` prints the 164 targets). A `layout_view` section to `rules.yaml` with the bands, the column pitch in layout units and the units per layout. `tools/rig.py` computes the target per element and writes it into `WOT_Tools.lua` as a GENERATED block, the same way as the 3D positions.
3. **Dry run.** `layouts` reports current vs target: elements to move, fixtures to add, and elements outside the rig. It also sends one no-op command to check the syntax, as `positions` does. Done 2026-12-03 01:26 (`reports/patched/WOT_tools_layouts_20261203_012641.json`): 74 elements to move or resize, 90 to add (51 in ALL, 36 in PLATE, 302 and its parts in STROBE). `Layout <no>.<index>` passes the syntax check. Left alone: the dummy 206 and `QUANTUIM` in ALL and SPOT; in ALL both sit on 301's spot.
4. **Apply.** `Plugin "WOT_Tools" "layouts apply"` asks first, then works under one undo:
   - moves elements with `Set <element> Property "<position property>" "<value>"`, using the element addresses and property names found in step 1
   - adds missing fixtures with `Assign Fixture <id> At Layout <no>` (fixture first, then any part that didn't come along). The dry run can't test it without adding, so the apply stops adding at the first refusal
   - deletes nothing: it lists elements outside the rig, and you delete them by hand or tell me to
   - Done 2026-12-03 01:28 (`reports/patched/WOT_tools_layouts_20261203_012800.json`, Martin confirmed in onPC): 600 commands under one undo (`WOT layouts stavanger`), 0 failed. 90 `Assign Fixture … At Layout …` added every missing fixture and part (parts need their own Assign). Every element read back at its target; nothing else changed.
5. **Verify.** Rerun the dry run (nothing left to move), then look at each layout view next to `plot.png`. Dry run done 2026-12-03 01:28 (`WOT_tools_layouts_20261203_012815.json`): all 164 elements in place. The look in onPC is Martin's check.

**Assumed until seen in onPC:** `POSX`/`POSY` is the element's centre, and Y grows upwards (parts that MA3 placed step down and to the right, at +30/−30). If the bands come out upside down, set `y_up: false` and run it again.

## Why not arrange from 3D in onPC
The 3D model has only three depth rows (LX 0, riser −1, floor −3 m), so a top view shows three lines, not the plot. The plot is a front view, so the targets come from the rules.

## Order
The 3D positions go first (`positions`, then `positions apply`). The layouts use the same rig model, so they follow once discovery has shown the element properties.
