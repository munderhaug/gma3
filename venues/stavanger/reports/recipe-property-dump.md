# Property dump: recipe line and MAtricks (verified)

Source: `WOT_RecipeReport` run in onPC 2.5.1.1 on the copy `WOT CLEANUP2 TEST`, 2026-12-02 21:25:40 (System Monitor time). Transcribed from the System Monitor screenshots. The CSV from the same run is `WOT_recipe_report.csv`.

Run summary: `Done: 214 sequences, 1060 recipe lines (373 in presets).`

## 1. First recipe line: `:Dump()`

- **Name:** `1 '[1 'WASH LIN'/24 'SATELITT SENTER']'`
- **Class:** `StandardRecipe`
- **Path:** `Root/ShowData/DataPools/1 'Default'/Sequences/40 'red'/1 '[FAN IN STAGE/RED]'/0 '[FAN IN STAGE/RED]'/1 '[1 'WASH LIN'/24 'S…`
  - Read as: sequence → cue (index 1) → part (index 0) → recipe line (index 1).

Properties in dump order. (RO) = read only.

### Object basics
| Property | Value |
| --- | --- |
| IGNORENETWORK | "No" (RO) |
| STRUCTURELOCKED | "No" (RO) |
| SYSTEMLOCKED | "No" (RO) |
| LOCK | "" |
| INDEX | "1" (RO) |
| COUNT | "0" (RO) |
| NAME | "1 '[1 'WASH LIN'/24 'SATELITT SENTER']'" |
| USEREXPANDED | "No" |
| FADERENABLED | "No" (RO) |
| OWNED | "No" (RO) |
| HIDDEN | "No" |
| DEPENDENCYEXPORT | "" |
| MEMORYFOOTPRINT | "2.0 KB" |
| GUID | "0D 49 20 01 2A E0 8D 2A 0C 81 ED EE EA E6 46 2F" |
| NOTE | "" |
| TAGS | "" |
| PREVIEWCOPY | "" (RO) |
| ACTIVE | "No" |
| HASANYMATRICKSDATA | "No" (RO) |
| SHUFFLEMODE | "Auto" |
| INITIALNAME | "MAtricks Editor (Recipe)" |
| INITIALMATRICKS | "" (RO) |

Note: the recipe line has no `NO` property (the MAtricks pool object has one).

### Inline MAtricks (same set as a MAtricks pool object)
Unset values read as the string `"None"`.

| Property | Value |
| --- | --- |
| X, Y, Z | "None" |
| XBLOCK, YBLOCK, ZBLOCK | "None" |
| XGROUP, YGROUP, ZGROUP | "None" |
| XWINGS, YWINGS, ZWINGS | "None" |
| XWIDTH, YWIDTH, ZWIDTH | "None" |
| XSHUFFLE, YSHUFFLE, ZSHUFFLE | "None" |
| XSHIFT, YSHIFT, ZSHIFT | "None" |
| XINV, XINVB, XINVG, XINVW (and Y…, Z…) | "No" |
| INVERTSTYLE | "Pan" |
| INVERTX, INVERTY, INVERTZ | "No" |
| ALIGNRANGEX, ALIGNRANGEY, ALIGNRANGEZ | "No" |
| RELATIVEFADE | "Yes" |
| RELATIVEDELAY | "Yes" |
| RELATIVEPHASE | "Yes" |
| RELATIVESPEED | "No" |
| RELATIVE | "Yes" |
| PHASERTRANSFORM | "None" |
| FADEFROMX, FADETOX | "None" |
| DELAYFROMX, DELAYTOX | "None" |
| SPEEDFROMX, SPEEDTOX | "None" |
| PHASEFROMX, PHASETOX | "None" |
| (same FROM/TO set for Y and Z) | "None" |
| SPEEDMASTEROVERRIDE | "" |
| DOSHUFFLE | "in:(s;)" |

### Recipe settings
| Property | Value |
| --- | --- |
| MEMORYTYPE | "Compressed" (RO) |
| MOVEGRIDCURSOR | "Append X" |
| PRESERVEGRIDPOSITIONS | "No" |
| SELECTIONDATA | "" |
| TYPE | "Preset" (RO) |
| USER | "" (RO) |
| FEATUREGROUP | "" (RO) |
| TRIGGER | "" (RO) |
| PRESETMODE | "Selective" |
| STOREDDATA | "" (RO) |
| PRESETDATA | "" |
| OWNDATAPRESENT | "No" (RO) |
| DIRECTPROGRAMMERCOOKING | "No" (RO) |
| OWNNONCOOKEDDATAPRESENT | "No" (RO) |
| MODE | "0" |
| RECIPETEMPLATE | "No" |
| PHASERSYNC | "" |
| DEPENDENCIES | "" (RO) |
| REFERENCES | "" (RO) |
| MAXDEPTH | "0" (RO) |
| CANCONVERTTOPHASERRECIPE | "" |
| ACTION | "Pool Default" |

### Recipe content
| Property | Value |
| --- | --- |
| SELECTION | "1 'WASH LIN'" |
| SELECTIONMODE | "Normal" |
| PRESET | "2 'Position'.24 'SATELITT SENTER'" |
| MATRICKS | "" |
| FILTER | "" |
| GENERATOR | "" |
| VALUES | "SATELITT SENTER " |
| EMPTYLASTCOOKING | "Yes" (RO) |
| FAILEDCOOKEDPART | "None" (RO) |
| ENABLED | "Yes" |
| SELECTIONFROMVALUE | "No" |

### Timing (per axis, on the line itself)
| Property | Value |
| --- | --- |
| SPEEDX, SPEEDY, SPEEDZ | "60.00 BPM" |
| PHASEX, PHASEY, PHASEZ | " 0.00°" (note leading space) |
| FADEX, FADEY, FADEZ | "0.00" |
| DELAYX, DELAYY, DELAYZ | "0.00" |

Children: 0.

## 2. Warnings during the scan
About 70 lines of `Could not resolve object address for RND FAST` (also `RND MED`, `RND SLOW`) appeared between the line dump and the MAtricks pool, so they came from reading recipe lines. No object with these names is in the CSV, and the MAtricks pool has `RND1`–`RND5`. Source not yet known (open question).

## 3. MAtricks pool
First object dumped: `1 'X=0-360'`, class `MAtrick`, path `Root/ShowData/DataPools/1 'Default'/MAtricks/1 'X=0-360'`.

It has the same inline-MAtricks property set as a recipe line, plus `NO`, `SCRIBBLE`, `APPEARANCE`, and `ACTIVE = "Yes"`, `HASANYMATRICKSDATA = "Yes"`, `INITIALNAME = "MAtricks Editor"`. Non-default values: `PHASEFROMX = "0°"`, `PHASETOX = "360°"`.

Pool summary printed by the plugin (XBlock / XGroup / XWings / XWidth):

| MAtricks | XBlock | XGroup | XWings | XWidth |
| --- | --- | --- | --- | --- |
| X=0-360 | None | None | None | None |
| X=360-0 | None | None | None | None |
| STUNT PT | None | None | None | None |
| STUNT BUMP | None | 4 | 2 | None |
| STUNT FX | None | None | None | None |
| USYM CIRCLE | None | None | None | None |
| SYM CIRCLE | None | None | 2 | None |
| LEFT TO RIGHT | None | None | None | None |
| RIGHT TO LEFT | None | None | None | None |
| MIDT TO OUT | None | None | 2 | None |
| OUT TO MID | None | None | 2 | None |
| RND1–RND5 | None | None | None | None |

Recipe lines reference `WASH STUNT PT` (4 lines) and `SPOT STUNT PT` (2 lines), which are not in this pool. *Inferred:* they live in the `STUNT` data pool, which the show's macros address as `DataPool "STUNT" MAtricks "WASH STUNT PT"`.

The summary lists only X Block/Group/Wings/Width. Phase, speed and shuffle values of these objects are not captured yet (the inventory plugin will capture them).
