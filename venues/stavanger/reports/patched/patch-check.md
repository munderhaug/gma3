# Patch check: `WOT_inventory_20261203_001235.json.gz`
Rules: `venues/stavanger/rules.yaml`. Inventory v0.2.1, counts {'groups': 66, 'lines': 1072, 'matricks': 18, 'presetPools': 84, 'sequences': 579, 'subfixtures': 157, 'uiChannels': 1141}.

## Patch per role
| FID | Type | Mode | DMX | Expected | Status |
| --- | --- | --- | --- | --- | --- |
| 101 | Mini-B | Basic RGBW | 1.106 | Mini-B / Basic RGBW / 1.106 | ok |
| 102 | Mini-B | Basic RGBW | 1.123 | Mini-B / Basic RGBW / 1.123 | ok |
| 103 | Mini-B | Basic RGBW | 1.140 | Mini-B / Basic RGBW / 1.140 | ok |
| 104 | Mini-B | Basic RGBW | 1.157 | Mini-B / Basic RGBW / 1.157 | ok |
| 105 | Mini-B | Basic RGBW | 1.174 | Mini-B / Basic RGBW / 1.174 | ok |
| 106 | Mini-B | Basic RGBW | 1.191 | Mini-B / Basic RGBW / 1.191 | ok |
| 107 | Mini-B | Basic RGBW | 1.208 | Mini-B / Basic RGBW / 1.208 | ok |
| 108 | Mini-B | Basic RGBW | 1.225 | Mini-B / Basic RGBW / 1.225 | ok |
| 201 | MAC Viper Profile | Extended | 2.001 | MAC Viper Profile / Extended / 2.001 | ok |
| 202 | MAC Viper Profile | Extended | 2.035 | MAC Viper Profile / Extended / 2.035 | ok |
| 203 | MAC Viper Profile | Extended | 2.069 | MAC Viper Profile / Extended / 2.069 | ok |
| 204 | MAC Viper Profile | Extended | 2.103 | MAC Viper Profile / Extended / 2.103 | ok |
| 205 | MAC Viper Profile | Extended | 2.137 | MAC Viper Profile / Extended / 2.137 | ok |
| 206 | MAC Viper Profile | Extended | – | MAC Viper Profile / Extended / no DMX | ok |
| 301 | Atomic 3K LED | Extended DMX Mode | 2.171 | Atomic 3K LED / Extended DMX Mode / 2.171 | ok |
| 302 | Atomic 3K LED | Extended DMX Mode | 2.185 | Atomic 3K LED / Extended DMX Mode / 2.185 | ok (new fixture, no cloned data) |
| 303 | Atomic 3K LED | Extended DMX Mode | 2.199 | Atomic 3K LED / Extended DMX Mode / 2.199 | ok |
| 304 | Atomic 3K LED | Extended DMX Mode | 2.213 | Atomic 3K LED / Extended DMX Mode / 2.213 | ok |
| 305 | Atomic 3K LED | Extended DMX Mode | 2.227 | Atomic 3K LED / Extended DMX Mode / 2.227 | ok |
| 306 | Atomic 3K LED | Extended DMX Mode | – | Atomic 3K LED / Extended DMX Mode / no DMX | ok (new fixture, no cloned data) |
| 401 | VDO Atomic Bold | Basic | 6.001 | VDO Atomic Bold / Basic / 6.001 | ok |
| 402 | VDO Atomic Bold | Basic | 6.028 | VDO Atomic Bold / Basic / 6.028 | ok |
| 403 | VDO Atomic Bold | Basic | 6.055 | VDO Atomic Bold / Basic / 6.055 | ok |
| 404 | VDO Atomic Bold | Basic | 6.082 | VDO Atomic Bold / Basic / 6.082 | ok |
| 405 | VDO Atomic Bold | Basic | 6.109 | VDO Atomic Bold / Basic / 6.109 | ok |
| 406 | VDO Atomic Bold | Basic | 6.136 | VDO Atomic Bold / Basic / 6.136 | ok |
| 407 | VDO Atomic Bold | Basic | 6.163 | VDO Atomic Bold / Basic / 6.163 | ok |
| 408 | VDO Atomic Bold | Basic | 6.190 | VDO Atomic Bold / Basic / 6.190 | ok |
| 409 | VDO Atomic Bold | Basic | 6.217 | VDO Atomic Bold / Basic / 6.217 | ok |
| 410 | VDO Atomic Bold | Basic | 6.244 | VDO Atomic Bold / Basic / 6.244 | ok |
| 411 | VDO Atomic Bold | Basic | 6.271 | VDO Atomic Bold / Basic / 6.271 | ok |
| 412 | VDO Atomic Bold | Basic | 6.298 | VDO Atomic Bold / Basic / 6.298 | ok |

**Out of scope (not checked):** 701 (arena light (Martin handles it)), 702 (arena light (Martin handles it)), 703 (arena light (Martin handles it)), 704 (arena light (Martin handles it))

## Groups (contents as sets; order and grid come from the group builder)
- `SPOT LEFT`: missing –; extra 202, 204
- `SPOT RIGHT`: missing 202; extra 206
- `SPOT FLOOR`: missing 201, 206; extra –
- `SPOT LX`: missing –; extra 202, 203, 204, 205
- `STROBE LIN`: missing 302, 306; extra –
- `STROBE GRID`: missing 302, 306; extra –
- `STROBE SYM`: missing 302, 306; extra –
- `STROBE XY`: missing 302, 306; extra –
- `STROBE LEFT`: missing 304; extra 303
- `STROBE RIGHT`: missing 303; extra 304
- `STROBE FLOOR`: missing 301, 302, 303, 304, 305, 306; extra –
- `BLINDER LEFT`: missing –; extra 403, 404, 407, 408, 411, 412
- `BLINDER RIGHT`: missing 403, 404, 407, 408, 411, 412; extra –
- `BLINDER LX`: missing 401, 402, 403, 404; extra –
- `BLINDER FLOOR`: missing 405–412 (8); extra –
- `PLATE LIN`: missing 401–412 (12); extra 701–740 (40)
- `PLATE LEFT`: missing 401, 402, 405, 406, 409, 410; extra 701–740 (40)
- `PLATE RIGHT`: missing 403, 404, 407, 408, 411, 412; extra –
- `PLATE LX`: missing 401, 402, 403, 404; extra –
- `PLATE FLOOR`: missing 405–412 (8); extra –
- `PLATE GRID`: missing 401–412 (12); extra 701–740 (40)
- `PLATE SYM`: missing 401–412 (12); extra 701–740 (40)
- `PLATE XY`: missing 401–412 (12); extra 701–740 (40)
- `COLOR 1`: missing 401–412 (12); extra 701–740 (40)
- `row1`: missing 401–412 (12); extra 701–740 (40)
- `STROBE ALL` (new group): **missing**
- 19 groups match.

## 3D positions (targets from space3d in the rules)
| FID | Now: X, Y, Z (m) / rot (°) | Target |
| --- | --- | --- |
| 101 | -5, 0, 6 / 0, 0, 180 | -3.15, 0, 5.8 / 0, 0, 180 |
| 102 | -5, 0, 6 / 0, 0, 180 | -2.25, 0, 5.8 / 0, 0, 180 |
| 103 | -3, 0, 6 / 0, 0, 180 | -1.35, 0, 5.8 / 0, 0, 180 |
| 104 | -1, 0, 6 / 0, 0, 180 | -0.45, 0, 5.8 / 0, 0, 180 |
| 105 | 1, 0, 6 / 0, 0, 180 | 0.45, 0, 5.8 / 0, 0, 180 |
| 106 | 3, 0, 6 / 0, 0, 180 | 1.35, 0, 5.8 / 0, 0, 180 |
| 107 | 5, 0, 6 / 0, 0, 180 | 2.25, 0, 5.8 / 0, 0, 180 |
| 108 | 5, 0, 6 / 0, 0, 180 | 3.15, 0, 5.8 / 0, 0, 180 |
| 201 | -6, 0, 6 / -0, 0, 180 | -1.8, 0, 1.8 / 180, 0, 180 |
| 202 | -4, 0, 6 / 0, 0, 180 | 1.8, 0, 1.8 / 180, 0, 180 |
| 203 | -2, 0, 6 / 0, 0, 180 | -3.6, 0, 0.8 / 180, 0, 180 |
| 204 | 2, 0, 6 / 0, 0, 180 | 0, 0, 0.8 / 180, 0, 180 |
| 205 | 4, 0, 6 / 0, 0, 180 | 3.6, 0, 0.8 / 180, 0, 180 |
| 206 | 6, -0.4, 6 / -0, 0, 180 | 0.45, 0, 0.8 / 180, 0, 180 |
| 301 | -3.5, 0, 6 / 90, 0, 180 | -3.6, 0, 1.8 / 90, 0, 180 |
| 302 | 0, 0, 0 / 0, 0, 0 | 0, 0, 1.8 / 90, 0, 180 |
| 303 | -1.5, 0, 6 / 90, 0, 180 | 3.6, 0, 1.8 / 90, 0, 180 |
| 304 | 1.5, 0, 6 / 90, 0, 180 | -1.8, 0, 0.8 / 90, 0, 180 |
| 305 | 3.5, 0, 6 / 90, 0, 180 | 1.8, 0, 0.8 / 90, 0, 180 |
| 306 | 0, 0, 0 / 0, 0, 0 | 0.45, 0, 1.8 / 90, 0, 180 |
| 401 | -4.5, 0, 6 / -90, 0, 0 | -2.7, 0, 6.2 / -90, 0, 0 |
| 402 | -0.5, 0, 6 / -90, 0, 0 | -0.9, 0, 6.2 / -90, 0, 0 |
| 403 | 0.5, 0, 6 / -90, 0, 0 | 0.9, 0, 6.2 / -90, 0, 0 |
| 404 | 4.5, 0, 6 / -90, 0, 0 | 2.7, 0, 6.2 / -90, 0, 0 |
| 405 | -4.5, 0, 6 / -90, 0, 0 | -2.7, 0, 2.75 / -90, 0, 0 |
| 406 | -0.5, 0, 6 / -90, 0, 0 | -0.9, 0, 2.75 / -90, 0, 0 |
| 407 | 0.5, 0, 6 / -90, 0, 0 | 0.9, 0, 2.75 / -90, 0, 0 |
| 408 | 4.5, 0, 6 / -90, 0, 0 | 2.7, 0, 2.75 / -90, 0, 0 |
| 409 | -4.5, 0, 6 / -90, 0, 0 | -2.7, 0, 1.5 / -90, 0, 0 |
| 410 | -0.5, 0, 6 / -90, 0, 0 | -0.9, 0, 1.5 / -90, 0, 0 |
| 411 | 0.5, 0, 6 / -90, 0, 0 | 0.9, 0, 1.5 / -90, 0, 0 |
| 412 | 4.5, 0, 6 / -90, 0, 0 | 2.7, 0, 1.5 / -90, 0, 0 |
- 0 of 32 fixtures at the target (WOT_Tools positions sets them).

## Presets with data per FID (baseline → now)
- **WASH:** 101 67→65, 102 24→24, 103 24→24, 104 24→24, 105 24→24, 106 24→24, 107 0→24, 108 0→24
- **SPOT:** 201 24→24, 202 24→24, 203 28→83, 204 25→25, 205 25→25, 206 24→24
- **STROBE:** 301 1→1, 302 0→0, 303 17→0, 304 0→17, 305 0→0, 306 0→0
- **BLINDER:** 401 0→0, 402 0→0, 403 0→0, 404 13→13, 405 0→0, 406 0→0, 407 0→0, 408 0→0, 409 0→0, 410 0→0, 411 0→0, 412 0→0
