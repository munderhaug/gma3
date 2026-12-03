# Stavanger: review of the MAtricks lines no rule covers (2026-12-03)

Inventory refreshed after every apply: `reports/patched/WOT_inventory_20261203_132610.json.gz`. Planner: `tools/recipes.py … --baseline reports/baseline/WOT_inventory_20261202_233338.json.gz`. On the fresh inventory it plans **0 changes**: every applied rule reads as done.

## Planner fix: design values from the base show
- The phaser rule used to scale from the values it found. On a fresh inventory (Group 8, Measure 2.67) it planned 11 changes again: a second apply would have scaled them by 4/3 twice. Nothing was sent.
- With `--baseline` it computes every target from the base show's line (same owner and index, same line name) and changes only what differs from the target. On the old inventory it still gives the applied plan; on the fresh one it gives 0.
- Coverage also counts a line as covered when a rule matches its base-show values. Lines a rule already changed no longer show as uncovered.
- **Always pass `--baseline`** from now on.

## What is left, and what each hit lights now
Read with `WOT_Tools cuelit` (v0.9.3, read only; report `reports/patched/WOT_tools_cuelit_20261203_132826.json`). Strobe slots: 1 = 301, 2 = 304, 3 = 302, 4 = 306 (dummy), 5 = 305, 6 = 303. Blinders: 401–404 LX, 405–408 riser, 409–412 floor, left to right.

| Sequence | Design (base show) | Now | Verdict |
| --- | --- | --- | --- |
| CHORUS BUMPS DANS [01] (STROBE XY Group 3 + Wings 2, X 1 / 3; 68 hits in NORSK CABARET DEL1 [01]) | outer pair / inner pair | outer pair 301 + 303 / centre 302 | keep: same as strobe-thirds |
| CLAP 1 [07] (BLINDER XY Group 4, X 1–4; fired only from the old SYNTH WAVE block) | gapped XY: 2 blinders, dark, 2 blinders, dark | one column of 3 VDOs per hit (401+405+409, 403+407+411, 402+406+410, 404+408+412) | keep: 4 even hits on the 4 × 3 grid |
| BLIND G4#2 (BLINDER SYM Group 4 + Wings 2, X 1, 3, 2, 4; no timecode) | outer pair, dark, inner pair, dark | 4, 2, 4, 2 VDOs (406+407+409+412 / 401+404 / 402+403+410+411 / 405+408) | **Martin decides** (below) |
| SWEET DREAMS BLACKOUT CLAP [07] washes (Width 4) | (1+5), 3, (2+6), 4 | even pairs | keep (decided earlier) |
| W-DIM-FX, W-PT, S-BEAM-DIM-FX, B-DIM-FX, S-PLATE-DIM-FX (busking FX: pool MAtricks Group 6 + Wings 2, or Group 4 + Wings 2) | per unit or pairs per wing | washes 4 steps of pairs; strobes 3; blinder XY 2 column pairs; plate 6 | keep: per-wing groups scale by themselves and split evenly; speed is played live |

## Checks of earlier applies (same read)
- strobe-steps: STROBE G4 lights 301, 305, 304, 303, one strobe per hit (302 and dummy 306 never). BUMP VERSE1 FREDAG [01] lights 301, 304, then 303 + 305: two strobes, as the design's X 3 + X 4.
- strobe-thirds: KEYS 3 SYNTH WAVE GO and PERC1 [07] light outer pair 301 + 303, floor pair 304 + 305, centre 302.

## Open: BLIND G4#2
- **Keep as is (recommended):** every press lights something, 4/2/4/2 VDOs. The design's dark presses look like a leftover from a template made for another count.
- **Scale the design exactly:** Block 3 (12 / 4), so each design blinder becomes 3 VDOs: outer 6, dark, inner 6, dark.
