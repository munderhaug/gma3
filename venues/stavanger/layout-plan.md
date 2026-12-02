# Layout views: plan (Stavanger)

Goal: in every layout view, each fixture sits where it is on `plot.png`, and the same rules redo it at the next venue.

The base show has six layouts: ALL, WASH, SPOT, PLATE, STROBE and BLINDER (`docs/show-review-WOT_CLEANUP2.md`).

## Target: the plot's front view
- **X:** the stage-map column, left to right as on the plot. One element is 2 columns wide, so neighbours in a band just touch (the washes are 2 columns apart).
- **Y:** six height bands, top to bottom. The bands follow the plot but are evenly spaced; true heights would make the LX rows overlap (the VDOs on the truss sit only 0.4 m above the washes).

| Band | Height (3D Z) | Units |
| --- | --- | --- |
| LX, on the truss | 6.2 m | VDO 401–404 (cols 3, 7, 11, 15) |
| LX, under the truss | 5.8 m | Wash 101–108 (cols 2–16, even) |
| Riser stands | 2.75 m | VDO 405–408 |
| Riser | 1.8 m | Spot 201, 202; strobe 301, 302, 303 |
| Floor stands | 1.5 m | VDO 409–412 |
| Floor | 0.8 m | Spot 203, 204, 205; strobe 304, 305 |

**Per layout:**
- **ALL:** the 30 real units.
- **WASH:** 101–108. **SPOT:** 201–205. **STROBE:** 301–305.
- **BLINDER** and **PLATE:** the VDOs, 401–412.
- **Left alone:**
  - the dummies 206 and 306 (no output, so not shown)
  - the arena lights 701–704 (out of scope)
  - every element that isn't a fixture (macros, sequences, text, images)

If you'd rather have your stage map's 3 rows × 17 columns (VDOs in the same row as the heads), that's a small change in the rules. The front view lets you drag across a band to select just the VDOs on one tier.

## Steps
1. **Discover (read only).** Run `Plugin "WOT_Tools" "layouts"`. It writes `WOT_tools_layouts_<stamp>.json` with each layout, each element and all its properties, plus the property names per element class. From that we learn:
   - which property holds an element's fixture, which properties hold its position and size, and in what units
   - which rig fixtures have no element yet (e.g. 108, 302, 305, 405–412)
   - which elements belong to fixtures that are gone (e.g. the old plate XLEDs in PLATE)
2. **Rules.** Add a `layout_view` section to `rules.yaml` with the bands, the column pitch in layout units and the units per layout. `tools/rig.py` computes the target per element and writes it into `WOT_Tools.lua` as a GENERATED block, the same way as the 3D positions.
3. **Dry run.** `layouts` then also reports current vs target: elements to move, fixtures to add, and elements outside the rig. It also sends one no-op command to check the syntax, as `positions` does.
4. **Apply.** `Plugin "WOT_Tools" "layouts apply"` asks first, then works under one undo:
   - moves elements with `Set <element> Property "<position property>" "<value>"`, using the element addresses and property names found in step 1
   - adds missing fixtures, with the command form checked in the dry run (e.g. `Assign Fixture 302 At Layout "STROBE"`)
   - deletes nothing: it lists elements outside the rig, and you delete them by hand or tell me to
5. **Verify.** Rerun the dry run (nothing left to move), then look at each layout view next to `plot.png`.

## Why not arrange from 3D in onPC
The 3D positions have depth Y = 0 for every unit (the plot has no depth). Arranging from a top view would put every unit on one line. The plot is a front view, so the targets come from the rules.

## Order
The 3D positions go first (`positions`, then `positions apply`). The layouts use the same rig model, so they follow once discovery has shown the element properties.
