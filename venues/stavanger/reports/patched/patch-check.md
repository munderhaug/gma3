# Patch check: `WOT_inventory_20261203_115613.json.gz`
Rules: `venues/stavanger/rules.yaml`. Inventory v0.2.1, counts {'groups': 83, 'lines': 1072, 'matricks': 18, 'presetPools': 84, 'sequences': 579, 'subfixtures': 157, 'uiChannels': 1141}.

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
| 302 | Atomic 3K LED | Extended DMX Mode | 2.185 | Atomic 3K LED / Extended DMX Mode / 2.185 | ok |
| 303 | Atomic 3K LED | Extended DMX Mode | 2.199 | Atomic 3K LED / Extended DMX Mode / 2.199 | ok |
| 304 | Atomic 3K LED | Extended DMX Mode | 2.213 | Atomic 3K LED / Extended DMX Mode / 2.213 | ok |
| 305 | Atomic 3K LED | Extended DMX Mode | 2.227 | Atomic 3K LED / Extended DMX Mode / 2.227 | ok |
| 306 | Atomic 3K LED | Extended DMX Mode | – | Atomic 3K LED / Extended DMX Mode / no DMX | ok |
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
- `STROBE ALL` (new group): exists
- 44 groups match.
- Subfixture groups (group_mirrors): 16 of 16 as the rules.

## 3D positions (targets from space3d in the rules)
| FID | Now: X, Y, Z (m) / rot (°) | Target |
| --- | --- | --- |
| 203 | -4.706, -1, 0.85 / 180, -0, 180 | -4.706, -3, 0.85 / 180, 0, 180 |
| 204 | 0, -1, 0.85 / 180, -0, 180 | 0, -3, 0.85 / 180, 0, 180 |
| 205 | 4.706, -1, 0.85 / 180, -0, 180 | 4.706, -3, 0.85 / 180, 0, 180 |
| 206 | 0.588, -1, 0.85 / 0, 85.97, -9.33 | 0.588, -3, 0.85 / 180, 0, 180 |
| 304 | -2.353, -1, 0.9 / 90, 0, 180 | -2.353, -3, 0.9 / 90, 0, 180 |
| 305 | 2.353, -1, 0.9 / 90, 0, 180 | 2.353, -3, 0.9 / 90, 0, 180 |
| 409 | -3.529, -1, 1.5 / -90, 0, 0 | -3.529, -3, 1.5 / -90, 0, 0 |
| 410 | -1.176, -1, 1.5 / -90, 0, 0 | -1.176, -3, 1.5 / -90, 0, 0 |
| 411 | 1.176, -1, 1.5 / -90, 0, 0 | 1.176, -3, 1.5 / -90, 0, 0 |
| 412 | 3.529, -1, 1.5 / -90, 0, 0 | 3.529, -3, 1.5 / -90, 0, 0 |
- 22 of 32 fixtures at the target (WOT_Tools positions sets them).

## Presets with data per FID (baseline → now)
- **WASH:** 101 67→65, 102 24→24, 103 24→24, 104 24→24, 105 24→24, 106 24→24, 107 0→24, 108 0→24
- **SPOT:** 201 24→24, 202 24→24, 203 28→83, 204 25→25, 205 25→25, 206 24→24
- **STROBE:** 301 1→1, 302 0→0, 303 17→0, 304 0→17, 305 0→0, 306 0→0
- **BLINDER:** 401 0→0, 402 0→0, 403 0→0, 404 13→13, 405 0→0, 406 0→0, 407 0→0, 408 0→0, 409 0→0, 410 0→0, 411 0→0, 412 0→0
