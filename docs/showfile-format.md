# .show binary format – what is known

Reverse-engineered from grandMA3 2.5 show files in December 2026. This is not an MA spec, and the inspector in `tools/showfile/gma3show.py` is read-only.

## Container
- **Header:** the magic `GMA3`, then the save history: show name, description and timestamp for each save.
- **Body:** starts a few bytes before the literal `\x08\x00ShowData` (at offset 0x2305 in WOT_CLEANUP2). It is a chain of **LZ4 blocks**:
  - Each block is a `uint16` compressed size followed by a raw LZ4 block.
  - Each block decodes to **32768 bytes**; the last one is shorter.
  - Blocks are **dependent**: matches reach back into earlier blocks' output, so decode into one growing buffer.
- **Example:** WOT_CLEANUP2 (20.7 MB) decodes to 47.4 MB in 1447 blocks.

## Object records
- **Named object:** `u32 handle, u32 aux, u16 name_len, name, u32 0x30, 48-byte base`. The base contains a 16-byte GUID. Class-specific properties follow.
- **Class marker:** a `u16 len + class name` comes before a record whose class differs from the parent's default child class. `*` means the default class.
- **Header sizes:** a sequence is a `*` record with a header-size field above 400, sitting 55 bytes before its handle. Cues use 0x6c (108).
- **Handle ranges:**
  - `0x400xxxxx`: data pool objects such as groups, presets and sequences
  - `0xbc0xxxxx`: newer cue and recipe objects
  - low handles: patch and fixture types
- **Child counts:** a `u32` child count sits just before an object's first child. For example, a part with 5 recipe lines has `05 00 00 00` before the first `StandardRecipe`.

## Specific findings
- **Fixture record:** after the bytes `02 03 xx 00` and `ff×8` come FID (i32), 0, 0, stage index, first channel index and footprint (u32 each).
- **Recipe line:**
  - **Name:** `[<group no> '<group>'/<preset no> '<preset>']`.
  - **Class:** `StandardRecipe` or `PhaserRecipe`, with children `PhaserRecipeSteps` and `PhaserRecipeGroupedByFilterAttributeFake`.
  - **Group and preset:** referenced by handle.
  - **Layer fields:** six int64 fields in 8.24 fixed point (`0x1000000` = 1.0), unset = `0x7fffffffffffffff`.
  - **Where the MAtricks Groups/Wings values live** inside a recipe line is not decoded yet. The onPC report plugin is the better source for that.
- **Group selection:** stored in a compact encoded blob. Empty groups end with the bytes `f8 b5 85 ce` (heuristic). The fixture list is only partly decoded.
- **Appearances:** referenced by fixtures, e.g. the WASH / SPOT / PLATE / STROBE / BLINDER / LEDPAR / FX appearances.

## Do not
- Write or modify `.show` files. Nothing here is known well enough to produce a file onPC would load safely. Make all changes through plugins inside onPC.
