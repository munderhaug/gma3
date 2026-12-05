-- WOT_Tools.lua  (grandMA3 onPC 2.5.1.1)  v0.5.0
--
-- One plugin for the WOT show tools. The plugin argument picks the tool, so a new tool
-- only needs a file update and ReloadAllPlugins, not a new import into the plugin pool:
--   Plugin "WOT_Tools"                      help: reports the argument it received
--   Plugin "WOT_Tools" "positions"          dry run: current vs target 3D position per fixture and
--                                           per scene object (stage deck, truss: no FID, by name)
--   Plugin "WOT_Tools" "positions apply"    sets PosX/Y/Z, RotX/Y/Z (and ScaleX/Y/Z for objects)
--                                           under one undo (asks first)
--   Plugin "WOT_Tools" "layouts"            dry run: current vs target per layout element (the plot's
--                                           front view), and a compact list of every element
--   Plugin "WOT_Tools" "layouts apply"      adds missing fixtures (Assign Fixture <id> At Layout <no>),
--                                           moves and sizes the elements, then deletes the elements
--                                           listed in LAYOUT_REMOVE, under one undo (asks first)
--   Plugin "WOT_Tools" "layouts dump"       read only: every layout element with all its properties,
--                                           and the Plugin pool
--   Plugin "WOT_Tools" "groups"             dry run: each group's content and grid vs the rules; builds
--                                           each target selection in the programmer and reads it back
--   Plugin "WOT_Tools" "groups apply"       stores the groups (Store Group <no> /Overwrite) under one
--                                           undo (asks first), checking each one as it goes
--   Plugin "WOT_Tools" "stored"             read only: fixtures with stored values per cue part
--   Plugin "WOT_Tools" "structure"          read only (no Cmd, no selection): every pool, pages/executors,
--                                           timecode, plugins, masters, appearances, fixture types, and
--                                           GetReferences counts (unused objects). v0.13.0
--   Plugin "WOT_Tools" "xyz"                read only (no Cmd, no selection): discovery for the XYZ/MArker
--                                           pilot: Viper type and DMX modes, IDTypes, XYZ attributes,
--                                           spot patch properties, SATELITT SENTER values. v0.14.0
--   Plugin "WOT_Tools" "xyz pilot"          dry run: no-op syntax check of the XYZ switch, SATELITT SENTER
--                                           on the Vipers (programmer, then ClearAll), the plan
--   Plugin "WOT_Tools" "xyz pilot apply"    XYZ on (Viper Extended), MArker type + MArker 1, new presets
--                                           2.29 SATELITT SENTER XYZ and 2.30 SENTER MK1 (asks first). v0.15.0
--   Plugin "WOT_Tools" "handfix"            dry run: the 4 new bumps on executors, SHUTTER FAST (VDO) and
--                                           SEA GREEN (Mini-B) with a programmer trial, the 7 FX colour macro lines
--   Plugin "WOT_Tools" "handfix execs|presets|macros apply"   one of them, asks first, one undo. v0.16.0
--   Plugin "WOT_Tools" "picker [apply]"     colour picker stacks COLORSTACKROW1-6 -> their row's group. v0.20.0
--   Plugin "WOT_Tools" "picker stage [apply]" picker row 4 also colours LEDPAR STAGE (second line per cue). v0.22.0
--   Plugin "WOT_Tools" "washform [probe|apply]" wash PT FORM buttons 0-4 -> 0, 1, 2, 4, 8; 5, 6 hidden. v0.23.0
--   Plugin "WOT_Tools" "blinderdim [apply]" BLINDER DIM cue 1: remove the stored 301-306 and 701-704. v0.20.0
--   Plugin "WOT_Tools" "gridprobe"          discovery for the group builder: where the Grid keyword and
--                                           part addresses put fixtures in the selection grid
--                                           (changes only the selection, clears it at the end)
--
-- Rules (CLAUDE.md): dry run by default; changes run under one undo, so one oops reverts
-- the run; every run writes gma3_library/ma3-show-tools/WOT_tools_<tool>_<stamp>.json.
-- "positions" (dry run) sends no-op Sets to check the command syntax before any apply: PosY
-- to its current value on one fixture, and for scene objects one Set per address form (a
-- value only that object has, set to itself) until a form passes. A form that hits another
-- object is set back at once. The apply compares every fixture and object before and after,
-- and warns about anything that changed without being a target. "layouts" does the same with
-- one layout element; layout elements without a target are left alone, except those named in
-- LAYOUT_REMOVE (QUANTUIM), which the apply deletes (Delete Layout <no>.<index> /NoConfirmation,
-- highest index first; not checked in the dry run, read back after).
-- "stored" runs SelFix on each cue part with stored values. That changes the programmer
-- selection; it clears the selection at the end. Run it on a copy.
-- GENERATED blocks come from venues/<venue>/rules.yaml via tools/rig.py. Don't edit them by hand.

local VERSION = "0.23.1"
local OUT_DIR_NAME = "ma3-show-tools"
local YIELD_EVERY = 25

-- BEGIN GENERATED: positions (tools/rig.py lua venues/stavanger/rules.yaml)
local VENUE = "stavanger"
local POSITIONS = {
  { fid = 101, x = -4.118, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 2
  { fid = 102, x = -2.941, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 4
  { fid = 103, x = -1.765, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 6
  { fid = 104, x = -0.588, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 8
  { fid = 105, x = 0.588, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 10
  { fid = 106, x = 1.765, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 12
  { fid = 107, x = 2.941, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 14
  { fid = 108, x = 4.118, y = 0, z = 5.6, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 16
  { fid = 201, x = -4.706, y = -1, z = 1.85, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 1
  { fid = 202, x = 0, y = -1, z = 1.85, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 9
  { fid = 203, x = 4.706, y = -1, z = 1.85, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 17
  { fid = 204, x = -2.353, y = -1, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 5
  { fid = 205, x = 2.353, y = -1, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 13
  { fid = 206, x = 0.588, y = -1, z = 1.85, rx = 180, ry = 0, rz = 180, dummy = true },  -- SPOT RISER col 10
  { fid = 301, x = -2.353, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 5
  { fid = 302, x = 2.353, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 13
  { fid = 303, x = -4.706, y = -1, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 1
  { fid = 304, x = 0, y = -1, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 9
  { fid = 305, x = 4.706, y = -1, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 17
  { fid = 306, x = 0.588, y = -1, z = 0.9, rx = 90, ry = 0, rz = 180, dummy = true },  -- STROBE FLOOR col 10
  { fid = 401, x = -3.529, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 3
  { fid = 402, x = -1.176, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 7
  { fid = 403, x = 1.176, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 11
  { fid = 404, x = 3.529, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 15
  { fid = 405, x = -3.529, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 3
  { fid = 406, x = -1.176, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 7
  { fid = 407, x = 1.176, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 11
  { fid = 408, x = 3.529, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 15
  { fid = 409, x = -3.529, y = -1, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 3
  { fid = 410, x = -1.176, y = -1, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 7
  { fid = 411, x = 1.176, y = -1, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 11
  { fid = 412, x = 3.529, y = -1, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 15
}
-- END GENERATED: positions

-- BEGIN GENERATED: objects (tools/rig.py lua venues/stavanger/rules.yaml)
local OBJECTS = {
  { name = "Box 1", what = "stage deck", x = 0, y = -3, z = 0.4, rx = 0, ry = 0, rz = 0, sx = 10, sy = 6, sz = 0.8 },
  { name = "RISER", what = "riser", optional = true, x = 0, y = -1, z = 1.3, rx = 0, ry = 0, rz = 0, sx = 10, sy = 2, sz = 1 },
  { name = "eurotruss_FD34-300 1", what = "LX truss", z = 5.8 },
  { name = "eurotruss_FD34-300 2", what = "LX truss", z = 5.8 },
  { name = "eurotruss_FD34-300 2#2", what = "LX truss", z = 5.8 },
  { name = "eurotruss_FD34-300 3", what = "LX truss", z = 5.8 },
  { name = "eurotruss_FD34-300 4", what = "LX truss", z = 5.8 },
}
-- END GENERATED: objects

-- BEGIN GENERATED: layouts (tools/rig.py lua venues/stavanger/rules.yaml)
local LAYOUT_VIEWS = {
  { no = 1, name = "ALL" },
  { no = 2, name = "WASH" },
  { no = 4, name = "SPOT" },
  { no = 8, name = "PLATE" },
  { no = 10, name = "STROBE" },
  { no = 12, name = "BLINDER" },
}
-- Elements to delete from every view above, by object name (no FID, not part of the rig).
local LAYOUT_REMOVE = { "QUANTUIM" }
local LAYOUT_TARGETS = {
  { layout = 1, id = "101", x = -175, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 2
  { layout = 1, id = "102", x = -125, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 4
  { layout = 1, id = "103", x = -75, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 6
  { layout = 1, id = "104", x = -25, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 8
  { layout = 1, id = "105", x = 25, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 10
  { layout = 1, id = "106", x = 75, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 12
  { layout = 1, id = "107", x = 125, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 14
  { layout = 1, id = "108", x = 175, y = 150, w = 50, h = 50 },  -- ALL: WASH LX col 16
  { layout = 1, id = "201", x = -200, y = -50, w = 50, h = 50 },  -- ALL: SPOT RISER col 1
  { layout = 1, id = "204", x = -100, y = -250, w = 50, h = 50 },  -- ALL: SPOT FLOOR col 5
  { layout = 1, id = "202", x = 0, y = -50, w = 50, h = 50 },  -- ALL: SPOT RISER col 9
  { layout = 1, id = "206", x = 38, y = -50, w = 25, h = 50 },  -- ALL: SPOT RISER col 10 dummy
  { layout = 1, id = "205", x = 100, y = -250, w = 50, h = 50 },  -- ALL: SPOT FLOOR col 13
  { layout = 1, id = "203", x = 200, y = -50, w = 50, h = 50 },  -- ALL: SPOT RISER col 17
  { layout = 1, id = "303", x = -200, y = -250, w = 50, h = 50 },  -- ALL: STROBE FLOOR col 1
  { layout = 1, id = "303.1", x = -212, y = -287, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "303.2", x = -187, y = -287, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "301", x = -100, y = -50, w = 50, h = 50 },  -- ALL: STROBE RISER col 5
  { layout = 1, id = "301.1", x = -112, y = -87, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "301.2", x = -87, y = -87, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "304", x = 0, y = -250, w = 50, h = 50 },  -- ALL: STROBE FLOOR col 9
  { layout = 1, id = "304.1", x = -12, y = -287, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "304.2", x = 13, y = -287, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "306", x = 38, y = -250, w = 25, h = 50 },  -- ALL: STROBE FLOOR col 10 dummy
  { layout = 1, id = "306.1", x = 31, y = -287, w = 13, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "306.2", x = 44, y = -287, w = 13, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "302", x = 100, y = -50, w = 50, h = 50 },  -- ALL: STROBE RISER col 13
  { layout = 1, id = "302.1", x = 88, y = -87, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "302.2", x = 113, y = -87, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "305", x = 200, y = -250, w = 50, h = 50 },  -- ALL: STROBE FLOOR col 17
  { layout = 1, id = "305.1", x = 188, y = -287, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "305.2", x = 213, y = -287, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "401", x = -150, y = 250, w = 50, h = 50 },  -- ALL: BLINDER LX col 3
  { layout = 1, id = "401.1", x = -162, y = 213, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "401.2", x = -137, y = 213, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "405", x = -150, y = 50, w = 50, h = 50 },  -- ALL: BLINDER RISER col 3
  { layout = 1, id = "405.1", x = -162, y = 13, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "405.2", x = -137, y = 13, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "409", x = -150, y = -150, w = 50, h = 50 },  -- ALL: BLINDER FLOOR col 3
  { layout = 1, id = "409.1", x = -162, y = -187, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "409.2", x = -137, y = -187, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "402", x = -50, y = 250, w = 50, h = 50 },  -- ALL: BLINDER LX col 7
  { layout = 1, id = "402.1", x = -62, y = 213, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "402.2", x = -37, y = 213, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "406", x = -50, y = 50, w = 50, h = 50 },  -- ALL: BLINDER RISER col 7
  { layout = 1, id = "406.1", x = -62, y = 13, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "406.2", x = -37, y = 13, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "410", x = -50, y = -150, w = 50, h = 50 },  -- ALL: BLINDER FLOOR col 7
  { layout = 1, id = "410.1", x = -62, y = -187, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "410.2", x = -37, y = -187, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "403", x = 50, y = 250, w = 50, h = 50 },  -- ALL: BLINDER LX col 11
  { layout = 1, id = "403.1", x = 38, y = 213, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "403.2", x = 63, y = 213, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "407", x = 50, y = 50, w = 50, h = 50 },  -- ALL: BLINDER RISER col 11
  { layout = 1, id = "407.1", x = 38, y = 13, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "407.2", x = 63, y = 13, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "411", x = 50, y = -150, w = 50, h = 50 },  -- ALL: BLINDER FLOOR col 11
  { layout = 1, id = "411.1", x = 38, y = -187, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "411.2", x = 63, y = -187, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "404", x = 150, y = 250, w = 50, h = 50 },  -- ALL: BLINDER LX col 15
  { layout = 1, id = "404.1", x = 138, y = 213, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "404.2", x = 163, y = 213, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "408", x = 150, y = 50, w = 50, h = 50 },  -- ALL: BLINDER RISER col 15
  { layout = 1, id = "408.1", x = 138, y = 13, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "408.2", x = 163, y = 13, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "412", x = 150, y = -150, w = 50, h = 50 },  -- ALL: BLINDER FLOOR col 15
  { layout = 1, id = "412.1", x = 138, y = -187, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "412.2", x = 163, y = -187, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 2, id = "101", x = -175, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 2
  { layout = 2, id = "102", x = -125, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 4
  { layout = 2, id = "103", x = -75, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 6
  { layout = 2, id = "104", x = -25, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 8
  { layout = 2, id = "105", x = 25, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 10
  { layout = 2, id = "106", x = 75, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 12
  { layout = 2, id = "107", x = 125, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 14
  { layout = 2, id = "108", x = 175, y = 0, w = 50, h = 50 },  -- WASH: WASH LX col 16
  { layout = 4, id = "201", x = -200, y = 50, w = 50, h = 50 },  -- SPOT: SPOT RISER col 1
  { layout = 4, id = "204", x = -100, y = -50, w = 50, h = 50 },  -- SPOT: SPOT FLOOR col 5
  { layout = 4, id = "202", x = 0, y = 50, w = 50, h = 50 },  -- SPOT: SPOT RISER col 9
  { layout = 4, id = "206", x = 38, y = 50, w = 25, h = 50 },  -- SPOT: SPOT RISER col 10 dummy
  { layout = 4, id = "205", x = 100, y = -50, w = 50, h = 50 },  -- SPOT: SPOT FLOOR col 13
  { layout = 4, id = "203", x = 200, y = 50, w = 50, h = 50 },  -- SPOT: SPOT RISER col 17
  { layout = 8, id = "401", x = -150, y = 100, w = 50, h = 50 },  -- PLATE: BLINDER LX col 3
  { layout = 8, id = "401.1", x = -162, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "401.2", x = -137, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "405", x = -150, y = 0, w = 50, h = 50 },  -- PLATE: BLINDER RISER col 3
  { layout = 8, id = "405.1", x = -162, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "405.2", x = -137, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "409", x = -150, y = -100, w = 50, h = 50 },  -- PLATE: BLINDER FLOOR col 3
  { layout = 8, id = "409.1", x = -162, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "409.2", x = -137, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "402", x = -50, y = 100, w = 50, h = 50 },  -- PLATE: BLINDER LX col 7
  { layout = 8, id = "402.1", x = -62, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "402.2", x = -37, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "406", x = -50, y = 0, w = 50, h = 50 },  -- PLATE: BLINDER RISER col 7
  { layout = 8, id = "406.1", x = -62, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "406.2", x = -37, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "410", x = -50, y = -100, w = 50, h = 50 },  -- PLATE: BLINDER FLOOR col 7
  { layout = 8, id = "410.1", x = -62, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "410.2", x = -37, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "403", x = 50, y = 100, w = 50, h = 50 },  -- PLATE: BLINDER LX col 11
  { layout = 8, id = "403.1", x = 38, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "403.2", x = 63, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "407", x = 50, y = 0, w = 50, h = 50 },  -- PLATE: BLINDER RISER col 11
  { layout = 8, id = "407.1", x = 38, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "407.2", x = 63, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "411", x = 50, y = -100, w = 50, h = 50 },  -- PLATE: BLINDER FLOOR col 11
  { layout = 8, id = "411.1", x = 38, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "411.2", x = 63, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "404", x = 150, y = 100, w = 50, h = 50 },  -- PLATE: BLINDER LX col 15
  { layout = 8, id = "404.1", x = 138, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "404.2", x = 163, y = 63, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "408", x = 150, y = 0, w = 50, h = 50 },  -- PLATE: BLINDER RISER col 15
  { layout = 8, id = "408.1", x = 138, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "408.2", x = 163, y = -37, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 8, id = "412", x = 150, y = -100, w = 50, h = 50 },  -- PLATE: BLINDER FLOOR col 15
  { layout = 8, id = "412.1", x = 138, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 1
  { layout = 8, id = "412.2", x = 163, y = -137, w = 25, h = 25, part = true },  -- PLATE: part 2
  { layout = 10, id = "303", x = -200, y = -50, w = 50, h = 50 },  -- STROBE: STROBE FLOOR col 1
  { layout = 10, id = "303.1", x = -212, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "303.2", x = -187, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "301", x = -100, y = 50, w = 50, h = 50 },  -- STROBE: STROBE RISER col 5
  { layout = 10, id = "301.1", x = -112, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "301.2", x = -87, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "304", x = 0, y = -50, w = 50, h = 50 },  -- STROBE: STROBE FLOOR col 9
  { layout = 10, id = "304.1", x = -12, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "304.2", x = 13, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "306", x = 38, y = -50, w = 25, h = 50 },  -- STROBE: STROBE FLOOR col 10 dummy
  { layout = 10, id = "306.1", x = 31, y = -87, w = 13, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "306.2", x = 44, y = -87, w = 13, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "302", x = 100, y = 50, w = 50, h = 50 },  -- STROBE: STROBE RISER col 13
  { layout = 10, id = "302.1", x = 88, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "302.2", x = 113, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "305", x = 200, y = -50, w = 50, h = 50 },  -- STROBE: STROBE FLOOR col 17
  { layout = 10, id = "305.1", x = 188, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "305.2", x = 213, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 12, id = "401", x = -150, y = 100, w = 50, h = 50 },  -- BLINDER: BLINDER LX col 3
  { layout = 12, id = "401.1", x = -162, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "401.2", x = -137, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "405", x = -150, y = 0, w = 50, h = 50 },  -- BLINDER: BLINDER RISER col 3
  { layout = 12, id = "405.1", x = -162, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "405.2", x = -137, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "409", x = -150, y = -100, w = 50, h = 50 },  -- BLINDER: BLINDER FLOOR col 3
  { layout = 12, id = "409.1", x = -162, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "409.2", x = -137, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "402", x = -50, y = 100, w = 50, h = 50 },  -- BLINDER: BLINDER LX col 7
  { layout = 12, id = "402.1", x = -62, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "402.2", x = -37, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "406", x = -50, y = 0, w = 50, h = 50 },  -- BLINDER: BLINDER RISER col 7
  { layout = 12, id = "406.1", x = -62, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "406.2", x = -37, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "410", x = -50, y = -100, w = 50, h = 50 },  -- BLINDER: BLINDER FLOOR col 7
  { layout = 12, id = "410.1", x = -62, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "410.2", x = -37, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "403", x = 50, y = 100, w = 50, h = 50 },  -- BLINDER: BLINDER LX col 11
  { layout = 12, id = "403.1", x = 38, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "403.2", x = 63, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "407", x = 50, y = 0, w = 50, h = 50 },  -- BLINDER: BLINDER RISER col 11
  { layout = 12, id = "407.1", x = 38, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "407.2", x = 63, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "411", x = 50, y = -100, w = 50, h = 50 },  -- BLINDER: BLINDER FLOOR col 11
  { layout = 12, id = "411.1", x = 38, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "411.2", x = 63, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "404", x = 150, y = 100, w = 50, h = 50 },  -- BLINDER: BLINDER LX col 15
  { layout = 12, id = "404.1", x = 138, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "404.2", x = 163, y = 63, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "408", x = 150, y = 0, w = 50, h = 50 },  -- BLINDER: BLINDER RISER col 15
  { layout = 12, id = "408.1", x = 138, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "408.2", x = 163, y = -37, w = 25, h = 25, part = true },  -- BLINDER: part 2
  { layout = 12, id = "412", x = 150, y = -100, w = 50, h = 50 },  -- BLINDER: BLINDER FLOOR col 15
  { layout = 12, id = "412.1", x = 138, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 1
  { layout = 12, id = "412.2", x = 163, y = -137, w = 25, h = 25, part = true },  -- BLINDER: part 2
}
-- END GENERATED: layouts

-- BEGIN GENERATED: groups (tools/rig.py lua venues/stavanger/rules.yaml --inventory WOT_inventory_20261205_163450.json.gz)
-- Per group: pool number and name (NBSP read as a space) as in the inventory; cells = {id, x, y}.
local GROUP_TARGETS = {
  { no = 1, name = "WASH LIN", layout = "lin", cells = { { "101", 0, 0 }, { "102", 1, 0 }, { "103", 2, 0 }, { "104", 3, 0 }, { "105", 4, 0 }, { "106", 5, 0 }, { "107", 6, 0 }, { "108", 7, 0 } } },  -- rule WASH LIN
  { no = 2, name = "WASH GRID", layout = "grid", cells = { { "101", 0, 0 }, { "102", 1, 0 }, { "103", 2, 0 }, { "104", 3, 0 }, { "105", 4, 0 }, { "106", 5, 0 }, { "107", 6, 0 }, { "108", 7, 0 } } },  -- rule WASH (GRID|XY)
  { no = 19, name = "WASH XY", layout = "grid", cells = { { "101", 0, 0 }, { "102", 1, 0 }, { "103", 2, 0 }, { "104", 3, 0 }, { "105", 4, 0 }, { "106", 5, 0 }, { "107", 6, 0 }, { "108", 7, 0 } } },  -- rule WASH (GRID|XY)
  { no = 20, name = "WASH SYM", layout = "sym", cells = { { "105", 0, 0 }, { "106", 1, 0 }, { "107", 2, 0 }, { "108", 3, 0 }, { "101", 4, 0 }, { "102", 5, 0 }, { "103", 6, 0 }, { "104", 7, 0 } } },  -- rule WASH SYM
  { no = 55, name = "WASH LX", layout = "lin", cells = { { "101", 0, 0 }, { "102", 1, 0 }, { "103", 2, 0 }, { "104", 3, 0 }, { "105", 4, 0 }, { "106", 5, 0 }, { "107", 6, 0 }, { "108", 7, 0 } } },  -- rule WASH LX
  { no = 37, name = "WASH LEFT", layout = "lin", cells = { { "101", 0, 0 }, { "102", 1, 0 }, { "103", 2, 0 }, { "104", 3, 0 } } },  -- rule WASH LEFT
  { no = 38, name = "WASH RIGHT", layout = "lin", cells = { { "105", 0, 0 }, { "106", 1, 0 }, { "107", 2, 0 }, { "108", 3, 0 } } },  -- rule WASH RIGHT
  { no = 56, name = "WASH FLOOR", layout = "empty", cells = {  } },  -- rule WASH FLOOR
  { no = 3, name = "SPOT LIN", layout = "lin", cells = { { "201", 0, 0 }, { "204", 1, 0 }, { "202", 2, 0 }, { "206", 3, 0 }, { "205", 4, 0 }, { "203", 5, 0 } } },  -- rule SPOT LIN
  { no = 4, name = "SPOT GRID", layout = "grid", cells = { { "201", 0, 0 }, { "204", 1, 1 }, { "202", 2, 0 }, { "206", 3, 0 }, { "205", 4, 1 }, { "203", 5, 0 } } },  -- rule SPOT (GRID|XY)
  { no = 21, name = "SPOT XY", layout = "grid", cells = { { "201", 0, 0 }, { "204", 1, 1 }, { "202", 2, 0 }, { "206", 3, 0 }, { "205", 4, 1 }, { "203", 5, 0 } } },  -- rule SPOT (GRID|XY)
  { no = 22, name = "SPOT SYM", layout = "sym", cells = { { "206", 0, 0 }, { "203", 1, 0 }, { "205", 2, 0 }, { "204", 3, 0 }, { "201", 4, 0 }, { "202", 5, 0 } } },  -- rule SPOT SYM
  { no = 39, name = "SPOT LEFT", layout = "lin", cells = { { "204", 0, 0 }, { "205", 1, 0 } } },  -- rule SPOT LEFT
  { no = 40, name = "SPOT RIGHT", layout = "lin", cells = { { "201", 0, 0 }, { "202", 1, 0 }, { "206", 2, 0 }, { "203", 3, 0 } } },  -- rule SPOT RIGHT
  { no = 58, name = "SPOT FLOOR", layout = "lin", cells = { { "201", 0, 0 }, { "204", 1, 0 }, { "202", 2, 0 }, { "206", 3, 0 }, { "205", 4, 0 }, { "203", 5, 0 } } },  -- rule SPOT FLOOR
  { no = 57, name = "SPOT LX", layout = "empty", cells = {  } },  -- rule SPOT LX
  { no = 9, name = "STROBE LIN", layout = "lin", cells = { { "303.1", 0, 0 }, { "301.1", 1, 0 }, { "304.1", 2, 0 }, { "306.1", 3, 0 }, { "302.1", 4, 0 }, { "305.1", 5, 0 } } },  -- rule STROBE LIN
  { no = 10, name = "STROBE GRID", layout = "grid", cells = { { "303.1", 0, 1 }, { "301.1", 1, 0 }, { "304.1", 2, 1 }, { "306.1", 3, 1 }, { "302.1", 4, 0 }, { "305.1", 5, 1 } } },  -- rule STROBE (GRID|XY|SYM)
  { no = 27, name = "STROBE XY", layout = "grid", cells = { { "303.1", 0, 1 }, { "301.1", 1, 0 }, { "304.1", 2, 1 }, { "306.1", 3, 1 }, { "302.1", 4, 0 }, { "305.1", 5, 1 } } },  -- rule STROBE (GRID|XY|SYM)
  { no = 28, name = "STROBE SYM", layout = "grid", cells = { { "303.1", 0, 1 }, { "301.1", 1, 0 }, { "304.1", 2, 1 }, { "306.1", 3, 1 }, { "302.1", 4, 0 }, { "305.1", 5, 1 } } },  -- rule STROBE (GRID|XY|SYM)
  { no = 45, name = "STROBE LEFT", layout = "lin", cells = { { "303.1", 0, 0 }, { "304.1", 1, 0 }, { "306.1", 2, 0 }, { "305.1", 3, 0 } } },  -- rule STROBE LEFT
  { no = 46, name = "STROBE RIGHT", layout = "lin", cells = { { "301.1", 0, 0 }, { "302.1", 1, 0 } } },  -- rule STROBE RIGHT
  { no = 64, name = "STROBE FLOOR", layout = "lin", cells = { { "303.1", 0, 0 }, { "301.1", 1, 0 }, { "304.1", 2, 0 }, { "306.1", 3, 0 }, { "302.1", 4, 0 }, { "305.1", 5, 0 } } },  -- rule STROBE FLOOR
  { no = 63, name = "STROBE LX", layout = "empty", cells = {  } },  -- rule STROBE LX
  { no = 11, name = "BLINDER LIN", layout = "lin", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 1, 0 }, { "405.1", 1, 0 }, { "405.2", 1, 0 }, { "409", 2, 0 }, { "409.1", 2, 0 }, { "409.2", 2, 0 }, { "402", 3, 0 }, { "402.1", 3, 0 }, { "402.2", 3, 0 }, { "406", 4, 0 }, { "406.1", 4, 0 }, { "406.2", 4, 0 }, { "410", 5, 0 }, { "410.1", 5, 0 }, { "410.2", 5, 0 }, { "403", 6, 0 }, { "403.1", 6, 0 }, { "403.2", 6, 0 }, { "407", 7, 0 }, { "407.1", 7, 0 }, { "407.2", 7, 0 }, { "411", 8, 0 }, { "411.1", 8, 0 }, { "411.2", 8, 0 }, { "404", 9, 0 }, { "404.1", 9, 0 }, { "404.2", 9, 0 }, { "408", 10, 0 }, { "408.1", 10, 0 }, { "408.2", 10, 0 }, { "412", 11, 0 }, { "412.1", 11, 0 }, { "412.2", 11, 0 } } },  -- rule BLINDER LIN
  { no = 30, name = "BLINDER SYM", layout = "sym", cells = { { "407", 0, 0 }, { "407.1", 0, 0 }, { "407.2", 0, 0 }, { "403", 1, 0 }, { "403.1", 1, 0 }, { "403.2", 1, 0 }, { "404", 2, 0 }, { "404.1", 2, 0 }, { "404.2", 2, 0 }, { "408", 3, 0 }, { "408.1", 3, 0 }, { "408.2", 3, 0 }, { "412", 4, 0 }, { "412.1", 4, 0 }, { "412.2", 4, 0 }, { "411", 5, 0 }, { "411.1", 5, 0 }, { "411.2", 5, 0 }, { "410", 6, 0 }, { "410.1", 6, 0 }, { "410.2", 6, 0 }, { "409", 7, 0 }, { "409.1", 7, 0 }, { "409.2", 7, 0 }, { "405", 8, 0 }, { "405.1", 8, 0 }, { "405.2", 8, 0 }, { "401", 9, 0 }, { "401.1", 9, 0 }, { "401.2", 9, 0 }, { "402", 10, 0 }, { "402.1", 10, 0 }, { "402.2", 10, 0 }, { "406", 11, 0 }, { "406.1", 11, 0 }, { "406.2", 11, 0 } } },  -- rule BLINDER SYM
  { no = 12, name = "BLINDER GRID", layout = "grid", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 0, 1 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409", 0, 2 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406", 1, 1 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410", 1, 2 }, { "410.1", 1, 2 }, { "410.2", 1, 2 }, { "403", 2, 0 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "407", 2, 1 }, { "407.1", 2, 1 }, { "407.2", 2, 1 }, { "411", 2, 2 }, { "411.1", 2, 2 }, { "411.2", 2, 2 }, { "404", 3, 0 }, { "404.1", 3, 0 }, { "404.2", 3, 0 }, { "408", 3, 1 }, { "408.1", 3, 1 }, { "408.2", 3, 1 }, { "412", 3, 2 }, { "412.1", 3, 2 }, { "412.2", 3, 2 } } },  -- rule BLINDER (GRID|XY)
  { no = 29, name = "BLINDER XY", layout = "grid", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 0, 1 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409", 0, 2 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406", 1, 1 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410", 1, 2 }, { "410.1", 1, 2 }, { "410.2", 1, 2 }, { "403", 2, 0 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "407", 2, 1 }, { "407.1", 2, 1 }, { "407.2", 2, 1 }, { "411", 2, 2 }, { "411.1", 2, 2 }, { "411.2", 2, 2 }, { "404", 3, 0 }, { "404.1", 3, 0 }, { "404.2", 3, 0 }, { "408", 3, 1 }, { "408.1", 3, 1 }, { "408.2", 3, 1 }, { "412", 3, 2 }, { "412.1", 3, 2 }, { "412.2", 3, 2 } } },  -- rule BLINDER (GRID|XY)
  { no = 47, name = "BLINDER LEFT", layout = "grid", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 0, 1 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409", 0, 2 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406", 1, 1 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410", 1, 2 }, { "410.1", 1, 2 }, { "410.2", 1, 2 } } },  -- rule BLINDER LEFT
  { no = 48, name = "BLINDER RIGHT", layout = "grid", cells = { { "403", 0, 0 }, { "403.1", 0, 0 }, { "403.2", 0, 0 }, { "407", 0, 1 }, { "407.1", 0, 1 }, { "407.2", 0, 1 }, { "411", 0, 2 }, { "411.1", 0, 2 }, { "411.2", 0, 2 }, { "404", 1, 0 }, { "404.1", 1, 0 }, { "404.2", 1, 0 }, { "408", 1, 1 }, { "408.1", 1, 1 }, { "408.2", 1, 1 }, { "412", 1, 2 }, { "412.1", 1, 2 }, { "412.2", 1, 2 } } },  -- rule BLINDER RIGHT
  { no = 65, name = "BLINDER LX", layout = "lin", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "403", 2, 0 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "404", 3, 0 }, { "404.1", 3, 0 }, { "404.2", 3, 0 } } },  -- rule BLINDER LX
  { no = 66, name = "BLINDER FLOOR", layout = "grid", cells = { { "405", 0, 0 }, { "405.1", 0, 0 }, { "405.2", 0, 0 }, { "409", 0, 1 }, { "409.1", 0, 1 }, { "409.2", 0, 1 }, { "406", 1, 0 }, { "406.1", 1, 0 }, { "406.2", 1, 0 }, { "410", 1, 1 }, { "410.1", 1, 1 }, { "410.2", 1, 1 }, { "407", 2, 0 }, { "407.1", 2, 0 }, { "407.2", 2, 0 }, { "411", 2, 1 }, { "411.1", 2, 1 }, { "411.2", 2, 1 }, { "408", 3, 0 }, { "408.1", 3, 0 }, { "408.2", 3, 0 }, { "412", 3, 1 }, { "412.1", 3, 1 }, { "412.2", 3, 1 } } },  -- rule BLINDER FLOOR
  { no = 7, name = "PLATE LIN", layout = "lin", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 1, 0 }, { "405.1", 1, 0 }, { "405.2", 1, 0 }, { "409", 2, 0 }, { "409.1", 2, 0 }, { "409.2", 2, 0 }, { "402", 3, 0 }, { "402.1", 3, 0 }, { "402.2", 3, 0 }, { "406", 4, 0 }, { "406.1", 4, 0 }, { "406.2", 4, 0 }, { "410", 5, 0 }, { "410.1", 5, 0 }, { "410.2", 5, 0 }, { "403", 6, 0 }, { "403.1", 6, 0 }, { "403.2", 6, 0 }, { "407", 7, 0 }, { "407.1", 7, 0 }, { "407.2", 7, 0 }, { "411", 8, 0 }, { "411.1", 8, 0 }, { "411.2", 8, 0 }, { "404", 9, 0 }, { "404.1", 9, 0 }, { "404.2", 9, 0 }, { "408", 10, 0 }, { "408.1", 10, 0 }, { "408.2", 10, 0 }, { "412", 11, 0 }, { "412.1", 11, 0 }, { "412.2", 11, 0 } } },  -- rule PLATE LIN
  { no = 43, name = "PLATE LEFT", layout = "grid", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 0, 1 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409", 0, 2 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406", 1, 1 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410", 1, 2 }, { "410.1", 1, 2 }, { "410.2", 1, 2 } } },  -- rule PLATE LEFT
  { no = 44, name = "PLATE RIGHT", layout = "grid", cells = { { "403", 0, 0 }, { "403.1", 0, 0 }, { "403.2", 0, 0 }, { "407", 0, 1 }, { "407.1", 0, 1 }, { "407.2", 0, 1 }, { "411", 0, 2 }, { "411.1", 0, 2 }, { "411.2", 0, 2 }, { "404", 1, 0 }, { "404.1", 1, 0 }, { "404.2", 1, 0 }, { "408", 1, 1 }, { "408.1", 1, 1 }, { "408.2", 1, 1 }, { "412", 1, 2 }, { "412.1", 1, 2 }, { "412.2", 1, 2 } } },  -- rule PLATE RIGHT
  { no = 61, name = "PLATE LX", layout = "lin", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "403", 2, 0 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "404", 3, 0 }, { "404.1", 3, 0 }, { "404.2", 3, 0 } } },  -- rule PLATE LX
  { no = 62, name = "PLATE FLOOR", layout = "grid", cells = { { "405", 0, 0 }, { "405.1", 0, 0 }, { "405.2", 0, 0 }, { "409", 0, 1 }, { "409.1", 0, 1 }, { "409.2", 0, 1 }, { "406", 1, 0 }, { "406.1", 1, 0 }, { "406.2", 1, 0 }, { "410", 1, 1 }, { "410.1", 1, 1 }, { "410.2", 1, 1 }, { "407", 2, 0 }, { "407.1", 2, 0 }, { "407.2", 2, 0 }, { "411", 2, 1 }, { "411.1", 2, 1 }, { "411.2", 2, 1 }, { "408", 3, 0 }, { "408.1", 3, 0 }, { "408.2", 3, 0 }, { "412", 3, 1 }, { "412.1", 3, 1 }, { "412.2", 3, 1 } } },  -- rule PLATE FLOOR
  { no = 26, name = "PLATE SYM", layout = "sym", cells = { { "407", 0, 0 }, { "407.1", 0, 0 }, { "407.2", 0, 0 }, { "403", 1, 0 }, { "403.1", 1, 0 }, { "403.2", 1, 0 }, { "404", 2, 0 }, { "404.1", 2, 0 }, { "404.2", 2, 0 }, { "408", 3, 0 }, { "408.1", 3, 0 }, { "408.2", 3, 0 }, { "412", 4, 0 }, { "412.1", 4, 0 }, { "412.2", 4, 0 }, { "411", 5, 0 }, { "411.1", 5, 0 }, { "411.2", 5, 0 }, { "410", 6, 0 }, { "410.1", 6, 0 }, { "410.2", 6, 0 }, { "409", 7, 0 }, { "409.1", 7, 0 }, { "409.2", 7, 0 }, { "405", 8, 0 }, { "405.1", 8, 0 }, { "405.2", 8, 0 }, { "401", 9, 0 }, { "401.1", 9, 0 }, { "401.2", 9, 0 }, { "402", 10, 0 }, { "402.1", 10, 0 }, { "402.2", 10, 0 }, { "406", 11, 0 }, { "406.1", 11, 0 }, { "406.2", 11, 0 } } },  -- rule PLATE SYM
  { no = 8, name = "PLATE GRID", layout = "grid", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 0, 1 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409", 0, 2 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406", 1, 1 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410", 1, 2 }, { "410.1", 1, 2 }, { "410.2", 1, 2 }, { "403", 2, 0 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "407", 2, 1 }, { "407.1", 2, 1 }, { "407.2", 2, 1 }, { "411", 2, 2 }, { "411.1", 2, 2 }, { "411.2", 2, 2 }, { "404", 3, 0 }, { "404.1", 3, 0 }, { "404.2", 3, 0 }, { "408", 3, 1 }, { "408.1", 3, 1 }, { "408.2", 3, 1 }, { "412", 3, 2 }, { "412.1", 3, 2 }, { "412.2", 3, 2 } } },  -- rule PLATE .*
  { no = 25, name = "PLATE XY", layout = "grid", cells = { { "401", 0, 0 }, { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405", 0, 1 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409", 0, 2 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402", 1, 0 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406", 1, 1 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410", 1, 2 }, { "410.1", 1, 2 }, { "410.2", 1, 2 }, { "403", 2, 0 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "407", 2, 1 }, { "407.1", 2, 1 }, { "407.2", 2, 1 }, { "411", 2, 2 }, { "411.1", 2, 2 }, { "411.2", 2, 2 }, { "404", 3, 0 }, { "404.1", 3, 0 }, { "404.2", 3, 0 }, { "408", 3, 1 }, { "408.1", 3, 1 }, { "408.2", 3, 1 }, { "412", 3, 2 }, { "412.1", 3, 2 }, { "412.2", 3, 2 } } },  -- rule PLATE .*
  { no = 126, name = "COLOR 1", layout = "lin", cells = { { "101", 0, 0 }, { "401", 1, 0 }, { "401.1", 1, 0 }, { "401.2", 1, 0 }, { "405", 2, 0 }, { "405.1", 2, 0 }, { "405.2", 2, 0 }, { "409", 3, 0 }, { "409.1", 3, 0 }, { "409.2", 3, 0 }, { "102", 4, 0 }, { "103", 5, 0 }, { "402", 6, 0 }, { "402.1", 6, 0 }, { "402.2", 6, 0 }, { "406", 7, 0 }, { "406.1", 7, 0 }, { "406.2", 7, 0 }, { "410", 8, 0 }, { "410.1", 8, 0 }, { "410.2", 8, 0 }, { "104", 9, 0 }, { "105", 10, 0 }, { "403", 11, 0 }, { "403.1", 11, 0 }, { "403.2", 11, 0 }, { "407", 12, 0 }, { "407.1", 12, 0 }, { "407.2", 12, 0 }, { "411", 13, 0 }, { "411.1", 13, 0 }, { "411.2", 13, 0 }, { "106", 14, 0 }, { "107", 15, 0 }, { "404", 16, 0 }, { "404.1", 16, 0 }, { "404.2", 16, 0 }, { "408", 17, 0 }, { "408.1", 17, 0 }, { "408.2", 17, 0 }, { "412", 18, 0 }, { "412.1", 18, 0 }, { "412.2", 18, 0 }, { "108", 19, 0 } } },  -- rule COLOR 1|row1
  { no = 144, name = "row1", layout = "lin", cells = { { "101", 0, 0 }, { "401", 1, 0 }, { "401.1", 1, 0 }, { "401.2", 1, 0 }, { "405", 2, 0 }, { "405.1", 2, 0 }, { "405.2", 2, 0 }, { "409", 3, 0 }, { "409.1", 3, 0 }, { "409.2", 3, 0 }, { "102", 4, 0 }, { "103", 5, 0 }, { "402", 6, 0 }, { "402.1", 6, 0 }, { "402.2", 6, 0 }, { "406", 7, 0 }, { "406.1", 7, 0 }, { "406.2", 7, 0 }, { "410", 8, 0 }, { "410.1", 8, 0 }, { "410.2", 8, 0 }, { "104", 9, 0 }, { "105", 10, 0 }, { "403", 11, 0 }, { "403.1", 11, 0 }, { "403.2", 11, 0 }, { "407", 12, 0 }, { "407.1", 12, 0 }, { "407.2", 12, 0 }, { "411", 13, 0 }, { "411.1", 13, 0 }, { "411.2", 13, 0 }, { "106", 14, 0 }, { "107", 15, 0 }, { "404", 16, 0 }, { "404.1", 16, 0 }, { "404.2", 16, 0 }, { "408", 17, 0 }, { "408.1", 17, 0 }, { "408.2", 17, 0 }, { "412", 18, 0 }, { "412.1", 18, 0 }, { "412.2", 18, 0 }, { "108", 19, 0 } } },  -- rule COLOR 1|row1
  { no = 127, name = "COLOR 2", layout = "lin", cells = { { "201", 0, 0 }, { "204", 1, 0 }, { "202", 2, 0 }, { "206", 3, 0 }, { "205", 4, 0 }, { "203", 5, 0 } } },  -- rule COLOR 2|row2
  { no = 145, name = "row2", layout = "lin", cells = { { "201", 0, 0 }, { "204", 1, 0 }, { "202", 2, 0 }, { "206", 3, 0 }, { "205", 4, 0 }, { "203", 5, 0 } } },  -- rule COLOR 2|row2
  { no = 67, name = "STROBE ALL", layout = "grid", cells = { { "303.1", 0, 2 }, { "401", 1, 0 }, { "401.1", 1, 0 }, { "401.2", 1, 0 }, { "405", 1, 1 }, { "405.1", 1, 1 }, { "405.2", 1, 1 }, { "409", 1, 2 }, { "409.1", 1, 2 }, { "409.2", 1, 2 }, { "301.1", 2, 1 }, { "402", 3, 0 }, { "402.1", 3, 0 }, { "402.2", 3, 0 }, { "406", 3, 1 }, { "406.1", 3, 1 }, { "406.2", 3, 1 }, { "410", 3, 2 }, { "410.1", 3, 2 }, { "410.2", 3, 2 }, { "304.1", 4, 2 }, { "306.1", 5, 2 }, { "403", 6, 0 }, { "403.1", 6, 0 }, { "403.2", 6, 0 }, { "407", 6, 1 }, { "407.1", 6, 1 }, { "407.2", 6, 1 }, { "411", 6, 2 }, { "411.1", 6, 2 }, { "411.2", 6, 2 }, { "302.1", 7, 1 }, { "404", 8, 0 }, { "404.1", 8, 0 }, { "404.2", 8, 0 }, { "408", 8, 1 }, { "408.1", 8, 1 }, { "408.2", 8, 1 }, { "412", 8, 2 }, { "412.1", 8, 2 }, { "412.2", 8, 2 }, { "305.1", 9, 2 } } },  -- rule new: STROBE ALL
  { no = 68, name = "VDO MASTER", layout = "lin", cells = { { "401", 0, 0 }, { "405", 1, 0 }, { "409", 2, 0 }, { "402", 3, 0 }, { "406", 4, 0 }, { "410", 5, 0 }, { "403", 6, 0 }, { "407", 7, 0 }, { "411", 8, 0 }, { "404", 9, 0 }, { "408", 10, 0 }, { "412", 11, 0 } } },  -- rule new: VDO MASTER
  { no = 69, name = "VDO PARTS LIN", layout = "lin", cells = { { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405.1", 1, 0 }, { "405.2", 1, 0 }, { "409.1", 2, 0 }, { "409.2", 2, 0 }, { "402.1", 3, 0 }, { "402.2", 3, 0 }, { "406.1", 4, 0 }, { "406.2", 4, 0 }, { "410.1", 5, 0 }, { "410.2", 5, 0 }, { "403.1", 6, 0 }, { "403.2", 6, 0 }, { "407.1", 7, 0 }, { "407.2", 7, 0 }, { "411.1", 8, 0 }, { "411.2", 8, 0 }, { "404.1", 9, 0 }, { "404.2", 9, 0 }, { "408.1", 10, 0 }, { "408.2", 10, 0 }, { "412.1", 11, 0 }, { "412.2", 11, 0 } } },  -- rule new: VDO PARTS LIN
  { no = 70, name = "VDO PARTS GRID", layout = "grid", cells = { { "401.1", 0, 0 }, { "401.2", 0, 0 }, { "405.1", 0, 1 }, { "405.2", 0, 1 }, { "409.1", 0, 2 }, { "409.2", 0, 2 }, { "402.1", 1, 0 }, { "402.2", 1, 0 }, { "406.1", 1, 1 }, { "406.2", 1, 1 }, { "410.1", 1, 2 }, { "410.2", 1, 2 }, { "403.1", 2, 0 }, { "403.2", 2, 0 }, { "407.1", 2, 1 }, { "407.2", 2, 1 }, { "411.1", 2, 2 }, { "411.2", 2, 2 }, { "404.1", 3, 0 }, { "404.2", 3, 0 }, { "408.1", 3, 1 }, { "408.2", 3, 1 }, { "412.1", 3, 2 }, { "412.2", 3, 2 } } },  -- rule new: VDO PARTS GRID
  { no = 71, name = "VDO PARTS SYM", layout = "sym", cells = { { "407.1", 0, 0 }, { "407.2", 0, 0 }, { "403.1", 1, 0 }, { "403.2", 1, 0 }, { "404.1", 2, 0 }, { "404.2", 2, 0 }, { "408.1", 3, 0 }, { "408.2", 3, 0 }, { "412.1", 4, 0 }, { "412.2", 4, 0 }, { "411.1", 5, 0 }, { "411.2", 5, 0 }, { "410.1", 6, 0 }, { "410.2", 6, 0 }, { "409.1", 7, 0 }, { "409.2", 7, 0 }, { "405.1", 8, 0 }, { "405.2", 8, 0 }, { "401.1", 9, 0 }, { "401.2", 9, 0 }, { "402.1", 10, 0 }, { "402.2", 10, 0 }, { "406.1", 11, 0 }, { "406.2", 11, 0 } } },  -- rule new: VDO PARTS SYM
  { no = 72, name = "VDO BEAMS", new = true, layout = "lin", cells = { { "401.1", 0, 0 }, { "405.1", 1, 0 }, { "409.1", 2, 0 }, { "402.1", 3, 0 }, { "406.1", 4, 0 }, { "410.1", 5, 0 }, { "403.1", 6, 0 }, { "407.1", 7, 0 }, { "411.1", 8, 0 }, { "404.1", 9, 0 }, { "408.1", 10, 0 }, { "412.1", 11, 0 } } },  -- rule new: VDO BEAMS
  { no = 81, name = "STROBE BL LIN", layout = "lin", cells = { { "303.2", 0, 0 }, { "301.2", 1, 0 }, { "304.2", 2, 0 }, { "306.2", 3, 0 }, { "302.2", 4, 0 }, { "305.2", 5, 0 } } },  -- rule mirror of STROBE LIN
  { no = 82, name = "STROBE BL GRID", layout = "grid", cells = { { "303.2", 0, 1 }, { "301.2", 1, 0 }, { "304.2", 2, 1 }, { "306.2", 3, 1 }, { "302.2", 4, 0 }, { "305.2", 5, 1 } } },  -- rule mirror of STROBE GRID
  { no = 99, name = "STROBE BL XY", layout = "grid", cells = { { "303.2", 0, 1 }, { "301.2", 1, 0 }, { "304.2", 2, 1 }, { "306.2", 3, 1 }, { "302.2", 4, 0 }, { "305.2", 5, 1 } } },  -- rule mirror of STROBE XY
  { no = 100, name = "STROBE BL SYM", layout = "grid", cells = { { "303.2", 0, 1 }, { "301.2", 1, 0 }, { "304.2", 2, 1 }, { "306.2", 3, 1 }, { "302.2", 4, 0 }, { "305.2", 5, 1 } } },  -- rule mirror of STROBE SYM
  { no = 117, name = "STROBE BL LEFT", layout = "lin", cells = { { "303.2", 0, 0 }, { "304.2", 1, 0 }, { "306.2", 2, 0 }, { "305.2", 3, 0 } } },  -- rule mirror of STROBE LEFT
  { no = 118, name = "STROBE BL RIGHT", layout = "lin", cells = { { "301.2", 0, 0 }, { "302.2", 1, 0 } } },  -- rule mirror of STROBE RIGHT
  { no = 136, name = "STROBE BL FLOOR", layout = "lin", cells = { { "303.2", 0, 0 }, { "301.2", 1, 0 }, { "304.2", 2, 0 }, { "306.2", 3, 0 }, { "302.2", 4, 0 }, { "305.2", 5, 0 } } },  -- rule mirror of STROBE FLOOR
  { no = 83, name = "BOLD BL LIN", layout = "lin", cells = { { "401.2", 0, 0 }, { "405.2", 1, 0 }, { "409.2", 2, 0 }, { "402.2", 3, 0 }, { "406.2", 4, 0 }, { "410.2", 5, 0 }, { "403.2", 6, 0 }, { "407.2", 7, 0 }, { "411.2", 8, 0 }, { "404.2", 9, 0 }, { "408.2", 10, 0 }, { "412.2", 11, 0 } } },  -- rule mirror of BLINDER LIN
  { no = 102, name = "BOLD BL SYM", layout = "sym", cells = { { "407.2", 0, 0 }, { "403.2", 1, 0 }, { "404.2", 2, 0 }, { "408.2", 3, 0 }, { "412.2", 4, 0 }, { "411.2", 5, 0 }, { "410.2", 6, 0 }, { "409.2", 7, 0 }, { "405.2", 8, 0 }, { "401.2", 9, 0 }, { "402.2", 10, 0 }, { "406.2", 11, 0 } } },  -- rule mirror of BLINDER SYM
  { no = 84, name = "BOLD BL GRID", layout = "grid", cells = { { "401.2", 0, 0 }, { "405.2", 0, 1 }, { "409.2", 0, 2 }, { "402.2", 1, 0 }, { "406.2", 1, 1 }, { "410.2", 1, 2 }, { "403.2", 2, 0 }, { "407.2", 2, 1 }, { "411.2", 2, 2 }, { "404.2", 3, 0 }, { "408.2", 3, 1 }, { "412.2", 3, 2 } } },  -- rule mirror of BLINDER GRID
  { no = 101, name = "BOLD BL XY", layout = "grid", cells = { { "401.2", 0, 0 }, { "405.2", 0, 1 }, { "409.2", 0, 2 }, { "402.2", 1, 0 }, { "406.2", 1, 1 }, { "410.2", 1, 2 }, { "403.2", 2, 0 }, { "407.2", 2, 1 }, { "411.2", 2, 2 }, { "404.2", 3, 0 }, { "408.2", 3, 1 }, { "412.2", 3, 2 } } },  -- rule mirror of BLINDER XY
  { no = 119, name = "BOLD BL LEFT", layout = "grid", cells = { { "401.2", 0, 0 }, { "405.2", 0, 1 }, { "409.2", 0, 2 }, { "402.2", 1, 0 }, { "406.2", 1, 1 }, { "410.2", 1, 2 } } },  -- rule mirror of BLINDER LEFT
  { no = 120, name = "BOLD BL RIGHT", layout = "grid", cells = { { "403.2", 0, 0 }, { "407.2", 0, 1 }, { "411.2", 0, 2 }, { "404.2", 1, 0 }, { "408.2", 1, 1 }, { "412.2", 1, 2 } } },  -- rule mirror of BLINDER RIGHT
  { no = 137, name = "BOLD BL LX", layout = "lin", cells = { { "401.2", 0, 0 }, { "402.2", 1, 0 }, { "403.2", 2, 0 }, { "404.2", 3, 0 } } },  -- rule mirror of BLINDER LX
  { no = 138, name = "BOLD BL FLOOR", layout = "grid", cells = { { "405.2", 0, 0 }, { "409.2", 0, 1 }, { "406.2", 1, 0 }, { "410.2", 1, 1 }, { "407.2", 2, 0 }, { "411.2", 2, 1 }, { "408.2", 3, 0 }, { "412.2", 3, 1 } } },  -- rule mirror of BLINDER FLOOR
  { no = 139, name = "STROBE BL ALL", layout = "grid", cells = { { "303.2", 0, 2 }, { "401.2", 1, 0 }, { "405.2", 1, 1 }, { "409.2", 1, 2 }, { "301.2", 2, 1 }, { "402.2", 3, 0 }, { "406.2", 3, 1 }, { "410.2", 3, 2 }, { "304.2", 4, 2 }, { "306.2", 5, 2 }, { "403.2", 6, 0 }, { "407.2", 6, 1 }, { "411.2", 6, 2 }, { "302.2", 7, 1 }, { "404.2", 8, 0 }, { "408.2", 8, 1 }, { "412.2", 8, 2 }, { "305.2", 9, 2 } } },  -- rule mirror of STROBE ALL
}
-- END GENERATED: groups

-- Position and rotation (fixtures and objects); objects can also set their scale.
local PROPS = {
  { key = "x",  prop = "PosX", read = "POSX", tol = 0.005, fmt = "%.3f" },
  { key = "y",  prop = "PosY", read = "POSY", tol = 0.005, fmt = "%.3f" },
  { key = "z",  prop = "PosZ", read = "POSZ", tol = 0.005, fmt = "%.3f" },
  { key = "rx", prop = "RotX", read = "ROTX", tol = 0.05,  fmt = "%.2f", angle = true },
  { key = "ry", prop = "RotY", read = "ROTY", tol = 0.05,  fmt = "%.2f", angle = true },
  { key = "rz", prop = "RotZ", read = "ROTZ", tol = 0.05,  fmt = "%.2f", angle = true },
}
local ALL_PROPS = {}
for _, p in ipairs(PROPS) do ALL_PROPS[#ALL_PROPS + 1] = p end
for _, p in ipairs({
  { key = "sx", prop = "ScaleX", read = "SCALEX", tol = 0.005, fmt = "%.3f" },
  { key = "sy", prop = "ScaleY", read = "SCALEY", tol = 0.005, fmt = "%.3f" },
  { key = "sz", prop = "ScaleZ", read = "SCALEZ", tol = 0.005, fmt = "%.3f" },
}) do ALL_PROPS[#ALL_PROPS + 1] = p end

-- Layout elements: position (centre, assumed) and size, in layout units.
local LAYOUT_PROPS = {
  { key = "x", prop = "PosX",   read = "POSX",   tol = 0.5, int = true },
  { key = "y", prop = "PosY",   read = "POSY",   tol = 0.5, int = true },
  { key = "w", prop = "Width",  read = "WIDTH",  tol = 0.5, int = true },
  { key = "h", prop = "Height", read = "HEIGHT", tol = 0.5, int = true },
}

local function fmtv(p, v)
  if p.int then return string.format("%d", math.floor(v + 0.5)) end
  return string.format(p.fmt, v)
end

------------------------------------------------------------------------------
-- helpers (state is reset at the start of every run: onPC keeps it between runs)
------------------------------------------------------------------------------
local ROLE = nil
pcall(function() ROLE = Enums.Roles.Display end)   -- Get(h, prop, role) -> string

local report, counter = nil, 0

local function note(fmt, ...)
  local msg = string.format(fmt, ...)
  report.log[#report.log + 1] = msg
  Printf("WOT_Tools: %s", msg)
end

local function warn(fmt, ...)
  local msg = string.format(fmt, ...)
  report.warnings[#report.warnings + 1] = msg
  ErrPrintf("WOT_Tools: %s", msg)
end

local function breathe()
  counter = counter + 1
  if counter % YIELD_EVERY == 0 then pcall(coroutine.yield, 0) end
end

-- Ask in onPC before an apply. Lets onPC settle first, and records what Confirm returned and
-- how long the dialog was open (2026-12-03 07:22 a groups apply came back cancelled about a
-- second after the dialog opened, and the old code didn't record why).
local function askConfirm(title, message)
  local function clock() local ok, t = pcall(Time); return ok and t or nil end
  pcall(coroutine.yield, 0.5)
  local t0, c0 = os.time(), clock()
  local okC, yes = pcall(Confirm, title, message)
  report.confirm = { ok = okC, value = tostring(yes), valueType = type(yes),
                     seconds = os.time() - t0, timeStart = c0, timeEnd = clock() }
  if okC and yes == true then return true end
  report.cancelled = true
  note("cancelled: Confirm returned %s (%s) after about %d s", tostring(yes),
    okC and "no error" or "error", report.confirm.seconds)
  return false
end

local function str(v)
  if v == nil then return nil end
  if type(v) == "userdata" then
    local ok, a = pcall(ToAddr, v, true)
    if ok and a then return a end
    local ok2, n = pcall(function() return v.name end)
    return ok2 and tostring(n) or tostring(v)
  end
  return tostring(v)
end

local function get(h, prop)
  if ROLE then
    local ok, v = pcall(function() return h:Get(prop, ROLE) end)
    if ok and v ~= nil then return tostring(v) end
  end
  local ok, v = pcall(function() return h:Get(prop) end)
  if ok then return str(v) end
  return nil
end

local function children(h)
  local ok, c = pcall(function() return h:Children() end)
  return (ok and c) or {}
end

local function class(h)
  local ok, c = pcall(function() return h:GetClass() end)
  return ok and tostring(c) or "?"
end

local function addr(h, withName)
  local ok, a = pcall(ToAddr, h, withName and true or false)
  return ok and a or nil
end

-- "-6.000", " 90.00°", "   0.000m" -> number
local function number(s)
  if s == nil then return nil end
  return tonumber(tostring(s):match("%-?%d+%.?%d*"))
end

-- Every property with a non-empty value. names: optional list that collects all names.
local function allProps(h, names)
  local out = {}
  local okN, n = pcall(function() return h:PropertyCount() end)
  if not okN or not n then return out end
  for i = 0, n do                                   -- index base not documented
    local okName, name = pcall(function() return h:PropertyName(i) end)
    if okName and name and name ~= "" then
      if names then names[#names + 1] = name end
      local v = get(h, name)
      if v ~= nil and v ~= "" then out[name] = v end
    end
  end
  return out
end

-- Selection-only tools put their selection changes in one oops entry (CreateUndo), so Oops
-- doesn't have to step back through hundreds of selections (Oops also undoes fixture selections
-- when the user profile's "Oops Selection" is on; manual 2.5, keyword_oops.html).
local SELECTION_UNDO = nil
local OPEN_UNDO = nil          -- an apply's undo, closed by main() if the tool fails half-way

-- Cmd() treats its first argument as a format string, so escape '%'.
local function run(command, undo)
  undo = undo or SELECTION_UNDO
  local safe = command:gsub("%%", "%%%%")
  local ok, res
  if undo then ok, res = pcall(Cmd, safe, undo) else ok, res = pcall(Cmd, safe) end
  if not ok then return "Lua error: " .. tostring(res) end
  return tostring(res)
end

-- Cmd() returns "OK" in 2.5.1.1 (HelpLua says 'Ok'), so compare without case.
local function isOk(res)
  return type(res) == "string" and res:upper() == "OK"
end

-- The subfixture's own FID, or the FID of the nearest parent that has one.
local function fixtureOf(sf)
  local h, depth = sf, 0
  while h and depth < 4 do
    local fid = get(h, "FID")
    if fid and fid ~= "" and fid ~= "None" then return h, fid end
    local ok, parent = pcall(function() return h:Parent() end)
    if not ok then break end
    h, depth = parent, depth + 1
  end
  return nil, nil
end

-- FID -> Fixture handle, from the patch (the path the inventory uses).
local function patchMap()
  local map = {}
  local okC, n = pcall(GetSubfixtureCount)
  if not okC or type(n) ~= "number" then warn("GetSubfixtureCount failed"); return map end
  for i = 0, n do                                   -- index base not documented
    local okS, sf = pcall(GetSubfixture, i)
    if okS and sf and class(sf) == "Fixture" then
      local fid = tonumber(get(sf, "FID") or "")
      if fid and not map[fid] then map[fid] = sf end
    end
  end
  return map
end

------------------------------------------------------------------------------
-- JSON (same encoder as WOT_Inventory: stable key order, UTF-8 kept as is)
------------------------------------------------------------------------------
local function isArray(t)
  local n = 0
  for k in pairs(t) do
    if type(k) ~= "number" then return false end
    n = n + 1
  end
  for i = 1, n do if t[i] == nil then return false end end
  return true
end

local ESC = { ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b', ['\f'] = '\\f',
              ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function jstr(s)
  return '"' .. s:gsub('[%c"\\]', function(c)
    return ESC[c] or string.format("\\u%04x", c:byte())
  end) .. '"'
end

local function encode(v, buf, indent)
  local t = type(v)
  if t == "table" then
    local pad, pad2 = string.rep("  ", indent), string.rep("  ", indent + 1)
    if next(v) == nil then buf[#buf + 1] = "[]"; return end
    if isArray(v) then
      buf[#buf + 1] = "[\n"
      for i, x in ipairs(v) do
        buf[#buf + 1] = pad2
        encode(x, buf, indent + 1)
        buf[#buf + 1] = (i < #v) and ",\n" or "\n"
      end
      buf[#buf + 1] = pad .. "]"
    else
      local keys = {}
      for k in pairs(v) do keys[#keys + 1] = tostring(k) end
      table.sort(keys)
      buf[#buf + 1] = "{\n"
      for i, k in ipairs(keys) do
        local x = v[k]; if x == nil then x = v[tonumber(k)] end
        buf[#buf + 1] = pad2 .. jstr(k) .. ": "
        encode(x, buf, indent + 1)
        buf[#buf + 1] = (i < #keys) and ",\n" or "\n"
      end
      buf[#buf + 1] = pad .. "}"
    end
  elseif t == "string" then buf[#buf + 1] = jstr(v)
  elseif t == "number" then
    buf[#buf + 1] = (v ~= v or v == math.huge or v == -math.huge) and "null" or tostring(v)
  elseif t == "boolean" then buf[#buf + 1] = tostring(v)
  elseif v == nil then buf[#buf + 1] = "null"
  else buf[#buf + 1] = jstr(str(v) or tostring(v)) end
end

------------------------------------------------------------------------------
-- tool: positions (fixtures by FID, scene objects by name)
------------------------------------------------------------------------------
local function angleDiff(a, b)
  local d = (a - b) % 360
  if d > 180 then d = d - 360 end
  return math.abs(d)
end

local function differs(p, cur, want)
  if cur == nil then return true end
  if p.angle then return angleDiff(cur, want) > p.tol end
  return math.abs(cur - want) > p.tol
end

local function readProps(h, props)
  local cur = {}
  for _, p in ipairs(props) do cur[p.key] = number(get(h, p.read)) end
  return cur
end

-- The props a target sets: every prop whose key the target has.
local function targetProps(t)
  local list = {}
  for _, p in ipairs(ALL_PROPS) do if t[p.key] ~= nil then list[#list + 1] = p end end
  return list
end

-- Scene objects: patch fixtures without an FID, by name. Duplicate names are left alone.
local function objectMap()
  local map, dup = {}, {}
  local okC, n = pcall(GetSubfixtureCount)
  if not okC or type(n) ~= "number" then return map, dup end
  for i = 0, n do                                   -- index base not documented
    local okS, sf = pcall(GetSubfixture, i)
    if okS and sf and class(sf) == "Fixture" then
      local fid = get(sf, "FID")
      if fid == nil or fid == "" or fid == "None" then
        local nm = str(sf.name)
        if nm then
          if map[nm] then dup[nm] = true else map[nm] = sf end
        end
      end
    end
  end
  return map, dup
end

-- Position, rotation and scale of every patch fixture and object, by subfixture index.
local function snapshot()
  local snap = {}
  local okC, n = pcall(GetSubfixtureCount)
  if not okC or type(n) ~= "number" then return snap end
  for i = 0, n do
    local okS, sf = pcall(GetSubfixture, i)
    if okS and sf and class(sf) == "Fixture" then
      local vals, raw = {}, {}
      for _, p in ipairs(ALL_PROPS) do
        local v = get(sf, p.read) or ""
        vals[#vals + 1], raw[p.read] = v, v
      end
      snap[i] = { h = sf, name = str(sf.name), values = table.concat(vals, "|"), raw = raw }
    end
    breathe()
  end
  return snap
end

-- Snapshot entries whose values differ between two snapshots.
local function changedSince(a, b)
  local out = {}
  for i, x in pairs(a) do
    local y = b[i]
    if y and y.values ~= x.values then
      out[#out + 1] = { h = x.h, name = x.name, before = x.raw, after = y.raw }
    end
  end
  return out
end

------------------------------------------------------------------------------
-- Command addresses for scene objects (no FID). ToAddr's path ("Stage 1.2.10.3.2") is
-- refused by the command line ("Illegal object", 2026-12-03): its indices are Index(), one
-- higher here than the objects' No. So the dry run tries other forms, each with a no-op Set.
------------------------------------------------------------------------------
local OBJECT_FORMS = { "cmdIndex", "addrCmd", "names", "stageNoNames", "visible", "visibleName", "rootAddrCmd" }

local function cmdlineIndex(h)
  local ok, i = pcall(function() return h:CmdlineIndex() end)
  if ok and type(i) == "number" then return i end
  return nil
end

local function parentOf(h)
  local ok, p = pcall(function() return h:Parent() end)
  return ok and p or nil
end

-- Objects from the Stage down to h, or nil when no Stage is found above h.
local function stageChain(h)
  local chain, node = {}, h
  for _ = 1, 12 do
    if not node then return nil end
    table.insert(chain, 1, node)
    if class(node) == "Stage" then return chain end
    node = parentOf(node)
  end
  return nil
end

-- What each level above h looks like: class, name, Index, CmdlineIndex, No (diagnostics).
local function chainInfo(h)
  local out, node = {}, h
  for _ = 1, 8 do
    if not node then break end
    local okI, idx = pcall(function() return node:Index() end)
    local ci, parent = cmdlineIndex(node), parentOf(node)
    local ptrOk = nil
    if parent and ci then
      local okP, back = pcall(function() return parent:CmdlinePtr(ci) end)
      ptrOk = okP and back == node or false
    end
    out[#out + 1] = { class = class(node), name = str(node.name), index = okI and idx or nil,
                      cmdlineIndex = ci, no = get(node, "No"), cmdlinePtrMatches = ptrOk }
    if class(node) == "Stage" then break end
    node = parent
  end
  return out
end

local function objectAddress(h, form)
  if form == "visible" or form == "visibleName" then
    local ok, a = pcall(ToAddr, h, form == "visibleName", true)
    return ok and type(a) == "string" and a ~= "" and a or nil
  end
  if form == "addrCmd" or form == "rootAddrCmd" then
    local ok, a = pcall(function() return h:Addr(nil, false, true) end)
    if not (ok and type(a) == "string" and a ~= "") then
      ok, a = pcall(function() return h:Addr(Root(), false, true) end)
    end
    if not (ok and type(a) == "string" and a ~= "") then return nil end
    if form == "rootAddrCmd" then return a:match("^[%d%.]+$") and ("Root " .. a) or nil end
    return a
  end
  local chain = stageChain(h)
  if not chain then return nil end
  local stage, parts = chain[1], {}
  if form == "names" then
    parts[1] = 'Stage "' .. tostring(str(stage.name)) .. '"'
  else
    parts[1] = "Stage " .. tostring(cmdlineIndex(stage) or number(get(stage, "No")) or "?")
  end
  for i = 2, #chain do
    if form == "cmdIndex" then
      local ci = cmdlineIndex(chain[i])
      if not ci then return nil end
      parts[#parts + 1] = tostring(ci)
    else
      parts[#parts + 1] = '"' .. tostring(str(chain[i].name)) .. '"'
    end
  end
  return table.concat(parts, ".")
end

-- The property whose current value on h no other entry of the snapshot shares.
local function uniqueProp(h, snap, props)
  local mine = nil
  for _, s in pairs(snap) do if s.h == h then mine = s; break end end
  if not mine then return nil end
  for _, p in ipairs(props or ALL_PROPS) do
    local v = number(mine.raw[p.read])
    if v then
      local shared = false
      for _, s in pairs(snap) do
        local w = number(s.raw[p.read])
        if s.h ~= h and w and math.abs(w - v) <= p.tol then shared = true; break end
      end
      if not shared then return p, v end
    end
  end
  return nil
end

-- Syntax check for one address: Set the property whose value only h has to the value it
-- already has, under its own undo. If the address resolves to h, nothing changes. If it
-- resolves to something else, that changes; it is set back at once through the same
-- address, and the check fails. takeSnapshot: snapshot (patch) or layoutSnapshot.
local function probeAddress(h, form, address, props, takeSnapshot)
  local c = { form = form, address = address }
  local okF, r = pcall(FromAddr, address)
  if okF and r then c.fromAddr, c.fromAddrIsTarget = str(r.name), (r == h)
  else c.fromAddr = okF and "nil" or ("error: " .. tostring(r)) end
  local before = takeSnapshot()
  local p, value = uniqueProp(h, before, props)
  if not p then c.skipped = "no property value unique to the object"; return c end
  c.command = string.format('Set %s Property "%s" "%s"', address, p.prop, fmtv(p, value))
  local u = CreateUndo("WOT syntax check")
  c.result = run(c.command, u)
  c.ok = isOk(c.result)
  local others = {}
  for _, ch in ipairs(changedSince(before, takeSnapshot())) do
    if ch.h ~= h then
      others[#others + 1] = ch.name
      local old = number(ch.before[p.read])
      if old and ch.before[p.read] ~= ch.after[p.read] then
        run(string.format('Set %s Property "%s" "%s"', address, p.prop, fmtv(p, old)), u)
      end
    end
  end
  if #others > 0 then
    c.others = others
    c.restored = true
    for _, ch in ipairs(changedSince(before, takeSnapshot())) do
      if ch.h ~= h then c.restored = false end
    end
  end
  pcall(CloseUndo, u)
  c.pass = c.ok and #others == 0
  return c
end

local function probeObject(h, form, address)
  return probeAddress(h, form, address, ALL_PROPS, snapshot)
end

-- No-op syntax check: PosY set to the value it already has, under its own undo.
local function probe(target, h)
  local y = get(h, "POSY")
  local command = string.format('Set %s Property "PosY" "%s"', target, string.format("%.3f", number(y) or 0))
  local u = CreateUndo("WOT positions syntax check")
  local res = run(command, u)
  pcall(CloseUndo, u)
  return { command = command, result = res, posYBefore = y, posYAfter = get(h, "POSY"), ok = isOk(res) }
end

local function toolPositions(apply)
  report.venue = VENUE
  local map = patchMap()
  local objs, dup = objectMap()
  local H, P, T = {}, {}, {}        -- per row: handle, props to set, command target (kept out of the JSON)
  local rows, objRows = {}, {}
  local fixChanges, objChanges = 0, 0

  local function diff(row, h, props, t)
    H[row], P[row] = h, props
    row.before = readProps(h, props)
    row.change = {}
    for _, p in ipairs(props) do
      if differs(p, row.before[p.key], t[p.key]) then row.change[#row.change + 1] = p.prop end
    end
    return #row.change > 0
  end

  for _, t in ipairs(POSITIONS) do
    local row = { fid = t.fid, dummy = t.dummy or nil, target = {} }
    for _, p in ipairs(PROPS) do row.target[p.key] = t[p.key] end
    local h = map[t.fid]
    if not h then
      row.error = "fixture not found"
      warn("Fixture %d not found in the patch", t.fid)
    else
      row.name = str(h.name)
      T[row] = "Fixture " .. t.fid
      if diff(row, h, PROPS, t) then fixChanges = fixChanges + 1 end
    end
    rows[#rows + 1] = row
    breathe()
  end

  for _, t in ipairs(OBJECTS) do
    local props = targetProps(t)
    local row = { name = t.name, what = t.what, target = {} }
    for _, p in ipairs(props) do row.target[p.key] = t[p.key] end
    local h = objs[t.name]
    if dup[t.name] then
      row.error = "name not unique"
      warn("Object %s: more than one in the patch, left alone", t.name)
    elseif not h then
      row.error = "not in the patch"
      if t.optional then note("optional object %s is not in the patch: skipped", t.name)
      else warn("Object %s not found in the patch", t.name) end
    else
      row.addrNum, row.addrName = addr(h, false), addr(h, true)
      if diff(row, h, props, t) then objChanges = objChanges + 1 end
    end
    objRows[#objRows + 1] = row
  end

  report.fixtures, report.objects = rows, objRows
  report.fixturesToChange, report.objectsToChange = fixChanges, objChanges
  note("%d of %d fixtures and %d of %d objects differ from the targets", fixChanges, #POSITIONS, objChanges, #OBJECTS)

  -- Syntax checks: a dummy for "Fixture <fid>"; for objects, the address forms ToAddr gives.
  report.syntaxOk = false
  local fprobe = nil
  for _, row in ipairs(rows) do if row.dummy and H[row] then fprobe = row; break end end
  if not fprobe then for _, row in ipairs(rows) do if H[row] then fprobe = row; break end end end
  if fprobe then
    local nameBefore = str(H[fprobe].name)
    report.syntaxCheck = probe(T[fprobe], H[fprobe])
    report.syntaxCheck.nameBefore, report.syntaxCheck.nameAfter = nameBefore, str(H[fprobe].name)
    report.syntaxOk = report.syntaxCheck.ok and (report.syntaxCheck.nameAfter == nameBefore)
    note("fixture syntax check: %s -> %s", report.syntaxCheck.command, report.syntaxCheck.result)
  end
  local objForm = nil
  report.objectChecks = {}
  local first = nil
  for _, row in ipairs(objRows) do if H[row] then first = row; break end end
  if first then
    local h = H[first]
    report.objectChain = chainInfo(h)
    -- ToAddr's forms were refused 2026-12-03 ("Illegal object"): not sent again.
    local tried = {}
    if first.addrNum then tried[first.addrNum] = true end
    if first.addrName then tried[first.addrName] = true end
    for _, form in ipairs(OBJECT_FORMS) do
      if objForm then break end
      local a = objectAddress(h, form)
      if not a then
        report.objectChecks[#report.objectChecks + 1] = { form = form, object = first.name, skipped = "no address" }
      elseif tried[a] then
        report.objectChecks[#report.objectChecks + 1] = { form = form, object = first.name, address = a,
                                                          skipped = "same as an address already tried" }
      else
        tried[a] = true
        local c = probeObject(h, form, a)
        c.object = first.name
        report.objectChecks[#report.objectChecks + 1] = c
        local hit = ""
        if c.others then
          hit = string.format(" (resolved to %s: %s)", table.concat(c.others, ", "),
            c.restored and "set back" or "NOT set back, oops once in onPC")
          if not c.restored then warn("object syntax check changed %s and could not set it back: oops once", table.concat(c.others, ", ")) end
        end
        note("object syntax check (%s): %s -> %s%s", form, c.command or a, tostring(c.result or c.skipped), hit)
        if c.pass then objForm = form end
      end
    end
  end
  report.objectAddressForm = objForm
  for _, row in ipairs(objRows) do
    if H[row] and objForm then
      T[row] = objectAddress(H[row], objForm)
      row.address = T[row]
      local okF, r = pcall(FromAddr, T[row] or "")
      row.fromAddrIsTarget = okF and r ~= nil and r == H[row]
    end
  end

  if not apply then
    note("dry run: nothing changed. 'positions apply' sets the targets.")
    return
  end
  if fixChanges > 0 and not report.syntaxOk then
    warn("not applying: the fixture syntax check failed")
    return
  end
  if objChanges > 0 and not objForm then
    warn("objects left alone: no address form passed the syntax check")
  end
  local nObj = objForm and objChanges or 0
  if fixChanges + nObj == 0 then note("nothing to apply"); return end
  if not askConfirm("WOT_Tools: positions",
    string.format("Set 3D positions for %d fixtures and %d scene objects (venue %s)?\nOne undo: oops reverts all of it.",
      fixChanges, nObj, tostring(VENUE))) then return end

  local before = snapshot()
  local undo = CreateUndo("WOT positions " .. tostring(VENUE))
  local sent, failed, targeted = 0, 0, {}
  local function send(row)
    if not (H[row] and T[row] and row.change and #row.change > 0) then return end
    targeted[H[row]] = true
    row.results = {}
    for _, p in ipairs(P[row]) do
      local want = row.target[p.key]
      if differs(p, row.before[p.key], want) then
        local command = string.format('Set %s Property "%s" "%s"', T[row], p.prop, string.format(p.fmt, want))
        local res = run(command, undo)
        row.results[p.prop] = res
        sent = sent + 1
        if not isOk(res) then failed = failed + 1 end
        breathe()
      end
    end
  end
  for _, row in ipairs(rows) do send(row) end
  for _, row in ipairs(objRows) do send(row) end
  pcall(CloseUndo, undo)

  local mismatches = 0
  local function check(row)
    if not (H[row] and row.results) then return end
    row.after = readProps(H[row], P[row])
    for _, p in ipairs(P[row]) do
      if differs(p, row.after[p.key], row.target[p.key]) then
        mismatches = mismatches + 1
        row.mismatch = row.mismatch or {}
        row.mismatch[#row.mismatch + 1] = p.prop
      end
    end
  end
  for _, row in ipairs(rows) do check(row) end
  for _, row in ipairs(objRows) do check(row) end

  local after, unexpected = snapshot(), {}
  for i, b in pairs(before) do
    local a = after[i]
    if a and a.values ~= b.values and not targeted[b.h] then
      unexpected[#unexpected + 1] = { name = b.name, before = b.values, after = a.values }
    end
  end
  report.unexpectedChanges = unexpected
  if #unexpected > 0 then
    warn("%d fixtures or objects changed without being a target: check them, and Oops if needed", #unexpected)
  end
  report.applied = { commands = sent, failed = failed, mismatches = mismatches, unexpected = #unexpected }
  note("applied: %d commands, %d failed, %d values still differ, %d unexpected changes",
    sent, failed, mismatches, #unexpected)
end

------------------------------------------------------------------------------
-- tool: layouts dump (read only): every layout element with all its properties
------------------------------------------------------------------------------
local function toolLayoutsDump()
  local dp = DataPool()
  report.dataPool = str(dp.name)
  report.schema = {}
  local okL, pool = pcall(function() return dp.Layouts end)
  if not okL or not pool then warn("DataPool().Layouts not found"); return end
  report.layouts = {}
  for _, lay in ipairs(children(pool)) do
    local L = { no = get(lay, "No"), name = str(lay.name), class = class(lay), addr = addr(lay, true),
                props = allProps(lay), elements = {} }
    local els = children(lay)
    L.elementCount = #els
    for i, el in ipairs(els) do
      if i > 400 then L.truncated = true; break end
      local cls = class(el)
      local names = nil
      if not report.schema[cls] then names = {}; report.schema[cls] = names end
      L.elements[#L.elements + 1] = { index = i, class = cls, name = str(el.name), props = allProps(el, names) }
      breathe()
    end
    report.layouts[#report.layouts + 1] = L
  end
  note("%d layouts", #report.layouts)

  local okP, plugins = pcall(function() return dp.Plugins end)
  if okP and plugins then
    report.plugins = {}
    for _, pl in ipairs(children(plugins)) do
      report.plugins[#report.plugins + 1] = { no = get(pl, "No"), name = str(pl.name) }
    end
  end
end

------------------------------------------------------------------------------
-- tool: layouts (dry run: current vs target per layout element; "apply": adds the missing
-- fixtures and moves and sizes the elements, under one undo). Targets: GENERATED block.
------------------------------------------------------------------------------
local ELEMENT_FORMS = { "cmdIndex", "toAddr", "toAddrName" }

local function layoutPool()
  local ok, pool = pcall(function() return DataPool().Layouts end)
  return ok and pool or nil
end

-- Pool number -> layout handle, and the numbers in order.
local function layoutsByNo()
  local map, nos = {}, {}
  local pool = layoutPool()
  for _, lay in ipairs(pool and children(pool) or {}) do
    local n = number(get(lay, "No"))
    if n and not map[n] then map[n] = lay; nos[#nos + 1] = n end
  end
  table.sort(nos)
  return map, nos
end

-- Every element of every layout (position and size), by element handle.
local function layoutSnapshot()
  local snap = {}
  local pool = layoutPool()
  for _, lay in ipairs(pool and children(pool) or {}) do
    local lname = tostring(str(lay.name))
    for _, el in ipairs(children(lay)) do
      local vals, raw = {}, {}
      for _, p in ipairs(LAYOUT_PROPS) do
        local v = get(el, p.read) or ""
        vals[#vals + 1], raw[p.read] = v, v
      end
      snap[el] = { h = el, name = lname .. " / " .. tostring(get(el, "ID")), values = table.concat(vals, "|"), raw = raw }
      breathe()
    end
  end
  return snap
end

local function readElement(el)
  local cur = {}
  for _, p in ipairs(LAYOUT_PROPS) do cur[p.key] = number(get(el, p.read)) end
  return cur
end

local function elementAddress(layNo, el, form)
  if form == "cmdIndex" then
    local ci = cmdlineIndex(el)
    return ci and string.format("Layout %d.%d", layNo, ci) or nil
  end
  local ok, a = pcall(ToAddr, el, form == "toAddrName")
  return ok and type(a) == "string" and a ~= "" and a or nil
end

-- Rectangles given by centre and size.
local function overlap(a, b)
  if not (a.x and a.y and a.w and a.h and b.x and b.y and b.w and b.h) then return false end
  return math.abs(a.x - b.x) < (a.w + b.w) / 2 and math.abs(a.y - b.y) < (a.h + b.h) / 2
end

local function changesTo(row)
  row.change = {}
  for _, p in ipairs(LAYOUT_PROPS) do
    if differs(p, row.before[p.key], row.target[p.key]) then row.change[#row.change + 1] = p.prop end
  end
  return #row.change > 0
end

local function toolLayouts(apply)
  report.venue = VENUE
  local lays, nos = layoutsByNo()
  report.views, report.elements, report.others = {}, {}, {}
  local rows, H = {}, {}            -- target rows; per row the element handle (kept out of the JSON)
  local moves, adds = 0, 0
  local removes = {}                -- elements named in LAYOUT_REMOVE: { layout, h, info }

  -- Every element of every layout, compact: the discovery for the next venue.
  for _, n in ipairs(nos) do
    for i, el in ipairs(children(lays[n])) do
      local c = readElement(el)
      report.elements[#report.elements + 1] = { layout = n, layoutName = str(lays[n].name), index = i,
        cmdlineIndex = cmdlineIndex(el), id = get(el, "ID"), object = get(el, "OBJECT"),
        x = c.x, y = c.y, w = c.w, h = c.h }
    end
  end

  for _, v in ipairs(LAYOUT_VIEWS) do
    local lay = lays[v.no]
    local V = { no = v.no, name = v.name, targets = 0, move = 0, add = 0, inPlace = 0, others = 0, remove = 0 }
    report.views[#report.views + 1] = V
    if not lay then
      V.error = "not in the Layout pool"
      warn("Layout %d (%s) not found: left alone", v.no, v.name)
    elseif str(lay.name) ~= v.name then
      V.error = "named " .. tostring(str(lay.name))
      warn("Layout %d is named %s, not %s: left alone", v.no, tostring(str(lay.name)), v.name)
    else
      local byId, dup, used = {}, {}, {}
      for _, el in ipairs(children(lay)) do
        local id = get(el, "ID") or "None"
        if byId[id] then dup[id] = true else byId[id] = el end
      end
      for _, t in ipairs(LAYOUT_TARGETS) do
        if t.layout == v.no then
          V.targets = V.targets + 1
          local row = { layout = v.no, id = t.id, part = t.part or nil, target = { x = t.x, y = t.y, w = t.w, h = t.h } }
          local el = byId[t.id]
          if dup[t.id] then
            row.error = "more than one element with this ID"
            warn("Layout %d: more than one element %s, left alone", v.no, t.id)
          elseif not el then
            row.add = true
            V.add, adds = V.add + 1, adds + 1
          else
            used[el], H[row] = true, el
            row.before = readElement(el)
            if changesTo(row) then V.move, moves = V.move + 1, moves + 1 else V.inPlace = V.inPlace + 1 end
          end
          rows[#rows + 1] = row
        end
      end
      -- Elements without a target (dummies, fixtures outside the rig, anything else): left alone.
      for _, el in ipairs(children(lay)) do
        if not used[el] then
          local c = readElement(el)
          local o = { layout = v.no, id = get(el, "ID"), object = get(el, "OBJECT"),
                      x = c.x, y = c.y, w = c.w, h = c.h, overlaps = {} }
          for _, t in ipairs(LAYOUT_TARGETS) do
            if t.layout == v.no and overlap(o, t) then o.overlaps[#o.overlaps + 1] = t.id end
          end
          for _, name in ipairs(LAYOUT_REMOVE) do
            if tostring(o.object) == name then o.remove = true end
          end
          if o.remove then
            o.cmdlineIndex = cmdlineIndex(el)
            removes[#removes + 1] = { layout = v.no, h = el, info = o }
            V.remove = V.remove + 1
          else
            V.others = V.others + 1
          end
          report.others[#report.others + 1] = o
        end
      end
      note("Layout %d %s: %d targets: %d to move, %d to add, %d in place; %d to delete; %d other elements left alone",
        v.no, v.name, V.targets, V.move, V.add, V.inPlace, V.remove, V.others)
    end
  end
  report.rows, report.toMove, report.toAdd, report.toDelete = rows, moves, adds, #removes

  -- Syntax check on an element with a value no other element has.
  local snap0 = layoutSnapshot()
  local first = nil
  for _, row in ipairs(rows) do
    if H[row] and uniqueProp(H[row], snap0, LAYOUT_PROPS) then first = row; break end
  end
  local form = nil
  report.elementChecks = {}
  if first then
    for _, f in ipairs(ELEMENT_FORMS) do
      if form then break end
      local a = elementAddress(first.layout, H[first], f)
      if a then
        local c = probeAddress(H[first], f, a, LAYOUT_PROPS, layoutSnapshot)
        c.element = string.format("Layout %d / %s", first.layout, first.id)
        report.elementChecks[#report.elementChecks + 1] = c
        local hit = ""
        if c.others then
          hit = string.format(" (resolved to %s: %s)", table.concat(c.others, ", "),
            c.restored and "set back" or "NOT set back, oops once in onPC")
          if not c.restored then warn("element syntax check changed %s and could not set it back: oops once", table.concat(c.others, ", ")) end
        end
        note("element syntax check (%s): %s -> %s%s", f, c.command or a, tostring(c.result or c.skipped), hit)
        if c.pass then form = f end
      end
    end
  elseif moves > 0 then
    -- Every element shares its values with another (a pure swap, 2026-12-04), and FromAddr
    -- returns nil for layout addresses, so no check can run without changing something. Use the
    -- verified cmdIndex form (2026-12-03) and let the apply's first move be the check: if
    -- anything but that element changes, the apply stops (one undo: oops reverts it).
    form = "cmdIndex"
    report.firstMoveCheck = true
    note("no element with a unique value for the syntax check: using the verified cmdIndex form; the apply checks its first move and stops if anything else changes")
  end
  report.elementAddressForm = form
  if adds > 0 then
    note("adds use 'Assign Fixture <id> At Layout <no>': not checked in the dry run; the apply stops adding at the first refusal")
  end
  if #removes > 0 then
    note("deletes use 'Delete Layout <no>.<index> /NoConfirmation': not checked in the dry run; the apply reads back that only those elements are gone")
  end

  if not apply then
    note("dry run: nothing changed. 'layouts apply' adds and moves the elements.")
    return
  end
  if not form then warn("not applying: no element address form passed the syntax check"); return end
  if moves + adds + #removes == 0 then note("nothing to apply"); return end
  if not askConfirm("WOT_Tools: layouts",
    string.format("Move or resize %d layout elements, add %d and delete %d (venue %s)?\nOne undo: oops reverts all of it.",
      moves, adds, #removes, tostring(VENUE))) then return end

  local before = layoutSnapshot()
  local undo = CreateUndo("WOT layouts " .. tostring(VENUE))
  local sent, failed, addOk = 0, 0, true
  report.addCommands = {}

  -- 1. Adds, in target order (fixture first, then its parts): a part that came along with its
  --    fixture is picked up; otherwise it is assigned on its own.
  local function findNew(no, id)
    for _, el in ipairs(children(lays[no])) do
      if not before[el] and get(el, "ID") == id then return el end
    end
    return nil
  end
  for _, row in ipairs(rows) do
    if row.add and addOk then
      local el = findNew(row.layout, row.id)
      if not el then
        local command = string.format("Assign Fixture %s At Layout %d", row.id, row.layout)
        local res = run(command, undo)
        sent = sent + 1
        report.addCommands[#report.addCommands + 1] = { command = command, result = res }
        if not isOk(res) then
          failed, addOk = failed + 1, false
          warn("add refused: %s -> %s; no more adds", command, res)
        else
          el = findNew(row.layout, row.id)
          if not el then
            addOk = false
            warn("%s returned OK but no element %s appeared; no more adds", command, row.id)
          end
        end
      end
      if el then
        H[row], row.added = el, true
        row.before = readElement(el)
        changesTo(row)
      end
      breathe()
    end
  end

  -- 2. Position and size.
  local firstCheck = report.firstMoveCheck
  for _, row in ipairs(rows) do
    if report.firstMoveStop then break end
    if H[row] and row.change and #row.change > 0 then
      local snapRow = firstCheck and layoutSnapshot() or nil
      local a = elementAddress(row.layout, H[row], form)
      if not a then
        row.error, failed = "no address", failed + 1
      else
        row.address, row.results = a, {}
        for _, p in ipairs(LAYOUT_PROPS) do
          local want = row.target[p.key]
          if differs(p, row.before[p.key], want) then
            local command = string.format('Set %s Property "%s" "%s"', a, p.prop, fmtv(p, want))
            local res = run(command, undo)
            row.results[p.prop] = res
            sent = sent + 1
            if not isOk(res) then failed = failed + 1 end
            breathe()
          end
        end
        if snapRow then              -- first move = the syntax check (firstMoveCheck)
          firstCheck = false
          local others = {}
          for _, ch in ipairs(changedSince(snapRow, layoutSnapshot())) do
            if ch.h ~= H[row] then others[#others + 1] = ch.name end
          end
          report.firstMove = { element = string.format("Layout %d / %s", row.layout, row.id), address = a,
            others = others, pass = #others == 0 }
          if #others > 0 then
            report.firstMoveStop = true
            warn("first move %s also changed %s: stopped. Oops once in onPC", a, table.concat(others, ", "))
          else
            note("first move check: %s changed only that element", a)
          end
        end
      end
    end
  end
  -- 3. Deletes: per layout, highest command-line index first, so the other indices stay valid.
  table.sort(removes, function(a, b)
    if a.layout ~= b.layout then return a.layout < b.layout end
    return (a.info.cmdlineIndex or 0) > (b.info.cmdlineIndex or 0)
  end)
  report.deleteCommands = {}
  local removedOk, removeTargets = 0, {}
  for _, r in ipairs(removes) do
    if report.firstMoveStop then break end
    removeTargets[r.h] = true
    local ci = cmdlineIndex(r.h)
    if not ci then
      failed = failed + 1
      warn("Layout %d: no command-line index for %s, not deleted", r.layout, tostring(r.info.object))
    else
      local command = string.format("Delete Layout %d.%d /NoConfirmation", r.layout, ci)
      local res = run(command, undo)
      sent = sent + 1
      report.deleteCommands[#report.deleteCommands + 1] = { command = command, result = res, object = r.info.object }
      if not isOk(res) then failed = failed + 1; warn("delete refused: %s -> %s", command, tostring(res)) end
    end
    breathe()
  end
  pcall(CloseUndo, undo)

  -- 4. Read back, and anything that changed, appeared or vanished without being a target.
  local mismatches, missing, targeted = 0, 0, {}
  for h in pairs(removeTargets) do targeted[h] = true end
  for _, row in ipairs(rows) do
    if H[row] then
      targeted[H[row]] = true
      if row.results then
        row.after = readElement(H[row])
        for _, p in ipairs(LAYOUT_PROPS) do
          if differs(p, row.after[p.key], row.target[p.key]) then
            mismatches = mismatches + 1
            row.mismatch = row.mismatch or {}
            row.mismatch[#row.mismatch + 1] = p.prop
          end
        end
      end
    elseif row.add then
      missing = missing + 1
    end
  end
  local after, unexpected = layoutSnapshot(), {}
  for _, r in ipairs(removes) do
    if after[r.h] then
      warn("Layout %d: %s is still there after the delete", r.layout, tostring(r.info.object))
    else
      removedOk = removedOk + 1
    end
  end
  for h, b in pairs(before) do
    local a = after[h]
    if not a and not removeTargets[h] then unexpected[#unexpected + 1] = { name = b.name, removed = true }
    elseif not a then -- deleted as planned
    elseif a.values ~= b.values and not targeted[h] then
      unexpected[#unexpected + 1] = { name = b.name, before = b.values, after = a.values }
    end
  end
  for h, a in pairs(after) do
    if not before[h] and not targeted[h] then unexpected[#unexpected + 1] = { name = a.name, added = true } end
  end
  report.unexpectedChanges = unexpected
  if #unexpected > 0 then
    warn("%d layout elements changed, appeared or vanished without being a target: check them, and Oops if needed", #unexpected)
  end
  report.applied = { commands = sent, failed = failed, mismatches = mismatches, notAdded = missing,
                     deleted = removedOk, notDeleted = #removes - removedOk, unexpected = #unexpected }
  note("applied: %d commands, %d failed, %d values still differ, %d elements not added, %d of %d deleted, %d unexpected changes",
    sent, failed, mismatches, missing, removedOk, #removes, #unexpected)
end

------------------------------------------------------------------------------
-- tool: groups (dry run: each group's current content vs its target, and each target selection
-- built in the programmer and read back; "apply": stores them under one undo, asks first).
-- Groups are found by name (NBSP read as a space); GROUP_TARGETS comes from tools/rig.py.
-- A selection is built with "Grid x/y" (0-based cell for the next selected fixture) and
-- "Fixture <id>" per cell; parts are <fid>.1 / <fid>.2 (verified with gridprobe, 2026-12-03).
-- Changes the programmer selection and clears it at the end.
------------------------------------------------------------------------------
local NBSP = "\xC2\xA0"
local function normName(s) return (tostring(s or ""):gsub(NBSP, " ")) end

-- "304.1" for a part, "304" for a fixture (ToAddr gives "Fixture 304.1").
local function subfixtureId(sf)
  local a = addr(sf, false)
  local id = a and a:match("^Fixture%s+([%d%.]+)$")
  if id then return id end
  local _, fid = fixtureOf(sf)
  return tostring(fid or "?") .. " " .. tostring(str(sf.name))
end

local function cellKey(id, x, y, z)
  local k = string.format("%s@%d/%d", id, x or -99, y or -99)
  if z and z ~= 0 then k = k .. "/" .. z end
  return k
end

-- The programmer selection as sorted cell keys ("304.1@2/0").
local function selectionCells()
  local keys = {}
  local okF, idx, x, y, z = pcall(SelectionFirst)
  local guard = 0
  while okF and idx and guard < 2000 do
    local okS, sf = pcall(GetSubfixture, idx)
    keys[#keys + 1] = cellKey((okS and sf) and subfixtureId(sf) or ("?" .. tostring(idx)), x, y, z)
    okF, idx, x, y, z = pcall(SelectionNext, idx)
    guard = guard + 1
  end
  table.sort(keys)
  return keys
end

-- Multiset difference: the keys of a that b doesn't have.
local function minus(a, b)
  local count, out = {}, {}
  for _, k in ipairs(b) do count[k] = (count[k] or 0) + 1 end
  for _, k in ipairs(a) do
    if (count[k] or 0) > 0 then count[k] = count[k] - 1 else out[#out + 1] = k end
  end
  return out
end

local function targetKeys(t)
  local out = {}
  for _, c in ipairs(t.cells) do out[#out + 1] = cellKey(c[1], c[2], c[3]) end
  table.sort(out)
  return out
end

-- Commands that select a target: "Grid x/y" before every id, so parts land in their fixture's
-- cell. (A "+" list of parts, "Fixture 301.1 + 304.1", is refused with "Object not found";
-- single parts and "+" lists of fixtures work: groups dry run, 2026-12-03.)
local function selectCommands(cells)
  local cmds = {}
  for _, c in ipairs(cells) do
    cmds[#cmds + 1] = string.format("Grid %d/%d", c[2], c[3])
    cmds[#cmds + 1] = "Fixture " .. c[1]
  end
  return cmds
end

-- Build a target's selection in the programmer and compare it with the target.
local function buildSelection(t, undo)
  run("ClearSelection", undo)
  local cmds = selectCommands(t.cells)
  local refused = {}
  for _, c in ipairs(cmds) do
    local res = run(c, undo)
    if not isOk(res) then refused[#refused + 1] = c .. " -> " .. res end
    breathe()
  end
  local have, want = selectionCells(), targetKeys(t)
  local missing, extra = minus(want, have), minus(have, want)
  return { commands = #cmds, refused = refused, missing = missing, extra = extra,
           ok = (#refused == 0 and #missing == 0 and #extra == 0) }
end

local function groupsNow()
  local okP, pool = pcall(function() return DataPool().Groups end)
  local byName, byNo, dup = {}, {}, {}
  for _, g in ipairs((okP and pool) and children(pool) or {}) do
    local no, name = tonumber(get(g, "NO") or ""), normName(str(g.name))
    if byName[name] then dup[name] = true else byName[name] = g end
    if no then byNo[no] = g end
  end
  return byName, byNo, dup
end

local function groupCells(no, undo)
  run("ClearSelection", undo)
  run(string.format("Group %d", no), undo)
  return selectionCells()
end

local GROUP_VOLATILE = { MEMORYFOOTPRINT = true }
-- Set by onPC on a store, not by the rules: onPC switches Preserve GridPositions on as soon as the
-- selection uses a cell other than 0/0/0 (manual 2.5, operate_selection), and Memory Type
-- (undocumented) is how the group keeps its data. 2026-12-03 07:25 the store of PLATE RIGHT set
-- them No -> Yes and Uncompressed -> Compressed, and its content read back exactly. The apply
-- records these changes and goes on; the read-back of the grid is the check.
local GROUP_STORE_MADE = { PRESERVEGRIDPOSITIONS = true, MEMORYTYPE = true }
local function groupProps(g)
  local p = allProps(g)
  for k in pairs(GROUP_VOLATILE) do p[k] = nil end
  return p
end

local function propChanges(a, b)
  local out = {}
  for k, v in pairs(a) do if b[k] ~= v then out[#out + 1] = string.format("%s: %s -> %s", k, v, tostring(b[k])) end end
  for k, v in pairs(b) do if a[k] == nil then out[#out + 1] = string.format("%s: nil -> %s", k, v) end end
  table.sort(out)
  return out
end

local function selectionHasMatricks()
  local okS, sel = pcall(Selection)
  if not okS or not sel then return nil end
  return get(sel, "HASANYMATRICKSDATA")
end

local function toolGroups(apply)
  report.venue = VENUE
  SELECTION_UNDO = CreateUndo("WOT groups check (selection only)")
  local byName, byNo, dup = groupsNow()
  local rows, H = {}, {}
  local counts = { same = 0, change = 0, new = 0, empty = 0, skipped = 0, selectionOk = 0, selectionBad = 0 }
  local targeted = {}

  for _, t in ipairs(GROUP_TARGETS) do
    local row = { no = t.no, name = t.name, layout = t.layout, new = t.new or nil, target = targetKeys(t) }
    rows[#rows + 1] = row
    local g = byName[t.name]
    if dup[t.name] then
      row.status, row.error = "skipped", "more than one group with this name"
    elseif g then
      local no = tonumber(get(g, "NO") or "") or t.no
      if no ~= t.no then row.movedFrom, row.no = t.no, no end
      targeted[row.no] = true
      H[row] = g
      row.preserveGridPositions, row.memoryType = get(g, "PRESERVEGRIDPOSITIONS"), get(g, "MEMORYTYPE")
      row.before = groupCells(row.no)
      row.missing, row.extra = minus(row.target, row.before), minus(row.before, row.target)
      if #row.missing == 0 and #row.extra == 0 then row.status = "same"
      elseif #t.cells == 0 then row.status = "empty"
      else row.status = "change" end
    elseif t.new then
      if byNo[t.no] then
        row.status, row.error = "skipped", "pool number taken by " .. normName(str(byNo[t.no].name))
      else
        row.status, row.missing, row.extra = "new", row.target, {}
        targeted[t.no] = true
      end
    else
      row.status, row.error = "skipped", "no group with this name"
    end
    counts[row.status] = (counts[row.status] or 0) + 1
    if row.error then warn("Group %s %s: %s, left alone", tostring(t.no), t.name, row.error) end

    -- Build the target selection and read it back (the programmer only).
    if (row.status == "change" or row.status == "new") then
      local check = buildSelection(t)
      row.selectionCheck = check
      if check.ok then counts.selectionOk = counts.selectionOk + 1
      else
        counts.selectionBad = counts.selectionBad + 1
        warn("Group %d %s: the built selection differs from the target (missing %d, extra %d, refused %d)",
          t.no, t.name, #check.missing, #check.extra, #check.refused)
      end
    end
    note("Group %s %s: %s%s", tostring(row.no or t.no), t.name, row.status,
      (row.status == "change" or row.status == "new") and string.format(" (%d cells; %d to add, %d to drop; selection %s)",
        #t.cells, #row.missing, #row.extra, row.selectionCheck.ok and "OK" or "DIFFERS")
      or (row.status == "empty" and string.format(" (drop all %d)", #row.before) or ""))
    if row.status == "change" and row.preserveGridPositions == "No" then
      counts.gridPositionsNo = (counts.gridPositionsNo or 0) + 1
    end
    breathe()
  end
  report.rows = rows
  note("%d groups to change have Preserve GridPositions No now; a store sets it Yes when the grid uses more than cell 0/0/0",
    counts.gridPositionsNo or 0)

  report.leftAlone = {}
  for no, g in pairs(byNo) do
    if not targeted[no] then report.leftAlone[#report.leftAlone + 1] = string.format("%d %s", no, normName(str(g.name))) end
  end
  table.sort(report.leftAlone, function(a, b) return tonumber(a:match("^%d+")) < tonumber(b:match("^%d+")) end)
  report.counts = counts
  report.selectionMatricks = selectionHasMatricks()
  run("ClearSelection")
  pcall(CloseUndo, SELECTION_UNDO)
  SELECTION_UNDO = nil
  note("%d targets: %d same, %d to change, %d new, %d to empty, %d skipped; %d selections built as the target, %d differ; %d groups left alone",
    #rows, counts.same, counts.change, counts.new, counts.empty, counts.skipped, counts.selectionOk, counts.selectionBad, #report.leftAlone)

  if not apply then
    note("dry run: no group stored. 'groups apply' stores them (Store Group <no> /Overwrite) under one undo.")
    return
  end
  if counts.selectionBad > 0 then warn("not applying: %d selections differ from their targets", counts.selectionBad); return end
  if report.selectionMatricks ~= "No" then
    warn("not applying: the programmer selection has MAtricks data (%s); a store would keep it", tostring(report.selectionMatricks))
    return
  end
  local todo = counts.change + counts.new + counts.empty
  if todo == 0 then note("nothing to apply"); return end
  if not askConfirm("WOT_Tools: groups",
    string.format("Store %d groups (%d new, %d emptied) from the rules (venue %s)?\nOne undo: one Oops reverts all of it.",
      todo, counts.new, counts.empty, tostring(VENUE))) then return end

  local propsBefore = {}
  for no, g in pairs(byNo) do propsBefore[no] = groupProps(g) end
  OPEN_UNDO = CreateUndo("WOT groups " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local stored, failed, stop, storeMade = 0, 0, false, 0
  -- Order: groups that are empty now first (no cue plays them, so a store surprise costs nothing),
  -- then the rest in rules order, then the new group, then the groups to empty.
  local function rank(row)
    if row.status == "empty" then return 3 end
    if row.status == "new" then return 2 end
    if row.before and #row.before == 0 then return 0 end
    return 1
  end
  local order = {}
  for i = 1, #rows do order[i] = i end
  table.sort(order, function(a, b)
    local ra, rb = rank(rows[a]), rank(rows[b])
    if ra ~= rb then return ra < rb end
    return a < b
  end)
  report.applyOrder = {}
  for _, i in ipairs(order) do
    local row, t = rows[i], GROUP_TARGETS[i]
    if row.status == "change" or row.status == "new" or row.status == "empty" then
      report.applyOrder[#report.applyOrder + 1] = string.format("%d %s", row.no or t.no, t.name)
    end
  end
  for _, i in ipairs(order) do
    local row, t = rows[i], GROUP_TARGETS[i]
    if not stop and (row.status == "change" or row.status == "new" or row.status == "empty") then
      local command
      if row.status == "empty" then
        run("ClearSelection", undo)
        run(string.format("Group %d", row.no), undo)
        command = string.format("Store Group %d /Remove", row.no)
      else
        local check = buildSelection(t, undo)
        if not check.ok then
          row.error, stop = "selection differs at apply time", true
          warn("Group %d %s: the built selection differs from the target; stopped", row.no, t.name)
        end
        command = (row.status == "new") and string.format('Store Group %d "%s"', t.no, t.name)
                  or string.format("Store Group %d /Overwrite", row.no)
      end
      if not stop then
        row.command = command
        row.result = run(command, undo)
        stored = stored + 1
        local _, nowByNo = groupsNow()
        local g = nowByNo[row.no or t.no]
        row.after = groupCells(row.no or t.no, undo)
        row.afterMissing, row.afterExtra = minus(row.target, row.after), minus(row.after, row.target)
        if g then
          row.propChanges, row.storeMade = {}, {}
          for _, c in ipairs(propChanges(propsBefore[row.no or t.no] or {}, groupProps(g))) do
            local list = GROUP_STORE_MADE[c:match("^([%w_]+):") or ""] and row.storeMade or row.propChanges
            list[#list + 1] = c
          end
          if #row.storeMade > 0 and row.status ~= "new" then storeMade = storeMade + 1 end
          row.nameAfter = normName(str(g.name))
        end
        local okRow = isOk(row.result) and g ~= nil and #row.afterMissing == 0 and #row.afterExtra == 0
                      and row.nameAfter == t.name and (row.status == "new" or #row.propChanges == 0)
        if not okRow then
          failed, stop = failed + 1, true
          warn("Group %d %s: %s -> %s; after the store: %d missing, %d extra, %d property changes, name %s. Stopped: one Oops in onPC reverts this run",
            row.no or t.no, t.name, command, tostring(row.result), #row.afterMissing, #row.afterExtra,
            #(row.propChanges or {}), tostring(row.nameAfter))
        end
      end
      breathe()
    end
  end
  run("ClearSelection", undo)
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil

  -- Groups that changed without being a target, or vanished.
  local _, after = groupsNow()
  local unexpected = {}
  for no, p in pairs(propsBefore) do
    if not targeted[no] then
      local g = after[no]
      if not g then unexpected[#unexpected + 1] = string.format("%d vanished", no)
      else
        local ch = propChanges(p, groupProps(g))
        if #ch > 0 then unexpected[#unexpected + 1] = string.format("%d: %s", no, table.concat(ch, ", ")) end
      end
    end
  end
  for no in pairs(after) do
    if not propsBefore[no] and not targeted[no] then unexpected[#unexpected + 1] = string.format("%d appeared", no) end
  end
  report.unexpectedChanges = unexpected
  if #unexpected > 0 then warn("%d groups outside the targets changed, appeared or vanished: check them", #unexpected) end
  report.applied = { stores = stored, failed = failed, stopped = stop, unexpected = #unexpected, storeMade = storeMade }
  note("applied: %d stores, %d failed%s, %d unexpected changes; onPC changed Preserve GridPositions or Memory Type on %d stored groups (see storeMade per row)",
    stored, failed, stop and " (stopped)" or "", #unexpected, storeMade)
end

------------------------------------------------------------------------------
-- tool: gridprobe (discovery for the group builder; changes the programmer selection,
-- then clears it; no show data). How does onPC 2.5 hold the selection grid, and what
-- does each way of selecting do to it?
------------------------------------------------------------------------------
-- Every property with its type, read-only flag and enum values (when it has an enum).
local function propTable(h, max)
  local out = {}
  local okN, n = pcall(function() return h:PropertyCount() end)
  if not okN or not n then return out end
  for i = 0, n do                                   -- index base not documented
    local okName, name = pcall(function() return h:PropertyName(i) end)
    if okName and name and name ~= "" then
      local e = { name = name, value = get(h, name) }
      local okT, t = pcall(function() return h:PropertyType(i) end)
      if okT then e.type = t end
      local okI, info = pcall(function() return h:PropertyInfo(i) end)
      if okI and type(info) == "table" then
        e.readOnly = info.ReadOnly
        if info.EnumCollection and info.EnumCollection ~= "" then
          e.enum = info.EnumCollection
          local okE, coll = pcall(function() return Enums[info.EnumCollection] end)
          if okE and type(coll) == "table" then
            e.enumValues = {}
            for k, v in pairs(coll) do e.enumValues[#e.enumValues + 1] = tostring(k) .. "=" .. tostring(v) end
            table.sort(e.enumValues)
          end
        end
      end
      out[#out + 1] = e
      if max and #out >= max then break end
    end
  end
  return out
end

-- The programmer selection: subfixture, its FID (or its parent's), grid x/y/z.
local function readGrid()
  local out = {}
  local okF, idx, x, y, z = pcall(SelectionFirst)
  local guard = 0
  while okF and idx and guard < 500 do
    local okS, sf = pcall(GetSubfixture, idx)
    local fid = nil
    if okS and sf then local _, f = fixtureOf(sf); fid = f end
    out[#out + 1] = { subfixture = idx, fid = fid, name = okS and sf and str(sf.name) or nil, x = x, y = y, z = z }
    okF, idx, x, y, z = pcall(SelectionNext, idx)
    guard = guard + 1
  end
  return out
end

local function dumpOf(h, max)
  local ok, d = pcall(function() return h:Dump() end)
  return ok and d and tostring(d):sub(1, max) or nil
end

local function toolGridProbe()
  -- Read only: changes the programmer selection, clears it at the end.
  -- v0.3.1 found: one Fixture command per unit appends in X; a group call brings back its stored
  -- grid (gaps and offsets kept). v0.3.2 tests the Grid keyword (manual 2.5: "Grid 2/2" moves the
  -- grid cursor; fixtures selected next land there) and the part addresses.
  report.experiments = {}
  local function experiment(name, expect, commands)
    run("ClearSelection")
    local e = { name = name, expect = expect, results = {} }
    for _, c in ipairs(commands) do e.results[#e.results + 1] = c .. " -> " .. run(c) end
    e.grid = readGrid()
    for axis, fn in pairs({ X = SelectionComponentX, Y = SelectionComponentY }) do
      local okC, mn, mx, idx, blk, grp = pcall(fn)
      if okC then e["component" .. axis] = { min = mn, max = mx, index = idx, block = blk, group = grp } end
    end
    local cells = {}
    for _, g in ipairs(e.grid) do cells[#cells + 1] = string.format("%s %s@%d/%d", tostring(g.fid), tostring(g.name), g.x or -1, g.y or -1) end
    note("experiment %s: %s (expect %s)", name, table.concat(cells, ", "), expect)
    report.experiments[#report.experiments + 1] = e
  end
  experiment("cursor", "301@0/1", { "Grid 0/1", "Fixture 301" })
  experiment("cells", "301@0/0, 304@2/0, 303@1/1", { "Grid 0/0", "Fixture 301", "Grid 2/0", "Fixture 304", "Grid 1/1", "Fixture 303" })
  experiment("append", "301@3/1, 303@4/1?", { "Grid 3/1", "Fixture 301", "Fixture 303" })
  experiment("range", "401-404@0-3/2", { "Grid 0/2", "Fixture 401 Thru 404" })
  experiment("parts", "names of .1/.2", { "Grid 0/0", "Fixture 304.1", "Grid 1/0", "Fixture 304.2",
                                           "Grid 0/1", "Fixture 401.1", "Grid 1/1", "Fixture 401.2" })
  run("ClearSelection")
  note("selection cleared")
end

------------------------------------------------------------------------------
-- tool: stored (read only; changes the programmer selection)
------------------------------------------------------------------------------
local function readSelectionFids()
  local fids, seen = {}, {}
  local okF, idx = pcall(SelectionFirst)
  if not okF then return fids end
  local guard = 0
  while idx and guard < 5000 do
    local okS, sf = pcall(GetSubfixture, idx)
    if okS and sf then
      local _, fid = fixtureOf(sf)
      if fid and not seen[fid] then seen[fid] = true; fids[#fids + 1] = fid end
    end
    local okN, nidx = pcall(SelectionNext, idx)
    if not okN then break end
    idx, guard = nidx, guard + 1
  end
  table.sort(fids, function(a, b) return (tonumber(a) or 0) < (tonumber(b) or 0) end)
  return fids
end

-- "Sequence 37.1000.0" (ToAddr without names) -> "SelFix Sequence 37 Cue 1 Part 0".
-- The cue's No is stored x1000; the last number is the part.
local function selFixCommand(a)
  if not a then return nil end
  local seq, cueRaw, part = a:match("^(.-)%.(%d+)%.(%d+)$")
  local n = tonumber(cueRaw or "")
  if not seq or not n then return nil end
  return string.format("SelFix %s Cue %s Part %s", seq, string.format("%g", n / 1000), part)
end

-- Every cue part with values stored outside recipes, with the fixtures SelFix selects in it.
local function scanStoredParts()
  local parts = {}
  local okD, pools = pcall(function() return children(ShowData().DataPools) end)
  if not okD or #pools == 0 then pools = { DataPool() } end
  local failures = 0
  for _, dp in ipairs(pools) do
    local okS, seqs = pcall(function() return children(dp.Sequences) end)
    for _, seq in ipairs((okS and seqs) or {}) do
      for _, cue in ipairs(children(seq)) do
        for _, part in ipairs(children(cue)) do
          if get(part, "OWNNONCOOKEDDATAPRESENT") == "Yes" then
            local rec = { dataPool = str(dp.name), sequence = str(seq.name), cue = get(cue, "No"),
                          part = str(part.name), addr = addr(part, false), recipeGroups = {} }
            for _, line in ipairs(children(part)) do
              local okG, g = pcall(function() return line:Get("SELECTION") end)
              if okG and type(g) == "userdata" then
                local okN, n = pcall(function() return g.name end)
                rec.recipeGroups[#rec.recipeGroups + 1] = okN and tostring(n) or str(g)
              end
            end
            rec.command = selFixCommand(rec.addr)
            if rec.command and failures < 3 then
              run("ClearSelection")
              rec.result = run(rec.command)
              if isOk(rec.result) then rec.fids = readSelectionFids() else failures = failures + 1 end
            end
            parts[#parts + 1] = rec
            breathe()
          end
        end
      end
    end
  end
  run("ClearSelection")
  return parts
end

local function toolStored()
  report.parts = scanStoredParts()
  note("%d cue parts with stored values", #report.parts)
end

------------------------------------------------------------------------------
-- tool: strobes (read only; uses the programmer and the selection, then ClearAll)
-- The 3 cue parts whose hand-stored values cover 301, 303, 304 and 305 but not the new 302
-- (`stored`, 2026-12-03). For each part: select the strobes, take the cue's values into the
-- programmer with At (manual 2.5, keyword_at.html: "At Cue 3"), and read them per UI channel
-- with GetProgPhaser. The forms with Sequence and Part are not in the manual, so every form
-- tried and onPC's answer go in the report. Purpose: are the four donors' values the same,
-- and which one should 302 get.
------------------------------------------------------------------------------
local STROBE_PARTS = {
  { sequence = "inngang", no = 41, cue = 1, part = 0 },
  { sequence = "NORSK CABARET DEL1 [01]", no = 101, cue = 0, part = 0 },
  { sequence = "GUILTY FINALE [08]", no = 104, cue = 0, part = 0 },
}
local STROBE_SELECT = "Fixture 301 Thru 305"

local function sequenceNo(name)
  for _, seq in ipairs(children(DataPool().Sequences)) do
    if normName(str(seq.name)) == normName(name) then return number(get(seq, "No")), seq end
  end
  return nil, nil
end

-- The UI channels of a subfixture and of its parts (a selected Atomic lists only the parent).
local function channelOwners(sf, out, depth)
  out[#out + 1] = sf
  if depth < 3 then
    for _, c in ipairs(children(sf)) do
      if class(c):lower() == "fixture" or class(c):lower() == "subfixture" then channelOwners(c, out, depth + 1) end
    end
  end
  return out
end

local function phaserRecord(ph)
  local c = { maskValue = tonumber(ph.mask_active_value), maskPhaser = tonumber(ph.mask_active_phaser),
              absPreset = str(ph.abs_preset), relPreset = str(ph.rel_preset), fade = ph.fade,
              delay = ph.delay, speed = ph.speed, phase = ph.phase, steps = {} }
  for s, v in ipairs(ph) do
    if type(v) == "table" then
      c.steps[s] = { absolute = v.absolute, absoluteValue = v.absolute_value,
                     channelFunction = v.channel_function, relative = v.relative }
    end
  end
  return c
end

local function rawKeys(ph)
  local keys = {}
  for k, v in pairs(ph) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) .. "=" .. tostring(v) end
  table.sort(keys)
  return keys
end

local function progValues()
  local out, active = {}, 0
  local okF, idx = pcall(SelectionFirst)
  local guard = 0
  while okF and idx and guard < 200 do
    local okS, sel = pcall(GetSubfixture, idx)
    for _, sf in ipairs((okS and sel) and channelOwners(sel, {}, 0) or {}) do
      local id = subfixtureId(sf)
      local rec = { selectionIndex = idx, class = class(sf), uiChannels = 0, channels = {} }
      local okU, chans = pcall(GetUIChannels, sf)
      if okU and type(chans) == "table" then
        rec.uiChannels = #chans
        for _, ui in ipairs(chans) do
          local okA, a = pcall(GetAttributeByUIChannel, ui)
          local attr = (okA and a) and str(a.name) or ("ui" .. tostring(ui))
          local okP, ph = pcall(GetProgPhaser, ui, false)
          if okP and type(ph) == "table" then
            if not report.rawFirst then report.rawFirst = { subfixture = id, attribute = attr, keys = rawKeys(ph) } end
            local c = phaserRecord(ph)
            local any = (c.maskValue or 0) ~= 0 or (c.maskPhaser or 0) ~= 0 or c.absPreset or c.relPreset
            if any then
              rec.channels[attr] = c
              active = active + 1
              if not report.rawSample then report.rawSample = { subfixture = id, attribute = attr, keys = rawKeys(ph) } end
            end
          elseif not okP then
            rec.errors = (rec.errors or 0) + 1
            rec.lastError = tostring(ph)
          end
        end
      else
        rec.uiChannelsError = tostring(chans)
      end
      out[id] = rec
    end
    local okN, nidx = pcall(SelectionNext, idx)
    if not okN then break end
    idx, guard = nidx, guard + 1
  end
  return out, active
end

local STROBE_TARGET = "302"
local STROBE_DONORS = { "301", "303", "304", "305" }

-- Value of one channel as text: the preset, or step 1's absolute rounded to 0.01.
local function chanValue(c)
  if not c then return nil end
  if c.absPreset then return "preset " .. c.absPreset end
  local s = c.steps and c.steps[1]
  if not s or s.absolute == nil then return "?" end
  return string.format("%g", math.floor(s.absolute * 100 + 0.5) / 100)
end

-- One part: select the strobes, At the part into the programmer, read it.
local function readStrobePart(p)
  local rec = { sequence = p.sequence, cue = p.cue, part = p.part, attempts = {} }
  local no = sequenceNo(p.sequence)
  rec.sequenceNo = no
  if no ~= p.no then
    warn("%s: sequence number %s, expected %d; skipped", p.sequence, tostring(no), p.no)
    return rec
  end
  local forms = {
    string.format("At Sequence %d Cue %d Part %d", no, p.cue, p.part),
    string.format("At Sequence %d Cue %d", no, p.cue),
  }
  for _, form in ipairs(forms) do
    run("ClearAll")
    local att = { command = form, select = run(STROBE_SELECT) }
    att.result = run(form)
    pcall(coroutine.yield, 0.2)
    if isOk(att.result) then att.values, att.activeChannels = progValues() end
    rec.attempts[#rec.attempts + 1] = att
    breathe()
    if att.activeChannels and att.activeChannels > 0 then rec.values = att.values; break end
  end
  run("ClearAll")
  return rec
end

-- subfixture -> { attr -> value text }
local function strobeSignature(values)
  local sig = {}
  for id, v in pairs(values or {}) do
    sig[id] = {}
    if type(v.channels) == "table" then
      for attr, c in pairs(v.channels) do sig[id][attr] = chanValue(c) end
    end
  end
  return sig
end

-- What 302 lacks that all four donors share, per subfixture (.1, .2 and the parent).
local function strobePlan(rec)
  local sig, items = strobeSignature(rec.values), {}
  for _, suffix in ipairs({ "", ".1", ".2" }) do
    local attrs = {}
    for _, d in ipairs(STROBE_DONORS) do
      for attr in pairs(sig[d .. suffix] or {}) do attrs[attr] = true end
    end
    local names = {}
    for attr in pairs(attrs) do names[#names + 1] = attr end
    table.sort(names)
    for _, attr in ipairs(names) do
      local first, same = nil, true
      for _, d in ipairs(STROBE_DONORS) do
        local v = (sig[d .. suffix] or {})[attr]
        if first == nil then first = v end
        if v == nil or v ~= first then same = false end
      end
      local target = STROBE_TARGET .. suffix
      local have = (sig[target] or {})[attr]
      if not same then
        warn("%s cue %d: donors differ on %s%s; that part is skipped", rec.sequence, rec.cue, suffix, attr)
        rec.conflict = rec.conflict or {}
        rec.conflict[suffix] = true
      elseif have == first then
        -- 302 already has it
      else
        items[#items + 1] = { subfixture = target, suffix = suffix, attribute = attr, value = first,
                              was = have, replace = (have ~= nil) or nil }
      end
    end
  end
  local kept = {}
  for _, it in ipairs(items) do
    if not (rec.conflict and rec.conflict[it.suffix]) then kept[#kept + 1] = it end
  end
  return kept
end

-- Copy, don't type values: on the Atomic's Beam Plate `Attribute "ColorRGB_R" At 100` stores R 0
-- (inverted) and pulls in the other colour channels (probe 2026-12-03). So load the donor's values
-- from the part and copy them in the programmer (`Fixture 302.2 At Fixture 301.2`, verified).
local function strobeCommands(rec, items)
  local donor = STROBE_DONORS[1]
  local partAddr = string.format("Sequence %d Cue %d Part %d", rec.sequenceNo, rec.cue, rec.part)
  local cmds, done = { "ClearAll" }, {}
  for _, it in ipairs(items) do
    if not done[it.suffix] then
      done[it.suffix] = true
      cmds[#cmds + 1] = "Fixture " .. donor .. it.suffix
      cmds[#cmds + 1] = "At " .. partAddr
      cmds[#cmds + 1] = string.format("Fixture %s%s At Fixture %s%s", STROBE_TARGET, it.suffix, donor, it.suffix)
    end
  end
  cmds[#cmds + 1] = "Store " .. partAddr .. " /Merge"
  cmds[#cmds + 1] = "ClearAll"
  return cmds
end

-- Probe (programmer only): which command form sets a colour channel on 302.2, read after each step.
local PROBE_STEPS = {
  { "ClearAll", "Fixture 302.2", 'Attribute "ColorMacro1" At 0', 'Attribute "ColorRGB_B" At 0',
    'Attribute "ColorRGB_G" At 0', 'Attribute "ColorRGB_R" At 0' },
  { "ClearAll", "Fixture 301.2", "At Sequence 41 Cue 1 Part 0", "Fixture 302.2 At Fixture 301.2", "Fixture 301.2 + 302.2" },
}
local function probeStrobeColour()
  report.probe = {}
  for i, steps in ipairs(PROBE_STEPS) do
    local seq = { steps = {} }
    for _, cmd in ipairs(steps) do
      local res = run(cmd)
      pcall(coroutine.yield, 0.1)
      local vals = progValues()
      local sig = strobeSignature(vals)
      seq.steps[#seq.steps + 1] = { command = cmd, result = res, ["302.2"] = sig["302.2"], ["301.2"] = sig["301.2"] }
    end
    report.probe[i] = seq
  end
  run("ClearAll")
end

local function fidsKey(rec) return table.concat(rec.fids or {}, ",") end

-- `strobes stunt`: the stunt strobe bumps and faders (Martin 2026-12-04: 302 lacks DUR and strobe in
-- the bumps and the fader). Part = the part's Index - 1 (inventory 170956), every part of each cue.
local XT = {}   -- tool fields (200-local limit); defined before its first use
XT.STUNT_STROBE_PARTS = {
  { sequence = "STROBE DIM", no = 5090, cue = 1, part = 0 }, { sequence = "STROBE DIM", no = 5090, cue = 1, part = 1 },
  { sequence = "STROBE SWEEP", no = 5100, cue = 1, part = 0 }, { sequence = "STROBE SWEEP", no = 5100, cue = 1, part = 1 },
  { sequence = "STROBE SWEEP", no = 5100, cue = 2, part = 0 }, { sequence = "STROBE SWEEP", no = 5100, cue = 2, part = 1 },
  { sequence = "BEAM SHUTTER FAST#3", no = 5101, cue = 1, part = 0 },
  { sequence = "STROB ALL", no = 5102, cue = 1, part = 0 }, { sequence = "STROB ALL", no = 5102, cue = 1, part = 1 },
  { sequence = "STROBE G4", no = 5103, cue = 1, part = 0 }, { sequence = "STROBE G4", no = 5103, cue = 2, part = 0 },
  { sequence = "STROBE G4", no = 5103, cue = 3, part = 0 }, { sequence = "STROBE G4", no = 5103, cue = 4, part = 0 },
  { sequence = "STROB L/R", no = 5104, cue = 1, part = 0 }, { sequence = "STROB L/R", no = 5104, cue = 1, part = 1 },
  { sequence = "STROB L/R", no = 5104, cue = 2, part = 0 }, { sequence = "STROB L/R", no = 5104, cue = 2, part = 1 },
  { sequence = "STR0BE", no = 5107, cue = 1, part = 0 }, { sequence = "STR0BE", no = 5107, cue = 1, part = 1 },
  { sequence = "STR0BE", no = 5107, cue = 1, part = 2 },
}

local function toolStrobes(apply, partsList)
  local STROBE_PARTS = partsList or STROBE_PARTS
  report.parts = {}
  -- Control: a known programmer value, to prove the read works (programmer only).
  run("ClearAll")
  local ctl = { select = run(STROBE_SELECT), command = "At 50" }
  ctl.result = run("At 50")
  pcall(coroutine.yield, 0.2)
  local _, active = progValues()
  ctl.activeChannels = active
  report.control = ctl
  run("ClearAll")
  if active == 0 then warn("control: At 50 read back nothing; stopped"); return end

  local todo = 0
  for _, p in ipairs(STROBE_PARTS) do
    local rec = readStrobePart(p)
    if rec.values then
      rec.plan = strobePlan(rec)
      if #rec.plan > 0 then rec.commands = strobeCommands(rec, rec.plan); todo = todo + 1 end
    else
      warn("%s cue %d: no values read", p.sequence, p.cue)
    end
    report.parts[#report.parts + 1] = rec
  end
  report.toStore = todo
  note("%d of %d parts to store", todo, #STROBE_PARTS)
  if not apply or todo == 0 then return end

  local lines = {}
  for _, rec in ipairs(report.parts) do
    if rec.commands then
      local what = {}
      for _, it in ipairs(rec.plan) do
        what[#what + 1] = it.subfixture .. " " .. it.attribute .. " " .. (it.was and (it.was .. " -> ") or "") .. it.value
      end
      lines[#lines + 1] = string.format("%s cue %d: %s", rec.sequence, rec.cue, table.concat(what, ", "))
    end
  end
  local storedBefore = scanStoredParts()
  if SELECTION_UNDO then pcall(CloseUndo, SELECTION_UNDO); SELECTION_UNDO = nil end
  if not askConfirm("WOT_Tools: strobes",
    "Give 302 the values the other four strobes have:\n" .. table.concat(lines, "\n") ..
    "\nStore /Merge, one undo: one Oops reverts it.") then return end

  OPEN_UNDO = CreateUndo("WOT strobes 302 " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local failed = 0
  report.applied = { commands = 0, failed = 0, log = {} }
  for _, rec in ipairs(report.parts) do
    for _, cmd in ipairs(rec.commands or {}) do
      if failed > 0 then break end
      local res = run(cmd, undo)
      report.applied.commands = report.applied.commands + 1
      report.applied.log[#report.applied.log + 1] = cmd .. " -> " .. res
      if not isOk(res) then
        failed = failed + 1
        warn("refused: %s -> %s; stopped", cmd, res)
        run("ClearAll", undo)
      end
    end
  end
  report.applied.failed = failed

  -- Read back under the same undo: the plan must be empty, the other strobes unchanged,
  -- and among the stored-value parts only the stored ones may change, by 302 alone.
  SELECTION_UNDO = undo
  report.readBack = {}
  local mismatches = 0
  for i, p in ipairs(STROBE_PARTS) do
    local before, after = report.parts[i], readStrobePart(p)
    local rb = { sequence = p.sequence, cue = p.cue, values = after.values }
    rb.plan = after.values and strobePlan(after) or nil
    if not after.values then warn("read-back: %s cue %d read nothing", p.sequence, p.cue); mismatches = mismatches + 1
    elseif #rb.plan > 0 then mismatches = mismatches + #rb.plan; warn("read-back: %s cue %d: %d values still lacking or different", p.sequence, p.cue, #rb.plan) end
    local sb, sa = strobeSignature(before.values), strobeSignature(after.values)
    for id, m in pairs(sb) do
      if id:sub(1, #STROBE_TARGET) ~= STROBE_TARGET then
        for attr, v in pairs(m) do
          if (sa[id] or {})[attr] ~= v then
            mismatches = mismatches + 1
            warn("read-back: %s cue %d %s %s was %s, now %s", p.sequence, p.cue, id, attr, v, tostring((sa[id] or {})[attr]))
          end
        end
      end
    end
    report.readBack[#report.readBack + 1] = rb
  end
  local storedAfter = scanStoredParts()
  local beforeBy, changed = {}, {}
  for _, r in ipairs(storedBefore) do beforeBy[r.addr or "?"] = r end
  local expected = {}
  for _, rec in ipairs(report.parts) do
    if rec.commands then expected[string.format("Sequence %d.%d.%d", rec.sequenceNo, rec.cue * 1000, rec.part)] = true end
  end
  for _, r in ipairs(storedAfter) do
    local b = beforeBy[r.addr or "?"]
    local was, now = b and fidsKey(b) or "(not a stored part)", fidsKey(r)
    if was ~= now then
      changed[#changed + 1] = { addr = r.addr, sequence = r.sequence, before = was, after = now, expected = expected[r.addr] or false }
      if not expected[r.addr] then mismatches = mismatches + 1; warn("unexpected change: %s (%s)", tostring(r.addr), tostring(r.sequence)) end
    end
    beforeBy[r.addr or "?"] = nil
  end
  for a in pairs(beforeBy) do
    mismatches = mismatches + 1
    warn("stored part gone: %s", a)
  end
  report.storedParts = { before = #storedBefore, after = #storedAfter, changed = changed }
  report.applied.mismatches = mismatches
  SELECTION_UNDO = nil
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d commands, %d failed, %d read-back mismatches", report.applied.commands, failed, mismatches)
end

------------------------------------------------------------------------------
-- tool: timecode (read only): every timecode object that names one of TC_SEQUENCES, with all its
-- properties, so we see how the 3-hit bump sequences are fired (Go+ or Goto a cue, and how often).
------------------------------------------------------------------------------
local TC_SEQUENCES = { "BUMP1 KEYS SANG 3 [07]", "BUMP2 SHE BANGS [08]", "INTRO BUMP LETS GET [08]",
                       "KEYS BUMPS 2 [07]", "STROBE1 SHE BANGS [08]", "WASH 4 BUMP" }

local function timecodePool()
  local ok, pool = pcall(function() return DataPool().Timecodes end)
  if ok and pool then return pool, "DataPool().Timecodes" end
  for _, c in ipairs(children(DataPool())) do
    if class(c):lower():find("timecode") then return c, "child " .. class(c) end
  end
  return nil, nil
end

local function toolTimecode(names, cap)
  names, cap = names or TC_SEQUENCES, cap or 400
  report.events, report.timecodes = {}, {}
  local pool, how = timecodePool()
  report.poolAccess = how
  if not pool then warn("no timecode pool found"); return end
  local wanted = {}
  for _, n in ipairs(names) do wanted[#wanted + 1] = normName(n) end
  local classes = {}
  local function walk(h, path, depth, tcName)
    if depth > 10 then return end
    for _, c in ipairs(children(h)) do
      local cl = class(c)
      classes[cl] = (classes[cl] or 0) + 1
      local here = path .. "/" .. cl .. " " .. tostring(str(c.name))
      local props = allProps(c)
      local hit = nil
      for _, v in pairs(props) do
        local s = normName(v)
        for _, n in ipairs(wanted) do
          if s:find(n, 1, true) then hit = n end
        end
      end
      if hit and #report.events < cap then
        report.events[#report.events + 1] = { timecode = tcName, sequence = hit, path = here, class = cl, props = props }
      end
      breathe()
      walk(c, here, depth + 1, tcName)
    end
  end
  for _, tc in ipairs(children(pool)) do
    local name = tostring(str(tc.name))
    report.timecodes[#report.timecodes + 1] = name
    walk(tc, name, 0, name)
  end
  report.classes = classes
  note("%d timecode shows, %d events naming the bump sequences", #report.timecodes, #report.events)
end

------------------------------------------------------------------------------
-- tool: tempo (read only). For the speed review of phaser lines: every cue or part property
-- in the Default sequences that mentions BPM or the SONG master (song cues set the tempo with
-- `Master 3."SONG" At BPM <n>`), and the timecode events of the phaser sequences in TEMPO_SEQUENCES.
------------------------------------------------------------------------------
local TEMPO_SEQUENCES = { "CIRCLE1 LETS GET [08]", "DIM1 LETS GET [08]", "DIM2 FREESTYLA [08]", "FREAD VERSE 1 KNIPS [01]",
                         "Track 1 'GUILTY FINALE [08]'" }

local function toolTempo()
  report.tempoCommands = {}
  for _, seq in ipairs(children(DataPool().Sequences)) do
    local sname = normName(str(seq.name))
    for _, c in ipairs(children(seq)) do
      local objs = { c }
      for _, pt in ipairs(children(c)) do objs[#objs + 1] = pt end
      for _, o in ipairs(objs) do
        for k, v in pairs(allProps(o)) do
          local u = tostring(v):upper()
          if (u:find("BPM", 1, true) or u:find("SONG", 1, true) or u:find("MASTER", 1, true))
              and not k:upper():find("SPEED", 1, true) and k:upper() ~= "NAME" then
            report.tempoCommands[#report.tempoCommands + 1] = { sequence = sname, cue = get(c, "No"),
              cueName = normName(str(c.name)), class = class(o), prop = k, value = tostring(v) }
          end
        end
      end
    end
    breathe()
  end
  note("%d cue/part properties mention BPM, SONG or Master", #report.tempoCommands)
  toolTimecode(TEMPO_SEQUENCES, 2000)
end

------------------------------------------------------------------------------
-- tool: cuelit (read only; uses the programmer and the selection, then ClearAll). For each cue part
-- with recipe lines in LIT_SEQUENCES: select the washes and strobes, At the part into the programmer
-- and list the units that get a value, with their values. Shows what an X step lights on today's rig
-- (MAtricks semantics such as Width are not documented). Then the timecode events of these sequences.
------------------------------------------------------------------------------
local LIT_SEQUENCES = { "COL STR G4", "KEY BUMPS [07]", "PLATE G4B#2", "DANS PÅ BORDET INTRO", "BLIND G4#2", "COLORSTACKROW1", "BLIND G3", "COL STR G3", "BLIND L/R", "COL STR L/R", "WASH 2 BUMP", "COL STR RND6", "COL STR RND12", "BLIND RND6", "BLIND RND12" }
local LIT_SELECT = "Fixture 101 Thru 108 + 301 Thru 306 + 401 Thru 412"

local function toolCueLit()
  report.cueLit = {}
  for _, name in ipairs(LIT_SEQUENCES) do
    local no, seq = sequenceNo(name)
    if not seq then warn("%s: no such sequence; skipped", name) else
      for _, c in ipairs(children(seq)) do
        local n = number(get(c, "No"))
        if class(c) == "Cue" and n and n >= 1 then
          for _, pt in ipairs(children(c)) do
            if #children(pt) > 0 then
              local partNo = (addr(pt, false) or ""):match("%.(%d+)$") or "0"
              run("ClearAll")
              local rec = { sequence = name, cue = n, part = partNo, select = run(LIT_SELECT), lit = {} }
              rec.command = string.format("At Sequence %d Cue %s Part %s", no, string.format("%g", n), partNo)
              rec.result = run(rec.command)
              pcall(coroutine.yield, 0.2)
              local vals, active = progValues()
              rec.activeChannels = active
              for id, r in pairs(vals) do
                local attrs = {}
                for attr, ch in pairs(r.channels or {}) do attrs[attr] = chanValue(ch) end
                if next(attrs) then rec.lit[id] = attrs end
              end
              report.cueLit[#report.cueLit + 1] = rec
              breathe()
            end
          end
        end
      end
    end
  end
  run("ClearAll")
  note("%d cue parts read", #report.cueLit)
  local keep = report.cueLit
  toolTimecode(LIT_SEQUENCES, 1000)
  report.cueLit = keep
end

------------------------------------------------------------------------------
-- tool: bumps probe. Discovery for the 4/12-cue bumps (venues/stavanger/bumps.md), on WASH 4 BUMP
-- (no timecode events). Under one undo, after Confirm: set one recipe line's X to another value
-- and back, trying address forms until one reads back; copy cue 1 to a spare cue and delete it.
-- Every line of the sequence is snapshotted before and after each step, to catch a wrong target.
------------------------------------------------------------------------------
local PROBE_SEQ, PROBE_SPARE = "WASH 4 BUMP", 99

local function seqSnapshot(seq)
  local s = {}
  for _, c in ipairs(children(seq)) do
    for pi, part in ipairs(children(c)) do
      for li, line in ipairs(children(part)) do
        s[#s + 1] = string.format("cue %s part %d line %d: X %s, XGroup %s, sel %s", tostring(get(c, "No")), pi, li,
          tostring(get(line, "X")), tostring(get(line, "XGROUP")), normName(get(line, "SELECTION") or ""))
      end
    end
  end
  table.sort(s)
  return s
end

local function snapDiff(a, b)
  local d = {}
  for _, x in ipairs(minus(a, b)) do d[#d + 1] = "- " .. x end
  for _, x in ipairs(minus(b, a)) do d[#d + 1] = "+ " .. x end
  return d
end

local function probeBumps()
  local no, seq = sequenceNo(PROBE_SEQ)
  if not seq then warn("no sequence %s", PROBE_SEQ); return end
  report.sequence = { name = PROBE_SEQ, no = no }
  local function cueByNo(n)
    for _, c in ipairs(children(seq)) do
      if class(c) == "Cue" and number(get(c, "No")) == n then return c end
    end
    return nil
  end
  local cue1 = cueByNo(1)
  if not cue1 then warn("cue 1 not found"); return end
  if cueByNo(PROBE_SPARE) then warn("cue %d exists already; stopped", PROBE_SPARE); return end
  local line, part, partIdx
  for pi, pt in ipairs(children(cue1)) do
    for _, ln in ipairs(children(pt)) do
      if not line and normName(get(ln, "SELECTION") or ""):find("WASH XY", 1, true) then line, part, partIdx = ln, pt, pi end
    end
  end
  if not line then warn("no WASH XY line in cue 1"); return end
  local partAddr = addr(part, false) or "?"
  local partNo = partAddr:match("%.(%d+)$") or "?"
  report.line = { addr = addr(line, false), addrName = addr(line, true), cmdlineIndex = cmdlineIndex(line),
                  partAddr = partAddr, partIndex = partIdx, partCmdlineIndex = cmdlineIndex(part),
                  partNo = get(part, "No"), cueAddr = addr(cue1, false), x = get(line, "X"), xgroup = get(line, "XGROUP") }
  if not askConfirm("WOT_Tools: bumps probe",
    "Discovery on sequence '" .. PROBE_SEQ .. "', one undo:\n- set one recipe line's X to 2 and back to " ..
    tostring(get(line, "X")) .. "\n- copy cue 1 to cue " .. PROBE_SPARE .. ", check it, delete it\nOne Oops reverts all of it.") then return end
  OPEN_UNDO = CreateUndo("WOT bumps probe")
  local undo = OPEN_UNDO
  local orig = tostring(get(line, "X"))
  local probeVal = (orig == "2") and "3" or "2"
  local li = cmdlineIndex(line) or 1
  local forms = {
    string.format("Sequence %d Cue 1 Part %s.%d", no, partNo, li),
    tostring(addr(line, false)),
    string.format("Sequence %d Cue 1 Part %s Recipe %d", no, partNo, li),
  }
  report.setForms = {}
  for _, form in ipairs(forms) do
    local before = seqSnapshot(seq)
    local rec = { form = form }
    rec.result = run(string.format('Set %s Property "X" "%s"', form, probeVal), undo)
    rec.after = tostring(get(line, "X"))
    rec.diff = snapDiff(before, seqSnapshot(seq))
    rec.works = isOk(rec.result) and rec.after == probeVal and #rec.diff == 2
    if rec.after == probeVal then
      rec.restore = run(string.format('Set %s Property "X" "%s"', form, orig), undo)
      rec.restored = tostring(get(line, "X"))
    end
    rec.diffAfterRestore = snapDiff(before, seqSnapshot(seq))
    report.setForms[#report.setForms + 1] = rec
    if #rec.diffAfterRestore > 0 then warn("form %s left changes: %s", form, table.concat(rec.diffAfterRestore, "; ")); break end
    if rec.works then break end
  end

  report.copy = {}
  local before = seqSnapshot(seq)
  for _, cmd in ipairs({ string.format("Copy Sequence %d Cue 1 At Sequence %d Cue %d /NoConfirmation", no, no, PROBE_SPARE),
                         string.format("Copy Sequence %d Cue 1 At Sequence %d Cue %d", no, no, PROBE_SPARE) }) do
    local rec = { command = cmd }
    rec.result = run(cmd, undo)
    local spare = cueByNo(PROBE_SPARE)
    rec.created = spare ~= nil
    if spare then
      rec.spareLines = {}
      for _, pt in ipairs(children(spare)) do
        for _, ln in ipairs(children(pt)) do
          rec.spareLines[#rec.spareLines + 1] = { part = str(pt.name), name = str(ln.name), x = get(ln, "X"), xgroup = get(ln, "XGROUP") }
        end
      end
      rec.spareProps = allProps(spare)
      rec.cue1Props = allProps(cue1)
    end
    report.copy[#report.copy + 1] = rec
    if spare then break end
  end
  if cueByNo(PROBE_SPARE) then
    local del = { command = string.format("Delete Sequence %d Cue %d /NoConfirmation", no, PROBE_SPARE) }
    del.result = run(del.command, undo)
    del.gone = cueByNo(PROBE_SPARE) == nil
    report.delete = del
    if not del.gone then warn("spare cue %d is still there: Oops, or delete it by hand", PROBE_SPARE) end
  end
  report.copyDiffAfter = snapDiff(before, seqSnapshot(seq))
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("probe done: set forms %d tried, copy %s", #report.setForms, tostring(report.copy[#report.copy] and report.copy[#report.copy].created))
end

------------------------------------------------------------------------------
-- tool: bumps / bumps apply. Rotating bump sequences (venues/stavanger/bumps.md): per role its own
-- step count, lcm(steps) cues. New cues are copies of copyFrom; every line gets its Group and X.
-- Forms verified by `bumps probe` (2026-12-03): Set Sequence <n> Cue <c> Part <p>.<line> Property,
-- Copy Sequence <n> Cue <c> At Sequence <n> Cue <new> /NoConfirmation.
------------------------------------------------------------------------------
-- BEGIN GENERATED: bumps (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_170956.json --write)
-- Per sequence: cue count now and planned, the cue new cues copy, and per cue the Group/X per line group.
local BUMP_TARGETS = {
  { sequence = "BUMP1 KEYS SANG 3 [07]", no = 589, cuesNow = 4, cues = 4, copyFrom = 1, plan = {
    { cue = 1, lines = { { group = "WASH SYM", xgroup = 4, x = 1 } } },
    { cue = 2, lines = { { group = "WASH SYM", xgroup = 4, x = 2 } } },
    { cue = 3, lines = { { group = "WASH SYM", xgroup = 4, x = 3 } } },
    { cue = 4, lines = { { group = "WASH SYM", xgroup = 4, x = 4 } } },
  } },
  { sequence = "WASH 4 BUMP", no = 5031, cuesNow = 4, cues = 4, copyFrom = 1, plan = {
    { cue = 1, lines = { { group = "WASH XY", xgroup = 4, x = 1 } } },
    { cue = 2, lines = { { group = "WASH XY", xgroup = 4, x = 2 } } },
    { cue = 3, lines = { { group = "WASH XY", xgroup = 4, x = 3 } } },
    { cue = 4, lines = { { group = "WASH XY", xgroup = 4, x = 4 } } },
  } },
  { sequence = "BUMP2 SHE BANGS [08]", no = 720, cuesNow = 12, cues = 12, copyFrom = 1, plan = {
    { cue = 1, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 1 } } },
    { cue = 2, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 4 } } },
    { cue = 3, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 2 } } },
    { cue = 4, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 3 } } },
    { cue = 5, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 1 } } },
    { cue = 6, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 4 } } },
    { cue = 7, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 2 } } },
    { cue = 8, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 3 } } },
    { cue = 9, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 1 } } },
    { cue = 10, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 4 } } },
    { cue = 11, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 2 } } },
    { cue = 12, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 3 } } },
  } },
  { sequence = "INTRO BUMP LETS GET [08]", no = 723, cuesNow = 12, cues = 12, copyFrom = 1, plan = {
    { cue = 1, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 1 } } },
    { cue = 2, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 4 } } },
    { cue = 3, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 2 } } },
    { cue = 4, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 3 } } },
    { cue = 5, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 1 } } },
    { cue = 6, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 4 } } },
    { cue = 7, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 2 } } },
    { cue = 8, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 3 } } },
    { cue = 9, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 1 } } },
    { cue = 10, lines = { { group = "SPOT GRID", xgroup = 3, x = 1 }, { group = "WASH GRID", xgroup = 4, x = 4 } } },
    { cue = 11, lines = { { group = "SPOT GRID", xgroup = 3, x = 3 }, { group = "WASH GRID", xgroup = 4, x = 2 } } },
    { cue = 12, lines = { { group = "SPOT GRID", xgroup = 3, x = 2 }, { group = "WASH GRID", xgroup = 4, x = 3 } } },
  } },
  { sequence = "INTRO BUMPS SANG 4 [07]", no = 598, cuesNow = 8, cues = 8, copyFrom = 1, plan = {
    { cue = 1, lines = { { group = "WASH GRID", xgroup = 8, x = 1 } } },
    { cue = 2, lines = { { group = "WASH GRID", xgroup = 8, x = 8 } } },
    { cue = 3, lines = { { group = "WASH GRID", xgroup = 8, x = 2 } } },
    { cue = 4, lines = { { group = "WASH GRID", xgroup = 8, x = 7 } } },
    { cue = 5, lines = { { group = "WASH GRID", xgroup = 8, x = 3 } } },
    { cue = 6, lines = { { group = "WASH GRID", xgroup = 8, x = 6 } } },
    { cue = 7, lines = { { group = "WASH GRID", xgroup = 8, x = 4 } } },
    { cue = 8, lines = { { group = "WASH GRID", xgroup = 8, x = 5 } } },
  } },
  { sequence = "PRE INTRO BUMPS [01]", no = 199, cuesNow = 8, cues = 8, copyFrom = 1, plan = {
    { cue = 1, lines = { { group = "WASH GRID", xgroup = 8, x = 1 } } },
    { cue = 2, lines = { { group = "WASH GRID", xgroup = 8, x = 4 } } },
    { cue = 3, lines = { { group = "WASH GRID", xgroup = 8, x = 2 } } },
    { cue = 4, lines = { { group = "WASH GRID", xgroup = 8, x = 3 } } },
    { cue = 5, lines = { { group = "WASH GRID", xgroup = 8, x = 5 } } },
    { cue = 6, lines = { { group = "WASH GRID", xgroup = 8, x = 8 } } },
    { cue = 7, lines = { { group = "WASH GRID", xgroup = 8, x = 6 } } },
    { cue = 8, lines = { { group = "WASH GRID", xgroup = 8, x = 7 } } },
  } },
}
-- END GENERATED: bumps

-- BEGIN GENERATED: recipes (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_170956.json --write)
-- Per recipe line: sequence, cue, part (Index), line (Index), line name, and per property the
-- value the inventory read (from) and the target (to). The plugin changes a line only while it holds from.
local RECIPE_TARGETS = {
  { rule = "wash-2-bump-odd-even", sequence = "WASH 2 BUMP", no = 5032, cue = 1, part = 2, line = 1, name = "[19 'WASH XY'/11 '100']", sets = { { prop = "XBlock", from = "4", to = "None" }, { prop = "XWings", from = "None", to = 2 } } },
  { rule = "wash-2-bump-odd-even", sequence = "WASH 2 BUMP", no = 5032, cue = 2, part = 2, line = 1, name = "[19 'WASH XY'/11 '100']", sets = { { prop = "XBlock", from = "4", to = "None" }, { prop = "XWings", from = "None", to = 2 } } },
}
-- END GENERATED: recipes

-- A hold cue has no recipe lines, no own data and no command. On Go it replays the
-- tracked look of the cue before it. The bumps tool keeps such cues untouched and
-- leaves them out of the cue count (INTRO BUMP LETS GET [08] cue 2.1, Martin 2026-12-03).
local function isHoldCue(c)
  local cmd = get(c, "CMD") or get(c, "COMMAND")
  if cmd and cmd ~= "" and cmd ~= "None" then return false end
  for _, pt in ipairs(children(c)) do
    if #children(pt) > 0 then return false end
    if (get(pt, "OWNDATAPRESENT") or ""):lower() == "yes" then return false end
  end
  return true
end

-- Cues numbered 1 and up, keyed by number; hold cues go to the second table instead.
local function seqCues(seq)
  local cues, holds = {}, {}
  for _, c in ipairs(children(seq)) do
    local n = number(get(c, "No"))
    if class(c) == "Cue" and n and n >= 1 then
      if isHoldCue(c) then holds[#holds + 1] = n else cues[n] = c end
    end
  end
  table.sort(holds)
  return cues, holds
end

-- Lines of a cue with their command address and current Group/X, keyed by group name.
local function cueLines(cue, seqNo, cueNo)
  local out = {}
  for _, pt in ipairs(children(cue)) do
    local partNo = (addr(pt, false) or ""):match("%.(%d+)$")
    for _, ln in ipairs(children(pt)) do
      local g = normName(get(ln, "SELECTION") or ""):match("'(.*)'$")
      if g then
        out[#out + 1] = { group = g, h = ln,
          address = string.format("Sequence %d Cue %d Part %s.%d", seqNo, cueNo, tostring(partNo), cmdlineIndex(ln) or 0),
          xgroup = number(get(ln, "XGROUP")), x = number(get(ln, "X")) }
      end
    end
  end
  return out
end

local function bumpRows(t, seq)
  local cues, rows, todo = seqCues(seq), {}, 0
  for _, pc in ipairs(t.plan) do
    local row = { cue = pc.cue, new = (cues[pc.cue] == nil), sets = {} }
    if not row.new then
      local ls = cueLines(cues[pc.cue], t.no, pc.cue)
      for _, want in ipairs(pc.lines) do
        local found = false
        for _, l in ipairs(ls) do
          if l.group == want.group then
            found = true
            if l.xgroup ~= want.xgroup then row.sets[#row.sets + 1] = { address = l.address, prop = "XGroup", from = l.xgroup, to = want.xgroup } end
            if l.x ~= want.x then row.sets[#row.sets + 1] = { address = l.address, prop = "X", from = l.x, to = want.x } end
          end
        end
        if not found then warn("%s cue %d: no line on %s", t.sequence, pc.cue, want.group) end
      end
    end
    todo = todo + #row.sets + (row.new and 1 or 0)
    rows[#rows + 1] = row
  end
  return rows, todo
end

local function toolBumps(apply)
  report.sequences = {}
  local work, total = {}, 0
  for _, t in ipairs(BUMP_TARGETS) do
    local no, seq = sequenceNo(t.sequence)
    local rec = { sequence = t.sequence, no = no, cuesPlanned = t.cues }
    report.sequences[#report.sequences + 1] = rec
    if not seq or no ~= t.no then
      warn("%s: sequence %s, expected %d; skipped", t.sequence, tostring(no), t.no)
    else
      local cues, holds = seqCues(seq)
      local count, maxNo = 0, 0
      for n in pairs(cues) do count = count + 1; if n > maxNo then maxNo = n end end
      rec.cuesNow = count
      if #holds > 0 then
        rec.holdCues = holds
        note("%s: hold cue(s) %s (no lines, no data) kept as they are, not counted", t.sequence,
          table.concat(holds, ", "))
      end
      if count ~= t.cuesNow and count ~= t.cues then
        warn("%s: %d cues, the plan expects %d (or %d when done); skipped", t.sequence, count, t.cuesNow, t.cues)
      elseif maxNo ~= count then
        warn("%s: cue numbers are not 1..%d; skipped", t.sequence, count)
      else
        rec.rows, rec.todo = bumpRows(t, seq)
        total = total + rec.todo
        work[#work + 1] = { t = t, seq = seq, rec = rec }
      end
    end
  end
  report.toDo = total
  note("%d sequences, %d cue copies + line sets to do", #work, total)

  -- Syntax check (no-op): set one line's XGroup to its own value.
  for _, w in ipairs(work) do
    local c1 = seqCues(w.seq)[1]
    local l = c1 and cueLines(c1, w.t.no, 1)[1]
    if l and l.xgroup then
      local u = CreateUndo("WOT bumps syntax check")
      report.syntaxCheck = { command = string.format('Set %s Property "XGroup" "%d"', l.address, l.xgroup) }
      report.syntaxCheck.result = run(report.syntaxCheck.command, u)
      pcall(CloseUndo, u)
      if not isOk(report.syntaxCheck.result) then warn("syntax check refused: %s", report.syntaxCheck.result) end
      break
    end
  end
  if not apply or total == 0 then return end
  if report.syntaxCheck and not isOk(report.syntaxCheck.result) then return end

  local lines = {}
  for _, w in ipairs(work) do
    lines[#lines + 1] = string.format("%s: %d -> %d cues%s", w.t.sequence, w.rec.cuesNow, w.t.cues,
      w.rec.holdCues and (" (hold cue " .. table.concat(w.rec.holdCues, ", ") .. " kept)") or "")
  end
  if not askConfirm("WOT_Tools: bumps", "Rotating bumps:\n" .. table.concat(lines, "\n") ..
      "\nNew cues copy cue 1; every line gets its Group and X. One undo: one Oops reverts it.") then return end
  OPEN_UNDO = CreateUndo("WOT bumps " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { copies = 0, sets = 0, failed = 0, log = {} }
  report.applied = applied
  local function do_(cmd)
    local res = run(cmd, undo)
    applied.log[#applied.log + 1] = cmd .. " -> " .. res
    if not isOk(res) then applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", cmd, res) end
    return isOk(res)
  end
  for _, w in ipairs(work) do
    if applied.failed > 0 then break end
    for _, row in ipairs(w.rec.rows) do
      if row.new and applied.failed == 0 then
        if do_(string.format("Copy Sequence %d Cue %d At Sequence %d Cue %d /NoConfirmation", w.t.no, w.t.copyFrom, w.t.no, row.cue)) then
          applied.copies = applied.copies + 1
        end
      end
    end
    if applied.failed == 0 then
      local rows = bumpRows(w.t, w.seq)       -- again, now every cue exists
      for _, row in ipairs(rows) do
        for _, s in ipairs(row.sets) do
          if applied.failed == 0 and do_(string.format('Set %s Property "%s" "%d"', s.address, s.prop, s.to)) then
            applied.sets = applied.sets + 1
          end
        end
      end
    end
    breathe()
  end
  -- Read back: every planned cue and line at its target, no extra cues, cook status.
  local mismatches = 0
  report.readBack = {}
  for _, w in ipairs(work) do
    local rows, left = bumpRows(w.t, w.seq)
    local cues, holds = seqCues(w.seq)
    local count = 0
    for _ in pairs(cues) do count = count + 1 end
    local rb = { sequence = w.t.sequence, cues = count, holdCues = holds, left = left, failedCook = {} }
    if #holds ~= #(w.rec.holdCues or {}) then
      mismatches = mismatches + 1
      warn("read-back: %s hold cues %d before, %d after", w.t.sequence, #(w.rec.holdCues or {}), #holds)
    end
    for n, c in pairs(cues) do
      for _, l in ipairs(cueLines(c, w.t.no, n)) do
        local f = get(l.h, "FAILEDCOOKEDPART")
        if f and f ~= "None" and f ~= "" then rb.failedCook[#rb.failedCook + 1] = string.format("cue %d %s: %s", n, l.group, f) end
      end
    end
    if count ~= w.t.cues or left > 0 then mismatches = mismatches + 1; warn("read-back: %s has %d cues, %d sets left", w.t.sequence, count, left) end
    report.readBack[#report.readBack + 1] = rb
  end
  applied.mismatches = mismatches
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d cue copies, %d line sets, %d failed, %d read-back mismatches", applied.copies, applied.sets, applied.failed, mismatches)
end

------------------------------------------------------------------------------
-- recipes: set MAtricks on recipe lines from the rules (tools/recipes.py plan).
-- A line changes only while it still holds the inventory's value ("from"); a line at
-- the target is "same"; any other value is "differs" and left alone.
------------------------------------------------------------------------------
-- Numbers compare by value, units ignored ("120.00 BPM" = 120); 0.006 covers a value onPC
-- shows with 2 decimals (2.6667 reads as 2.67). Anything else compares as text.
local function sameValue(a, b)
  a, b = tostring(a or ""):match("^%s*(.-)%s*$"), tostring(b or ""):match("^%s*(.-)%s*$")
  local na, nb = tonumber(a:match("^%-?%d+%.?%d*")), tonumber(b:match("^%-?%d+%.?%d*"))
  if na and nb then return math.abs(na - nb) < 0.006 end
  return a:lower() == b:lower()
end

local function childByIndex(h, i)
  for _, c in ipairs(children(h)) do
    local ok, n = pcall(function() return c:Index() end)
    if ok and n == i then return c end
  end
  return nil
end

-- The recipe line of a target, its command address, or nil and why not.
local function recipeLine(t)
  local no, seq = sequenceNo(t.sequence)
  if not seq or no ~= t.no then return nil, nil, string.format("sequence %s, expected %d", tostring(no), t.no) end
  local cue
  for _, c in ipairs(children(seq)) do
    local n = number(get(c, "No"))
    if class(c) == "Cue" and n and math.abs(n - t.cue) < 1e-6 then cue = c end
  end
  if not cue then return nil, nil, "no cue " .. tostring(t.cue) end
  local pt = childByIndex(cue, t.part)
  if not pt then return nil, nil, "no part " .. tostring(t.part) end
  local ln = childByIndex(pt, t.line)
  if not ln then return nil, nil, "no line " .. tostring(t.line) end
  local nm = normName(str(ln.name))
  if nm ~= normName(t.name) and not (t.assign and nm == normName(t.assign.toName)) then
    return nil, nil, "line " .. tostring(t.line) .. " is " .. nm
  end
  local partNo = (addr(pt, false) or ""):match("%.(%d+)$")
  local ci = cmdlineIndex(ln)
  if not partNo or not ci then return nil, nil, "no command address" end
  return ln, string.format("Sequence %d Cue %s Part %s.%d", t.no, string.format("%g", t.cue), partNo, ci)
end

local function recipeRows()
  local rows, counts = {}, { change = 0, same = 0, differs = 0, missing = 0, sets = 0 }
  for _, t in ipairs(RECIPE_TARGETS) do
    local ln, address, why = recipeLine(t)
    local row = { rule = t.rule, sequence = t.sequence, cue = t.cue, line = t.name, sets = {} }
    if not ln then
      row.status, row.error = "missing", why
      warn("%s cue %g: %s; skipped", t.sequence, t.cue, why)
    else
      row.address, row.speed = address, get(ln, "SPEEDX")
      local differs, change = false, false
      if t.assign then
        -- Selection change: Assign Group <no> At <line> (verified form, colourlines). After it every
        -- target is sent again and read back, so the line ends at the plan whatever Assign keeps.
        row.assign = { groupNo = t.assign.groupNo, group = t.assign.group, toName = t.assign.toName,
                       now = normName(str(ln.name)) }
        row.assign.status = (row.assign.now == normName(t.assign.toName)) and "same" or "change"
        if row.assign.status == "change" then change = true end
        row.matricksBefore = {}
        for _, k in ipairs({ "X", "Y", "XGROUP", "YGROUP", "XWINGS", "XBLOCK", "XSHUFFLE", "XWIDTH", "PRESET", "SPEEDX" }) do
          row.matricksBefore[k] = get(ln, k)
        end
      end
      for _, st in ipairs(t.sets) do
        local now = get(ln, st.prop:upper())
        local s1 = { prop = st.prop, now = now, from = st.from, to = st.to }
        if sameValue(now, st.to) then s1.status = "same"
        elseif sameValue(now, st.from) then s1.status = "change"; change = true
        else s1.status = "differs"; differs = true end
        row.sets[#row.sets + 1] = s1
      end
      row.status = differs and "differs" or (change and "change" or "same")
      if differs then warn("%s cue %g %s: value differs from the plan; line left alone", t.sequence, t.cue, normName(t.name)) end
    end
    counts[row.status] = counts[row.status] + 1
    if row.status == "change" then
      for _, s1 in ipairs(row.sets) do if s1.status == "change" then counts.sets = counts.sets + 1 end end
    end
    row.h = ln
    rows[#rows + 1] = row
  end
  return rows, counts
end

local function toolRecipes(apply)
  local rows, counts = recipeRows()
  report.recipes = {}
  local byRule = {}
  for _, r in ipairs(rows) do
    byRule[r.rule] = byRule[r.rule] or { change = 0, same = 0, differs = 0, missing = 0 }
    byRule[r.rule][r.status] = byRule[r.rule][r.status] + 1
    local copy = {}
    for k, v in pairs(r) do if k ~= "h" then copy[k] = v end end
    report.recipes[#report.recipes + 1] = copy
  end
  report.byRule, report.counts = byRule, counts
  note("%d lines: %d to change (%d property sets), %d same, %d differ, %d missing",
    #rows, counts.change, counts.sets, counts.same, counts.differs, counts.missing)

  -- Syntax check (no-op), once per property to change: set one line's value to its own value
  -- (the number only, as the apply sends it) and read it back unchanged.
  report.syntaxChecks = {}
  local checked, refused = {}, 0
  for _, r in ipairs(rows) do
    if r.status == "change" then
      for _, s1 in ipairs(r.sets) do
        local n = number(s1.now)
        local own = n and string.format("%g", n) or tostring(s1.now or ""):match("^%s*(.-)%s*$")
        if s1.status == "change" and not checked[s1.prop] and own ~= "" then
          checked[s1.prop] = true
          local u = CreateUndo("WOT recipes syntax check")
          local sc = { prop = s1.prop, command = string.format('Set %s Property "%s" "%s"', r.address, s1.prop, own) }
          sc.result = run(sc.command, u)
          pcall(CloseUndo, u)
          sc.readBack = get(r.h, s1.prop:upper())
          sc.unchanged = sameValue(sc.readBack, s1.now)
          if not isOk(sc.result) or not sc.unchanged then
            refused = refused + 1
            warn("syntax check %s: %s -> %s, reads %s", s1.prop, sc.command, tostring(sc.result), tostring(sc.readBack))
          end
          report.syntaxChecks[#report.syntaxChecks + 1] = sc
        end
      end
    end
  end
  for _, r in ipairs(rows) do
    for _, s1 in ipairs(r.sets) do
      if r.status == "change" and s1.status == "change" and not checked[s1.prop] then
        refused = refused + 1
        warn("no syntax check for %s (value %s): apply blocked", s1.prop, tostring(s1.now))
        checked[s1.prop] = true
      end
    end
  end
  if not apply or counts.change == 0 then return end
  if refused > 0 then warn("apply stopped: %d syntax check(s) failed", refused); return end

  local lines = {}
  for rule, c in pairs(byRule) do lines[#lines + 1] = string.format("%s: %d lines", rule, c.change) end
  local nAssign = 0
  for _, r in ipairs(rows) do if r.status == "change" and r.assign and r.assign.status == "change" then nAssign = nAssign + 1 end end
  if nAssign > 0 then lines[#lines + 1] = string.format("%d lines move to another group (Assign Group)", nAssign) end
  table.sort(lines)
  if not askConfirm("WOT_Tools: recipes", "Recipe line MAtricks:\n" .. table.concat(lines, "\n") ..
      string.format("\n%d property sets. Lines that differ from the plan are left alone. One undo: one Oops reverts it.", counts.sets)) then return end
  OPEN_UNDO = CreateUndo("WOT recipes " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { sets = 0, failed = 0, log = {} }
  report.applied = applied
  for _, r in ipairs(rows) do
    if applied.failed > 0 then break end
    if r.status == "change" then
      local assigned = r.assign and r.assign.status == "change"
      if assigned then
        local cmd = string.format("Assign Group %d At %s", r.assign.groupNo, r.address)
        local res = run(cmd, undo)
        applied.log[#applied.log + 1] = cmd .. " -> " .. res
        if isOk(res) then applied.assigns = (applied.assigns or 0) + 1
        else applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", cmd, res) end
        -- on r.assign (shared with the report's copy of the row)
        r.assign.matricksBefore, r.assign.matricksAfter = r.matricksBefore, {}
        for k in pairs(r.matricksBefore or {}) do r.assign.matricksAfter[k] = get(r.h, k) end
      end
      for _, s1 in ipairs(r.sets) do
        if (s1.status == "change" or (assigned and s1.status == "same")) and applied.failed == 0 then
          local cmd = string.format('Set %s Property "%s" "%s"', r.address, s1.prop, tostring(s1.to))
          local res = run(cmd, undo)
          applied.log[#applied.log + 1] = cmd .. " -> " .. res
          if isOk(res) then applied.sets = applied.sets + 1
          else applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", cmd, res) end
        end
      end
    end
    breathe()
  end
  -- Read back: every changed line at its target, cook status.
  local mismatches, failedCook = 0, {}
  for _, r in ipairs(rows) do
    if r.status == "change" and r.h then
      if r.assign then
        r.assign.readBack = normName(str(r.h.name))
        if r.assign.readBack ~= normName(r.assign.toName) then
          mismatches = mismatches + 1
          warn("read-back: %s cue %g line is %s, want %s", r.sequence, r.cue, r.assign.readBack, normName(r.assign.toName))
        end
        local pr = get(r.h, "PRESET")
        if pr ~= (r.matricksBefore or {}).PRESET then
          mismatches = mismatches + 1
          warn("read-back: %s cue %g preset %s, was %s", r.sequence, r.cue, tostring(pr), tostring((r.matricksBefore or {}).PRESET))
        end
      end
      for _, s1 in ipairs(r.sets) do
        local now = get(r.h, s1.prop:upper())
        s1.readBack = now
        if not sameValue(now, s1.to) then
          mismatches = mismatches + 1
          warn("read-back: %s %s %s = %s, want %s", r.sequence, normName(r.line), s1.prop, tostring(now), tostring(s1.to))
        end
      end
      local f = get(r.h, "FAILEDCOOKEDPART")
      if f and f ~= "None" and f ~= "" then failedCook[#failedCook + 1] = string.format("%s cue %g %s: %s", r.sequence, r.cue, normName(r.line), f) end
    end
  end
  applied.mismatches, applied.failedCook = mismatches, failedCook
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d group assigns, %d property sets, %d failed, %d read-back mismatches, %d failed cooks", applied.assigns or 0, applied.sets, applied.failed, mismatches, #failedCook)
end

------------------------------------------------------------------------------
-- main
------------------------------------------------------------------------------
------------------------------------------------------------------------------
-- tool: colourprobe (read only). Discovery for the VDO colour presets and WARMWHITE:
-- the VDO's colour channel functions (401.1 [Beams], 401.2 [Backlights]), and the values
-- each Color preset holds per fixture type. Then a programmer trial on 401.1 (no store),
-- read back with GetProgPhaser, and ClearAll.
------------------------------------------------------------------------------
local COLOUR_POOL, COLOUR_TYPES = 4, { "70 SlimPAR Pro Tri", "74 Mini-B", "77 PL-1", "66 12P Hex", "72 SnowBAT Pro Quad 9" }
local COLOUR_ATTRS = { ColorRGB_R = true, ColorRGB_G = true, ColorRGB_B = true, ColorRGB_W = true, CTC = true,
                       Color1 = true, Color2 = true, ColorRGB_RY = true, ColorRGB_UV = true, ColorRGB_GY = true }

local function uiMap()
  local map = {}
  local okC, n = pcall(GetSubfixtureCount)
  if not okC or type(n) ~= "number" then return map end
  for i = 0, n do
    local okS, sf = pcall(GetSubfixture, i)
    if okS and sf then
      local fx, fid = fixtureOf(sf)
      local t = fx and get(fx, "FIXTURETYPE") or "?"
      local okU, chans = pcall(GetUIChannels, i)
      if okU and type(chans) == "table" then
        for _, ui in ipairs(chans) do
          local okA, a = pcall(GetAttributeByUIChannel, ui)
          map[ui] = { type = t, fid = fid, sf = addr(sf, false), attr = (okA and a) and str(a.name) or nil }
        end
      end
    end
    if i % 200 == 0 then breathe() end
  end
  return map
end

local function channelInfo(ui)
  local okD, desc = pcall(GetUIChannel, ui)
  if not okD or type(desc) ~= "table" then return { error = tostring(desc) } end
  local rec = { attrIndex = desc.attr_index, logical = str(desc.logical_channel) }
  local okF, cf = pcall(GetChannelFunction, ui, desc.attr_index)
  if okF and cf then
    rec.function_ = propTable(cf, 40)
    rec.sets = {}
    for _, s in ipairs(children(cf)) do
      if #rec.sets < 40 then rec.sets[#rec.sets + 1] = propTable(s, 12) end
    end
    local okP, lc = pcall(function() return cf:Parent() end)
    if okP and lc then
      rec.functions = {}
      for _, f in ipairs(children(lc)) do rec.functions[#rec.functions + 1] = str(f.name) .. " (" .. class(f) .. ")" end
    end
  else
    rec.functionError = tostring(cf)
  end
  return rec
end

local function toolColourProbe()
  -- 1. VDO channel functions
  report.vdo = {}
  for _, part in ipairs({ "401.1", "401.2" }) do
    run("ClearAll")
    run("Fixture " .. part)
    local okF, idx = pcall(SelectionFirst)
    local rec = { selectionIndex = okF and idx or nil, channels = {} }
    if okF and idx then
      local okU, chans = pcall(GetUIChannels, idx)
      for _, ui in ipairs((okU and chans) or {}) do
        local okA, a = pcall(GetAttributeByUIChannel, ui)
        local attr = (okA and a) and str(a.name) or tostring(ui)
        if COLOUR_ATTRS[attr] or attr == "Shutter1" then rec.channels[attr] = channelInfo(ui) end
      end
    end
    report.vdo[part] = rec
    breathe()
  end
  run("ClearAll")
  -- 2. Colour preset values per type
  local map = uiMap()
  report.colourPresets = {}
  local pool = DataPool().PresetPools[COLOUR_POOL]
  local wanted = {}
  for _, t in ipairs(COLOUR_TYPES) do wanted[t] = true end
  for _, p in ipairs(children(pool)) do
    local rec = { no = get(p, "No"), name = str(p.name), mode = get(p, "PresetMode"), byType = {} }
    local ok, data = pcall(GetPresetData, p, false, true)
    if ok and type(data) == "table" then
      for k, entry in pairs(data) do
        local ui = (type(entry) == "table" and tonumber(entry.ui_channel_index)) or tonumber(k)
        local info = ui and map[ui]
        if info and (wanted[info.type] or info.type:find("VDO")) and type(entry) == "table" then
          local step = entry[1]
          rec.byType[info.type] = rec.byType[info.type] or { fixture = info.sf }
          rec.byType[info.type][info.attr or tostring(ui)] = type(step) == "table" and step.absolute or "?"
        end
      end
    else
      rec.error = tostring(data)
    end
    report.colourPresets[#report.colourPresets + 1] = rec
    breathe()
  end
  -- 3. Programmer trial on 401.1 (not stored)
  report.trial = {}
  run("ClearAll")
  run("Fixture 401.1")
  for _, c in ipairs({ 'Attribute "ColorRGB_R" At 100', 'Attribute "ColorRGB_G" At 60', 'Attribute "ColorRGB_B" At 20' }) do
    report.trial[#report.trial + 1] = { command = c, result = run(c) }
  end
  pcall(coroutine.yield, 0.2)
  local vals = progValues()
  report.trialValues = {}
  for id, r in pairs(vals) do
    local attrs = {}
    for attr, ch in pairs(r.channels or {}) do attrs[attr] = chanValue(ch) end
    report.trialValues[id] = attrs
  end
  run("ClearAll")
  note("colourprobe: VDO channels, %d colour presets, trial read", #report.colourPresets)
end


-- colourprobe trial: programmer only (nothing stored), each step from ClearAll, read back raw.
local COLOUR_TRIALS = {
  { name = "ctc cf2 abs", cmds = { "Fixture 401.1", 'Attribute "CTC" At 0' }, set = { channel_function = 2, absolute = 11.11 } },
  { name = "ctc cf1 absvalue", cmds = { "Fixture 401.1", 'Attribute "CTC" At 0' }, set = { channel_function = 1, absolute_value = 2039583 } },
  { name = "ctc absvalue only", cmds = { "Fixture 401.1", 'Attribute "CTC" At 0' }, set = { absolute_value = 2039583 } },
  { name = "ctc typed Kelvin form", cmds = { "Fixture 401.1", 'Attribute "CTC" At Absolute 3000' } },
}

local function rawValues()
  local vals = progValues()
  local out = {}
  for id, r in pairs(vals) do
    local attrs = {}
    for attr, ch in pairs(r.channels or {}) do
      local st = ch.steps and ch.steps[1] or {}
      attrs[attr] = { abs = st.absolute, absValue = st.absoluteValue, cf = st.channelFunction, preset = ch.absPreset }
    end
    if next(attrs) then out[id] = attrs end
  end
  return out
end

local function toolColourTrial()
  report.trials = {}
  for _, t in ipairs(COLOUR_TRIALS) do
    run("ClearAll")
    local rec = { name = t.name, commands = {} }
    for _, c in ipairs(t.cmds) do rec.commands[#rec.commands + 1] = c .. " -> " .. tostring(run(c)) end
    if t.set then
      run("Fixture 401.1")
      local okS, idx = pcall(SelectionFirst)
      local okU, chans = pcall(GetUIChannels, idx)
      for _, ui in ipairs((okU and chans) or {}) do
        local okA, a = pcall(GetAttributeByUIChannel, ui)
        if okA and a and str(a.name) == "CTC" then
          local ok, err = pcall(SetProgPhaserValue, ui, 1, t.set)
          rec.set = ok and "ok" or tostring(err)
        end
      end
    end
    pcall(coroutine.yield, 0.2)
    rec.values = rawValues()
    report.trials[#report.trials + 1] = rec
    breathe()
  end
  run("ClearAll")
  note("colourprobe trial: %d trials", #report.trials)
end

------------------------------------------------------------------------------
-- tool: vdocolour. The VDO Atomic Bold (blinders and plates) has no values in the Color presets
-- (inventory 2026-12-03 14:38). Per Color preset, store the VDO's [Beams] (.1) and [Backlights] (.2)
-- values: RGB as the SlimPAR Pro Tri holds them (the PL-1 precedent). CTC is left alone: SetProgPhaserValue
-- and typed At can't reach its Kelvin function (trial 2026-12-03 14:51). New preset WARMWHITE (Martin): RGB 100/60/20. Values go into the programmer through
-- SetProgPhaserValue (typed `At` on ColorRGB reads back inverted), then Store /Global /Merge.
-- Dry run: plan and a programmer trial (nothing stored). Apply: Confirm, one undo, read back.
------------------------------------------------------------------------------
local VDO_PARTS, VDO_TYPE, DONOR_TYPE = { "401.1", "401.2" }, "76 VDO Atomic Bold", "70 SlimPAR Pro Tri"
local CTC_MIN, CTC_MAX, CTC_FN, CTC_NEUTRAL = 2000, 11000, 1, 6500
local WARMWHITE = { no = 20, name = "WARMWHITE", r = 100, g = 60, b = 20 }   -- about 3000 K; CTC is not settable from Lua (trial 14:51)

local function ctcPercent(k) return (k - CTC_MIN) / (CTC_MAX - CTC_MIN) * 100 end

local function partSuffix(a) return tostring(a or ""):match("%.(%d+)$") or "0" end

-- ui -> { type, attr, part } for every patched subfixture (built once per run)
local UIMAP = nil
local function uiInfo()
  if UIMAP then return UIMAP end
  UIMAP = {}
  local okC, n = pcall(GetSubfixtureCount)
  if not okC or type(n) ~= "number" then return UIMAP end
  for i = 0, n do
    local okS, sf = pcall(GetSubfixture, i)
    if okS and sf then
      local fx = fixtureOf(sf)
      local t = fx and get(fx, "FIXTURETYPE") or "?"
      local a = addr(sf, false)
      local okU, chans = pcall(GetUIChannels, i)
      if okU and type(chans) == "table" then
        for _, ui in ipairs(chans) do
          local okA, at = pcall(GetAttributeByUIChannel, ui)
          UIMAP[ui] = { type = t, attr = (okA and at) and str(at.name) or nil, part = partSuffix(a), sf = a }
        end
      end
    end
    if i % 200 == 0 then breathe() end
  end
  return UIMAP
end

-- Preset values grouped by type: [type][part][attr] = { abs, cf }
local function presetValues(p)
  local map, out = uiInfo(), {}
  local ok, data = pcall(GetPresetData, p, false, true)
  if not ok or type(data) ~= "table" then return out end
  for k, entry in pairs(data) do
    local ui = (type(entry) == "table" and tonumber(entry.ui_channel_index)) or tonumber(k)
    local info = ui and map[ui]
    if info and info.attr and type(entry) == "table" and type(entry[1]) == "table" then
      out[info.type] = out[info.type] or {}
      out[info.type][info.part] = out[info.type][info.part] or {}
      out[info.type][info.part][info.attr] = { abs = entry[1].absolute, cf = entry[1].channel_function }
    end
  end
  return out
end

local function typeCounts(vals)
  local c = {}
  for t, parts in pairs(vals) do
    local n = 0
    for _, attrs in pairs(parts) do for _ in pairs(attrs) do n = n + 1 end end
    c[t] = n
  end
  return c
end

-- The VDO parts' UI channels by attribute: { ["401.1"] = { ColorRGB_R = ui, ... } }
local function vdoUis(undo)
  local out = {}
  for _, part in ipairs(VDO_PARTS) do
    run("ClearAll", undo); run("Fixture " .. part, undo)
    local okF, idx = pcall(SelectionFirst)
    out[part] = {}
    if okF and idx then
      local okU, chans = pcall(GetUIChannels, idx)
      for _, ui in ipairs((okU and chans) or {}) do
        local okA, a = pcall(GetAttributeByUIChannel, ui)
        if okA and a then out[part][str(a.name)] = ui end
      end
    end
  end
  run("ClearAll", undo)
  return out
end

local function colourPool() return DataPool().PresetPools[4] end

local function presetByNo(no)
  for _, p in ipairs(children(colourPool())) do
    if number(get(p, "No")) == no then return p end
  end
  return nil
end

-- Targets: every Color preset the SlimPAR has RGB in, plus WARMWHITE.
local function vdoTargets()
  local rows = {}
  for _, p in ipairs(children(colourPool())) do
    local no = number(get(p, "No"))
    local vals = presetValues(p)
    local donor = vals[DONOR_TYPE] and (vals[DONOR_TYPE]["0"] or select(2, next(vals[DONOR_TYPE])))
    local row = { no = no, name = str(p.name), h = p, vdoNow = vals[VDO_TYPE], counts = typeCounts(vals) }
    if no ~= WARMWHITE.no and donor and donor.ColorRGB_R and donor.ColorRGB_G and donor.ColorRGB_B then
      row.values = { ColorRGB_R = { abs = donor.ColorRGB_R.abs, cf = 0 }, ColorRGB_G = { abs = donor.ColorRGB_G.abs, cf = 0 },
                     ColorRGB_B = { abs = donor.ColorRGB_B.abs, cf = 0 } }
      rows[#rows + 1] = row
    elseif no ~= WARMWHITE.no then
      warn("Preset 4.%s %s: no %s RGB to copy; skipped", tostring(no), row.name, DONOR_TYPE)
    end
  end
  local ww = presetByNo(WARMWHITE.no)
  if ww and normName(str(ww.name)) ~= WARMWHITE.name then
    warn("Preset 4.%d is %s, not empty or %s: WARMWHITE blocked", WARMWHITE.no, str(ww.name), WARMWHITE.name)
  else
    local vals = ww and presetValues(ww) or {}
    rows[#rows + 1] = { no = WARMWHITE.no, name = WARMWHITE.name, h = ww, new = (ww == nil), vdoNow = vals[VDO_TYPE], counts = typeCounts(vals),
      values = { ColorRGB_R = { abs = WARMWHITE.r, cf = 0 }, ColorRGB_G = { abs = WARMWHITE.g, cf = 0 },
                 ColorRGB_B = { abs = WARMWHITE.b, cf = 0 } } }
  end
  for _, r in ipairs(rows) do
    local same = r.vdoNow ~= nil
    for _, part in ipairs(VDO_PARTS) do
      for attr, v in pairs(r.values) do
        local now = r.vdoNow and r.vdoNow[partSuffix(part)] and r.vdoNow[partSuffix(part)][attr]
        if not now or math.abs((now.abs or -99) - v.abs) > 0.6 or (now.cf or 0) ~= v.cf then same = false end
      end
    end
    r.status = same and "same" or (r.vdoNow and "differs" or "add")
  end
  return rows
end

local function loadVdo(values, uis, undo)
  run("ClearAll", undo)
  local res = {}
  for _, part in ipairs(VDO_PARTS) do
    res[part] = run("Fixture " .. part, undo)
    for attr, v in pairs(values) do
      local ui = uis[part][attr]
      if ui then
        -- Typed At on ColorRGB reads back as 100 - value on every type tried (colourprobe trial 14:44),
        -- and preset data holds the read-back value, so type 100 - target. SetProgPhaserValue is ignored.
        local typed = 100 - v.abs
        local r2 = run(string.format('Attribute "%s" At %.2f', attr, typed), undo)
        if not isOk(r2) then res[part .. " " .. attr] = r2 end
      else
        res[part .. " " .. attr] = "no UI channel"
      end
    end
  end
  return res
end

local function progCheck(values, undo)
  run("Fixture " .. VDO_PARTS[1]:match("^(%d+)"), undo)   -- the parent: progValues reads its parts too
  pcall(coroutine.yield, 0.2)
  local vals = progValues()
  local bad = {}
  for _, part in ipairs(VDO_PARTS) do
    local r = vals[part]
    for attr, v in pairs(values) do
      local ch = r and r.channels and r.channels[attr]
      local st = ch and ch.steps and ch.steps[1]
      if not st or math.abs((st.absolute or -99) - v.abs) > 0.6 or (st.channelFunction or 0) ~= v.cf then
        bad[#bad + 1] = string.format("%s %s = %s/cf %s, want %.2f/cf %d", part, attr, tostring(st and st.absolute),
          tostring(st and st.channelFunction), v.abs, v.cf)
      end
    end
  end
  return bad
end

local function toolVdoColour(apply)
  local rows = vdoTargets()
  report.vdoColour = {}
  local counts = { add = 0, same = 0, differs = 0 }
  for _, r in ipairs(rows) do
    counts[r.status] = counts[r.status] + 1
    local vals = {}
    for attr, v in pairs(r.values) do vals[attr] = string.format("%.2f (cf %d)", v.abs, v.cf) end
    report.vdoColour[#report.vdoColour + 1] = { no = r.no, name = r.name, status = r.status, new = r.new, values = vals, typeChannels = r.counts }
  end
  report.counts = counts
  note("%d presets: %d to add VDO values, %d same, %d differ (left alone)", #rows, counts.add, counts.same, counts.differs)
  -- Programmer trial (nothing stored): load the first target and WARMWHITE, read back.
  local uis = vdoUis()
  report.vdoUis = uis
  report.trial = {}
  for _, r in ipairs(rows) do
    if r.status == "add" then
      local res = loadVdo(r.values, uis)
      report.trial[#report.trial + 1] = { preset = r.name, load = res, mismatches = progCheck(r.values) }
    end
  end
  run("ClearAll")
  local trialBad = 0
  for _, t in ipairs(report.trial) do trialBad = trialBad + #t.mismatches end
  if trialBad > 0 then warn("programmer trial: %d values did not read back; apply blocked", trialBad) end
  if not apply or counts.add == 0 or trialBad > 0 then return end

  if not askConfirm("WOT_Tools: vdocolour", string.format(
      "Store VDO values (Beams + Backlights) into %d Color presets%s.\nOther fixture types' values are kept (/Merge). One undo: one Oops reverts it.",
      counts.add, presetByNo(WARMWHITE.no) and "" or ", and create Preset 4.20 WARMWHITE")) then return end
  OPEN_UNDO = CreateUndo("WOT vdocolour " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { stores = 0, failed = 0, log = {} }
  report.applied = applied
  for _, r in ipairs(rows) do
    if r.status == "add" and applied.failed == 0 then
      loadVdo(r.values, uis, undo)
      local bad = progCheck(r.values, undo)
      if #bad > 0 then applied.failed = applied.failed + 1; warn("%s: programmer values wrong (%s); stopped", r.name, bad[1]) break end
      local cmds = r.new and { string.format("Store Preset 4.%d /Global", r.no), string.format('Label Preset 4.%d "%s"', r.no, r.name) }
                         or { string.format("Store Preset 4.%d /Global /Merge", r.no) }
      for _, c in ipairs(cmds) do
        local res = run(c, undo)
        applied.log[#applied.log + 1] = r.name .. ": " .. c .. " -> " .. res
        if not isOk(res) then applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", c, res) break end
      end
      if applied.failed == 0 then applied.stores = applied.stores + 1 end
      run("ClearAll", undo)
      breathe()
    end
  end
  run("ClearAll", undo)
  -- Read back: VDO values at target, other types' channel counts unchanged.
  local mism = {}
  for _, r in ipairs(rows) do
    if r.status == "add" then
      local p = r.h or presetByNo(r.no)
      local vals = p and presetValues(p) or {}
      local rb = { name = r.name, label = p and str(p.name) or nil, mode = p and get(p, "PresetMode") or nil }
      for t, n in pairs(r.counts) do
        local now = typeCounts(vals)[t]
        if now ~= n then mism[#mism + 1] = string.format("%s: %s channels %s -> %s", r.name, t, tostring(n), tostring(now)) end
      end
      for _, part in ipairs(VDO_PARTS) do
        for attr, v in pairs(r.values) do
          local now = vals[VDO_TYPE] and vals[VDO_TYPE][partSuffix(part)] and vals[VDO_TYPE][partSuffix(part)][attr]
          if not now or math.abs((now.abs or -99) - v.abs) > 0.6 or (now.cf or 0) ~= v.cf then
            mism[#mism + 1] = string.format("%s: VDO %s %s = %s, want %.2f", r.name, part, attr, tostring(now and now.abs), v.abs)
          end
        end
      end
      if r.new and normName(rb.label or "") ~= r.name then mism[#mism + 1] = r.name .. ": label reads " .. tostring(rb.label) end
      report.vdoColour[#report.vdoColour + 1] = { readBack = rb }
    end
  end
  applied.mismatches = mism
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d presets stored, %d failed, %d read-back mismatches", applied.stores, applied.failed, #mism)
end

------------------------------------------------------------------------------
-- tool: colourlines. Colour per role (rules colour_by_role): append a recipe line
-- <role group> + <colour preset> to each planned cue part (GENERATED colourlines block).
-- `colourlines probe`: after Confirm, under one undo, append one line to the first part, try the
-- Selection/Preset command forms with the existing AMBER preset, read back, delete the line again.
------------------------------------------------------------------------------
-- BEGIN GENERATED: colourlines (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_170956.json --write)
-- Per cue part: the role group that gets a colour line (appended last) and the colour preset.
local COLOUR_LINES = {
  { role = "BLINDER", sequence = "BLINDER DIM", no = 5108, cue = 1, part = 1, group = "BLINDER LIN", groupNo = 11, presetPool = 4, presetName = "WARMWHITE" },
}
-- END GENERATED: colourlines

local COLOUR_FORMS = { selection = "assign", preset = "assign" }   -- colourlines probe 2026-12-03 14:58: Assign ... At <line> reads back; Set Property does not
local CUR_UNDO = nil
-- Forms tried in order; the first that reads back wins (probe). f(a, ln, num1, num2) returns the result text.
local SELECTION_FORMS = {
  { name = "set unquoted", f = function(a, ln, g) return run(string.format('Set %s Property "Selection" Group %d', a, g), CUR_UNDO) end },
  { name = "assign", f = function(a, ln, g) return run(string.format('Assign Group %d At %s', g, a), CUR_UNDO) end },
  { name = "lua set", f = function(a, ln, g) local ok, e = pcall(function() ln:Set("Selection", "Group " .. g) end); return ok and "OK" or tostring(e) end },
}
local PRESET_FORMS = {
  { name = "set unquoted", f = function(a, ln, pool, no) return run(string.format('Set %s Property "Preset" Preset %d.%d', a, pool, no), CUR_UNDO) end },
  { name = "assign", f = function(a, ln, pool, no) return run(string.format('Assign Preset %d.%d At %s', pool, no, a), CUR_UNDO) end },
  { name = "lua set", f = function(a, ln, pool, no) local ok, e = pcall(function() ln:Set("Preset", string.format("Preset %d.%d", pool, no)) end); return ok and "OK" or tostring(e) end },
}

local function refNum(h, prop)
  local ok, v = pcall(function() return h:Get(prop) end)
  if not ok or v == nil then return nil end
  if type(v) ~= "userdata" then return tostring(v) end
  local okA, a = pcall(ToAddr, v, false)
  return okA and a or nil
end

local function cuePart(t)
  local no, seq = sequenceNo(t.sequence)
  if not seq or no ~= t.no then return nil, string.format("sequence %s, expected %d", tostring(no), t.no) end
  for _, c in ipairs(children(seq)) do
    local n = number(get(c, "No"))
    if class(c) == "Cue" and n and math.abs(n - t.cue) < 1e-6 then
      local pt = childByIndex(c, t.part)
      if pt then return pt end
      return nil, "no part " .. tostring(t.part)
    end
  end
  return nil, "no cue " .. tostring(t.cue)
end

local function colourPresetNo(t)
  local pool = DataPool().PresetPools[t.presetPool]
  for _, p in ipairs(children(pool)) do
    if normName(str(p.name)) == t.presetName then return number(get(p, "No")) end
  end
  return nil
end

local function lineAddress(t, pt, ln)
  local partNo = (addr(pt, false) or ""):match("%.(%d+)$")
  local ci = cmdlineIndex(ln)
  if not partNo or not ci then return nil end
  return string.format("Sequence %d Cue %s Part %s.%d", t.no, string.format("%g", t.cue), partNo, ci)
end

local function hasColourLine(pt, t, presetNo)
  for _, ln in ipairs(children(pt)) do
    if refNum(ln, "SELECTION") == ("Group " .. t.groupNo) and presetNo and refNum(ln, "PRESET") == string.format("Preset %d.%d", t.presetPool, presetNo) then
      return true
    end
  end
  return false
end

-- Append a line and set its group and preset; returns the line, its address and a log.
local function addColourLine(t, pt, presetNo, presetName, undo, forms)
  local log = {}
  local okA, ln = pcall(function() return pt:Append("StandardRecipe", undo) end)
  if not okA or not ln then return nil, nil, { "Append failed: " .. tostring(ln) } end
  local a = lineAddress(t, pt, ln)
  log[#log + 1] = "appended " .. tostring(addr(ln, false)) .. " -> " .. tostring(a)
  if not a then return ln, nil, log end
  CUR_UNDO = undo
  local function try(prop, list, want, ...)
    for _, form in ipairs(list) do
      local res = form.f(a, ln, ...)
      local rb = refNum(ln, prop:upper())
      log[#log + 1] = string.format("%s %s -> %s, reads %s", prop, form.name, tostring(res), tostring(rb))
      if rb == want then return form.name end
      if forms then break end
    end
    return nil
  end
  local function pick(list, name) for _, f in ipairs(list) do if f.name == name then return { f } end end return {} end
  local selForms = forms and pick(SELECTION_FORMS, forms.selection) or SELECTION_FORMS
  local preForms = forms and pick(PRESET_FORMS, forms.preset) or PRESET_FORMS
  local fs = try("Selection", selForms, "Group " .. t.groupNo, t.groupNo)
  local fp = try("Preset", preForms, string.format("Preset %d.%d", t.presetPool, presetNo), t.presetPool, presetNo)
  CUR_UNDO = nil
  return ln, a, log, fs, fp
end

local function toolColourLines(mode)
  report.colourLines = {}
  local counts = { add = 0, same = 0, missing = 0 }
  local presetNo = COLOUR_LINES[1] and colourPresetNo(COLOUR_LINES[1]) or nil
  for _, t in ipairs(COLOUR_LINES) do
    local pt, why = cuePart(t)
    local row = { sequence = t.sequence, cue = t.cue, part = t.part, group = t.group, preset = t.presetName }
    if not pt then row.status, row.error = "missing", why
    elseif hasColourLine(pt, t, presetNo) then row.status = "same"
    else row.status = "add"; row.lines = #children(pt) end
    counts[row.status] = counts[row.status] + 1
    row.h = pt
    report.colourLines[#report.colourLines + 1] = row
  end
  report.counts, report.presetNo = counts, presetNo
  note("%d parts: %d to add a line, %d same, %d missing; preset %s %s", #COLOUR_LINES, counts.add, counts.same,
    counts.missing, COLOUR_LINES[1] and COLOUR_LINES[1].presetName or "?", presetNo and ("= 4." .. presetNo) or "not found")
  local clean = {}
  for _, r in ipairs(report.colourLines) do local c = {}; for k, v in pairs(r) do if k ~= "h" then c[k] = v end end; clean[#clean + 1] = c end

  if mode == "probe" then
    local first
    for _, r in ipairs(report.colourLines) do if r.status == "add" then first = r break end end
    if not first then report.colourLines = clean; return end
    local t
    for _, x in ipairs(COLOUR_LINES) do if x.sequence == first.sequence and x.cue == first.cue and x.part == first.part then t = x end end
    if not askConfirm("WOT_Tools: colourlines probe", string.format(
        "Probe on %s cue %g: append one recipe line (%s + AMBER), read it back, delete it again. One undo.", t.sequence, t.cue, t.group)) then
      report.colourLines = clean; return end
    OPEN_UNDO = CreateUndo("WOT colourlines probe")
    local undo = OPEN_UNDO
    local pt = first.h
    local before = {}
    for _, ln in ipairs(children(pt)) do before[#before + 1] = str(ln.name) end
    local ln, a, log, fs, fp = addColourLine(t, pt, 17, "AMBER", undo)
    local probe = { before = before, address = a, log = log, selectionForm = fs, presetForm = fp }
    if ln then
      probe.lineName = str(ln.name)
      probe.cooked = get(ln, "FAILEDCOOKEDPART")
      probe.class = class(ln)
      local okI, idx = pcall(function() return ln:Index() end)
      probe.index = okI and idx or nil
      local okD, err = pcall(function() pt:Delete(idx, undo) end)
      probe.deleted = okD and "ok" or tostring(err)
    end
    probe.after = {}
    for _, l2 in ipairs(children(pt)) do probe.after[#probe.after + 1] = str(l2.name) end
    probe.restored = (#probe.after == #before)
    for i = 1, #before do if probe.after[i] ~= before[i] then probe.restored = false end end
    if not probe.restored then warn("probe: the part does not read as before; one Oops reverts the probe") end
    report.probe = probe
    pcall(CloseUndo, undo)
    OPEN_UNDO = nil
    report.colourLines = clean
    return
  end
  report.colourLines = clean
  if mode ~= "apply" or counts.add == 0 then return end
  if not presetNo then warn("preset %s not found: apply blocked (run vdocolour apply first)", COLOUR_LINES[1].presetName) return end
  if not (COLOUR_FORMS and COLOUR_FORMS.selection and COLOUR_FORMS.preset) then warn("no verified command forms: run colourlines probe first") return end
  if not askConfirm("WOT_Tools: colourlines", string.format(
      "Append a %s line to %d cue parts (the part's own blinder group). One undo: one Oops reverts it.", COLOUR_LINES[1].presetName, counts.add)) then return end
  OPEN_UNDO = CreateUndo("WOT colourlines " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { lines = 0, failed = 0, log = {}, failedCook = {} }
  report.applied = applied
  for i, r in ipairs(report.colourLines) do
    if r.status == "add" and applied.failed == 0 then
      local t = COLOUR_LINES[i]
      local pt = cuePart(t)
      local ln, a, log, fs, fp = addColourLine(t, pt, presetNo, t.presetName, undo, COLOUR_FORMS)
      for _, l in ipairs(log) do applied.log[#applied.log + 1] = l end
      if ln and fs and fp then
        applied.lines = applied.lines + 1
        local f = get(ln, "FAILEDCOOKEDPART")
        if f and f ~= "None" and f ~= "" then applied.failedCook[#applied.failedCook + 1] = string.format("%s cue %g: %s", t.sequence, t.cue, f) end
      else
        applied.failed = applied.failed + 1; warn("%s cue %g: line not set; stopped", t.sequence, t.cue)
      end
      breathe()
    end
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d lines, %d failed, %d failed cooks", applied.lines, applied.failed, #applied.failedCook)
end

------------------------------------------------------------------------------
-- tool: macros (read only). Every macro line's command, in every data pool.
------------------------------------------------------------------------------
local function toolMacros()
  report.macros = {}
  local okD, pools = pcall(function() return children(ShowData().DataPools) end)
  for _, dp in ipairs((okD and pools) or {}) do
    local okM, macros = pcall(function() return children(dp.Macros) end)
    for _, m in ipairs((okM and macros) or {}) do
      local rec = { dataPool = str(dp.name), no = get(m, "No"), name = str(m.name), lines = {} }
      for _, ml in ipairs(children(m)) do
        rec.lines[#rec.lines + 1] = { command = get(ml, "Command"), wait = get(ml, "Wait"), enabled = get(ml, "Enabled") }
      end
      report.macros[#report.macros + 1] = rec
    end
    breathe()
  end
  note("%d macros read", #report.macros)
end

------------------------------------------------------------------------------
-- tool: newbumps [apply]. New step bumps from the rules (new_bumps): a copy of an existing
-- bump sequence at a free pool number, renamed, the cues past the new count deleted (or copies of
-- the last cue added), then each step line set to its target (one row per cue). Random bumps
-- (v0.21.0) light two columns per cue with a second line appended to the part. One undo; a dry
-- run only reports.
------------------------------------------------------------------------------
-- BEGIN GENERATED: newbumps (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261205_163450.json.gz --write)
-- New bumps: copy of `from` (fromNo) at Sequence no, renamed, cues in `delete` deleted, then per step
-- line (cue, part Index, line Index, name as copied) the MAtricks targets.
local NEW_BUMPS = {
  { name = "BLIND G3", no = 5121, from = "BLIND G4#2", fromNo = 5119, delete = { 4 }, add = {  }, lines = {
      { cue = 1, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 1 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 2, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 2 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 3, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 3 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
  } },
  { name = "COL STR G3", no = 5087, from = "COL STR G4", fromNo = 5085, delete = { 4 }, add = {  }, lines = {
      { cue = 1, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 1 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 2, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 2 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 3, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 3 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
  } },
  { name = "BLIND L/R", no = 5122, from = "BLIND G4#2", fromNo = 5119, delete = { 3, 4 }, add = {  }, lines = {
      { cue = 1, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 47, group = "BLINDER LEFT", toName = "[47 'BLINDER LEFT'/11 '100']" } },
      { cue = 2, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 48, group = "BLINDER RIGHT", toName = "[48 'BLINDER RIGHT'/11 '100']" } },
  } },
  { name = "COL STR L/R", no = 5088, from = "COL STR G4", fromNo = 5085, delete = { 3, 4 }, add = {  }, lines = {
      { cue = 1, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 43, group = "PLATE LEFT", toName = "[43 'PLATE LEFT'/11 '100']" } },
      { cue = 2, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 44, group = "PLATE RIGHT", toName = "[44 'PLATE RIGHT'/11 '100']" } },
  } },
  { name = "COL STR RND6", no = 5123, from = "COL STR G4", fromNo = 5085, delete = {  }, add = { { from = 4, to = 5 }, { from = 4, to = 6 } }, lines = {
      { cue = 1, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 1 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 1, part = 1, line = 2, name = "[7 'PLATE LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 10 } }, append = { groupNo = 7, group = "PLATE LIN", presetPool = 1, presetNo = 11 } },
      { cue = 2, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 4 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 2, part = 1, line = 2, name = "[7 'PLATE LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 7 } }, append = { groupNo = 7, group = "PLATE LIN", presetPool = 1, presetNo = 11 } },
      { cue = 3, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 2 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 3, part = 1, line = 2, name = "[7 'PLATE LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 12 } }, append = { groupNo = 7, group = "PLATE LIN", presetPool = 1, presetNo = 11 } },
      { cue = 4, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 6 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 4, part = 1, line = 2, name = "[7 'PLATE LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 9 } }, append = { groupNo = 7, group = "PLATE LIN", presetPool = 1, presetNo = 11 } },
      { cue = 5, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 3 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 5, part = 1, line = 2, name = "[7 'PLATE LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 11 } }, append = { groupNo = 7, group = "PLATE LIN", presetPool = 1, presetNo = 11 } },
      { cue = 6, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 5 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 6, part = 1, line = 2, name = "[7 'PLATE LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 8 } }, append = { groupNo = 7, group = "PLATE LIN", presetPool = 1, presetNo = 11 } },
  } },
  { name = "COL STR RND12", no = 5124, from = "COL STR G4", fromNo = 5085, delete = {  }, add = { { from = 4, to = 5 }, { from = 4, to = 6 }, { from = 4, to = 7 }, { from = 4, to = 8 }, { from = 4, to = 9 }, { from = 4, to = 10 }, { from = 4, to = 11 }, { from = 4, to = 12 } }, lines = {
      { cue = 1, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 12 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 2, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 8 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 3, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 5 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 4, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 10 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 5, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 4 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 6, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 1 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 7, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 11 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 8, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 7 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 9, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 2 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 10, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 9 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 11, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 6 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
      { cue = 12, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 3 } }, assign = { groupNo = 7, group = "PLATE LIN", toName = "[7 'PLATE LIN'/11 '100']" } },
  } },
  { name = "BLIND RND6", no = 5125, from = "BLIND G4#2", fromNo = 5119, delete = {  }, add = { { from = 4, to = 5 }, { from = 4, to = 6 } }, lines = {
      { cue = 1, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 2 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 1, part = 1, line = 3, name = "[11 'BLINDER LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 10 } }, append = { groupNo = 11, group = "BLINDER LIN", presetPool = 1, presetNo = 11 } },
      { cue = 2, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 5 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 2, part = 1, line = 3, name = "[11 'BLINDER LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 12 } }, append = { groupNo = 11, group = "BLINDER LIN", presetPool = 1, presetNo = 11 } },
      { cue = 3, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 1 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 3, part = 1, line = 3, name = "[11 'BLINDER LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 7 } }, append = { groupNo = 11, group = "BLINDER LIN", presetPool = 1, presetNo = 11 } },
      { cue = 4, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 3 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 4, part = 1, line = 3, name = "[11 'BLINDER LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 9 } }, append = { groupNo = 11, group = "BLINDER LIN", presetPool = 1, presetNo = 11 } },
      { cue = 5, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 6 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 5, part = 1, line = 3, name = "[11 'BLINDER LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 11 } }, append = { groupNo = 11, group = "BLINDER LIN", presetPool = 1, presetNo = 11 } },
      { cue = 6, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 4 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 6, part = 1, line = 3, name = "[11 'BLINDER LIN'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 8 } }, append = { groupNo = 11, group = "BLINDER LIN", presetPool = 1, presetNo = 11 } },
  } },
  { name = "BLIND RND12", no = 5126, from = "BLIND G4#2", fromNo = 5119, delete = {  }, add = { { from = 4, to = 5 }, { from = 4, to = 6 }, { from = 4, to = 7 }, { from = 4, to = 8 }, { from = 4, to = 9 }, { from = 4, to = 10 }, { from = 4, to = 11 }, { from = 4, to = 12 } }, lines = {
      { cue = 1, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 12 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 2, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 1 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 3, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 7 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 4, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 11 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 5, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 8 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 6, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 3 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 7, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 6 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 8, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 2 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 9, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 5 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 10, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 10 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 11, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 4 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
      { cue = 12, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "XGroup", to = 12 }, { prop = "X", to = 9 } }, assign = { groupNo = 11, group = "BLINDER LIN", toName = "[11 'BLINDER LIN'/11 '100']" } },
  } },
}
-- END GENERATED: newbumps

local function seqByNo(no)
  for _, s in ipairs(children(DataPool().Sequences)) do
    if number(get(s, "No")) == no then return s end
  end
  return nil
end

local function newBumpTargets(b)
  local out = {}
  for _, l in ipairs(b.lines) do
    out[#out + 1] = { rule = "newbumps", sequence = b.name, no = b.no, cue = l.cue, part = l.part, line = l.line, name = l.name, sets = l.sets, assign = l.assign, append = l.append }
  end
  return out
end

-- Per step line: status of every set (same / change), read from the line.
local function checkNewBumpLines(b, rec)
  rec.lines = {}
  local same, missing = 0, 0
  for _, t in ipairs(newBumpTargets(b)) do
    local ln, address, why = recipeLine(t)
    local lr = { cue = t.cue, line = t.name, address = address, error = why, sets = {} }
    if not ln then missing = missing + 1
    else
      local ok = true
      if t.assign then
        lr.group = normName(str(ln.name))
        if lr.group ~= normName(t.assign.toName) then ok = false end
      end
      for _, st in ipairs(t.sets) do
        local now = get(ln, st.prop:upper())
        lr.sets[#lr.sets + 1] = { prop = st.prop, now = now, to = st.to }
        if not sameValue(now, st.to) then ok = false end
      end
      lr.atTarget = ok
      if ok then same = same + 1 end
      local f = get(ln, "FAILEDCOOKEDPART")
      if f and f ~= "None" and f ~= "" then lr.failedCook = f end
    end
    rec.lines[#rec.lines + 1] = lr
  end
  return same, missing
end

-- A further step line of a random bump: appended to the cue part (it must hold line-1 lines, so a
-- rerun never adds a second copy), then group and preset by Assign (verified form, colourlines);
-- returns the line and its address, or nil and why. Its MAtricks are set by the caller.
function XT.nbAppend(t, undo, applied)
  local pt, why = cuePart(t)
  if not pt then return nil, nil, why end
  local n = #children(pt)
  if n ~= t.line - 1 then return nil, nil, string.format("part has %d lines, expected %d", n, t.line - 1) end
  local ln, a, log, fs, fp = addColourLine({ no = t.no, cue = t.cue, groupNo = t.append.groupNo, presetPool = t.append.presetPool },
    pt, t.append.presetNo, "", undo, COLOUR_FORMS)
  for _, x in ipairs(log or {}) do applied.log[#applied.log + 1] = x end
  if not ln or not a then return nil, nil, "append failed" end
  applied.appended = (applied.appended or 0) + 1
  if fs ~= "assign" or fp ~= "assign" then return nil, a, "appended line: group or preset did not read back" end
  return ln, a
end

local function toolNewBumps(apply)
  report.newBumps = {}
  local todo = {}
  for _, b in ipairs(NEW_BUMPS) do
    local rec = { name = b.name, no = b.no, from = b.from, fromNo = b.fromNo }
    report.newBumps[#report.newBumps + 1] = rec
    local src, dst = seqByNo(b.fromNo), seqByNo(b.no)
    if not src or normName(str(src.name)) ~= normName(b.from) then
      rec.status = "source missing"
      warn("%s: Sequence %d is not %s; skipped", b.name, b.fromNo, b.from)
    elseif dst and normName(str(dst.name)) ~= normName(b.name) then
      rec.status = "occupied"
      warn("%s: Sequence %d is already %s; skipped", b.name, b.no, normName(str(dst.name)))
    elseif dst then
      local same, missing = checkNewBumpLines(b, rec)
      rec.status = (same == #b.lines) and "same" or "differs"
      if rec.status == "differs" then warn("%s exists but %d of %d step lines are off target (%d missing)", b.name, #b.lines - same, #b.lines, missing) end
    else
      rec.status = "add"
      rec.commands = { string.format("Copy Sequence %d At Sequence %d /NoConfirmation", b.fromNo, b.no),
                       string.format('Label Sequence %d "%s"', b.no, b.name) }
      for _, c in ipairs(b.delete) do
        rec.commands[#rec.commands + 1] = string.format("Delete Sequence %d Cue %g /NoConfirmation", b.no, c)
      end
      -- Cues past the source's last: copies of it (verified form, bumps apply 2026-12-03).
      for _, a in ipairs(b.add or {}) do
        rec.commands[#rec.commands + 1] = string.format("Copy Sequence %d Cue %g At Sequence %d Cue %g /NoConfirmation", b.no, a.from, b.no, a.to)
      end
      local nAppend = 0
      for _, l in ipairs(b.lines) do if l.append then nAppend = nAppend + 1 end end
      if nAppend > 0 then rec.appendLines = nAppend end
      todo[#todo + 1] = { b = b, rec = rec }
    end
    note("%s (Sequence %d): %s", b.name, b.no, rec.status)
  end
  if not apply or #todo == 0 then return end
  local names = {}
  for _, x in ipairs(todo) do names[#names + 1] = string.format("%s (Sequence %d, from %s)", x.b.name, x.b.no, x.b.from) end
  if not askConfirm("WOT_Tools: newbumps", "Create:\n" .. table.concat(names, "\n") .. "\nOne undo: one Oops reverts it.") then return end
  OPEN_UNDO = CreateUndo("WOT newbumps " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { commands = 0, sets = 0, failed = 0, log = {} }
  report.applied = applied
  for _, x in ipairs(todo) do
    for _, cmd in ipairs(x.rec.commands) do
      if applied.failed == 0 then
        local res = run(cmd, undo)
        applied.log[#applied.log + 1] = cmd .. " -> " .. res
        if isOk(res) then applied.commands = applied.commands + 1
        else applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", cmd, res) end
      end
    end
    if applied.failed == 0 then
      for _, t in ipairs(newBumpTargets(x.b)) do
        local ln, address, why
        if t.append then ln, address, why = XT.nbAppend(t, undo, applied)
        else ln, address, why = recipeLine(t) end
        if not ln or not address then applied.failed = applied.failed + 1; warn("%s cue %g: %s; stopped", t.sequence, t.cue, tostring(why)); break end
        if t.assign then
          local cmd = string.format("Assign Group %d At %s", t.assign.groupNo, address)
          local res = run(cmd, undo)
          applied.log[#applied.log + 1] = cmd .. " -> " .. res
          if isOk(res) then applied.assigns = (applied.assigns or 0) + 1
          else applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", cmd, res); break end
        end
        for _, st in ipairs(t.sets) do
          local cmd = string.format('Set %s Property "%s" "%s"', address, st.prop, tostring(st.to))
          local res = run(cmd, undo)
          applied.log[#applied.log + 1] = cmd .. " -> " .. res
          if isOk(res) then applied.sets = applied.sets + 1
          else applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", cmd, res); break end
        end
        if applied.failed > 0 then break end
      end
    end
    breathe()
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  -- Read back: the new sequences, their cues, every step line at target.
  local off = 0
  for _, x in ipairs(todo) do
    local s = seqByNo(x.b.no)
    x.rec.readBack = { name = s and str(s.name) or nil, cues = {} }
    if s then
      for _, c in ipairs(children(s)) do
        if class(c) == "Cue" then x.rec.readBack.cues[#x.rec.readBack.cues + 1] = string.format("%s '%s'", tostring(get(c, "No")), str(c.name)) end
      end
      local same = checkNewBumpLines(x.b, x.rec)
      if same ~= #x.b.lines then off = off + 1; warn("read-back: %s has %d of %d step lines at target", x.b.name, same, #x.b.lines) end
    else
      off = off + 1; warn("read-back: Sequence %d not found", x.b.no)
    end
  end
  applied.offTarget = off
  local src = {}
  for _, x in ipairs(todo) do
    local s = seqByNo(x.b.fromNo)
    src[#src + 1] = string.format("%s: %s", x.b.from, s and normName(str(s.name)) or "missing")
  end
  applied.sources = src
  note("applied: %d commands, %d property sets, %d failed, %d new bumps off target", applied.commands, applied.sets, applied.failed, off)
end

------------------------------------------------------------------------------
-- tool: stuntgroups [apply]. Removes cue 8 "GROUP = 8" from WASH STUNT PT GROUPS (added
-- 2026-12-03 15:28, v0.11.0). Martin: Groups 8 on 8 washes puts every wash in its own group,
-- the same as no Group, so the cue adds nothing. Only a cue that still is the one we added
-- (name and command) is deleted; Delete under one undo, read back.
------------------------------------------------------------------------------
local STUNT_CUE = { sequence = "WASH STUNT PT GROUPS", no = 5164, cue = 8, name = "GROUP = 8",
                    command = 'Set DataPool "STUNT" MAtricks "WASH STUNT PT" Property XGROUP 8' }

local function cueByNo(seq, c)
  for _, h in ipairs(children(seq)) do
    local n = number(get(h, "No"))
    if class(h) == "Cue" and n and math.abs(n - c) < 1e-6 then return h end
  end
  return nil
end

local function cueCommand(cue)
  for _, pt in ipairs(children(cue)) do
    local c = get(pt, "COMMAND")
    if c and c ~= "" then return c end
  end
  return nil
end

local function cueList(seq)
  local out = {}
  for _, h in ipairs(children(seq)) do
    if class(h) == "Cue" then out[#out + 1] = string.format("%s '%s'", tostring(get(h, "No")), str(h.name)) end
  end
  return out
end

local function toolStuntGroups(apply)
  local t = STUNT_CUE
  local no, seq = sequenceNo(t.sequence)
  local r = { sequence = t.sequence, no = no }
  report.stuntGroups = r
  if not seq or no ~= t.no then warn("sequence %s is %s, expected %d", t.sequence, tostring(no), t.no); return end
  r.cuesBefore = cueList(seq)
  local cue = cueByNo(seq, t.cue)
  if not cue then r.status = "absent"; note("cue %d: absent (nothing to remove)", t.cue); return end
  r.existing = { name = str(cue.name), command = cueCommand(cue) }
  if normName(str(cue.name)) ~= t.name or r.existing.command ~= t.command then
    r.status = "differs"
    warn("cue %d is '%s' (%s), not the cue we added; left alone", t.cue, str(cue.name), tostring(r.existing.command))
    return
  end
  r.status = "remove"
  r.command = string.format("Delete Sequence %d Cue %d /NoConfirmation", t.no, t.cue)
  note("cue %d '%s' to remove: %s", t.cue, t.name, r.command)
  if not apply then return end
  if not askConfirm("WOT_Tools: stuntgroups", string.format("Remove cue %d '%s' from %s (Groups 8 = no Group on 8 washes).\nOne undo: one Oops brings it back.", t.cue, t.name, t.sequence)) then return end
  OPEN_UNDO = CreateUndo("WOT stuntgroups remove " .. tostring(VENUE))
  local res = run(r.command, OPEN_UNDO)
  r.result = res
  pcall(CloseUndo, OPEN_UNDO)
  OPEN_UNDO = nil
  r.cuesAfter = cueList(seq)
  r.ok = isOk(res) and cueByNo(seq, t.cue) == nil and #r.cuesAfter == #r.cuesBefore - 1
  if not r.ok then warn("remove: %s -> %s; cue %d %s", r.command, tostring(res), t.cue, cueByNo(seq, t.cue) and "still there" or "gone") end
  note("applied: %s -> %s, read back %s", r.command, tostring(res), r.ok and "OK (cue gone, nothing else)" or "differs")
end

------------------------------------------------------------------------------
-- tool: washform [probe | apply]. Wash PT FORM buttons (STUNT data pool): a Go+ cycle button per row on
-- WASH STUNT PT BLOCKS / WINGS / GROUPS (5162-5164, cues 0-6 set XBLOCK/XWINGS/XGROUP 0-6) and direct
-- buttons 0-6 (STUNT-BUTTONS WASH_PT_<ROW>_<n>, $STUNTGO ... Cue n) on layouts 9, 18 and 19. On 8 washes
-- 3, 5 and 6 give uneven or repeated steps (show-check.md). Martin 2026-12-05, option 1: buttons 0-4
-- become 0, 1, 2, 4, 8, so no button command changes:
--   sequences: cue 3 = copy of cue 4 (value 4); cue 4 = copy of the new cue 3 with name, part name
--     (Label) and part command (Lua Set on the part the copy made, removed again by the same undo, as
--     stuntgroups v0.11.0) for 8; cues 5, 6 and the empty cue 7 deleted.
--   layouts: element text of the _3 buttons "4", of the _4 buttons "8"; the _5 and _6 buttons hidden
--     (VisibilityElement). Address form from `washform probe` (undo, restored, read back).
-- A sequence or element is only changed when it is exactly as in the base show. One undo; read back.
------------------------------------------------------------------------------
XT.WASH_FORM = {
  { sequence = "WASH STUNT PT BLOCKS", no = 5162, prop = "XBLOCK", label = "BLOCKS", button = "WASH_PT_BLOCKS_" },
  { sequence = "WASH STUNT PT WINGS",  no = 5163, prop = "XWINGS", label = "WINGS",  button = "WASH_PT_WINGS_" },
  { sequence = "WASH STUNT PT GROUPS", no = 5164, prop = "XGROUP", label = "GROUP",  button = "WASH_PT_GROUPS_" },
}
XT.WF_VALUE = { 1, 2, 4, 8 }                 -- cue n -> value after the change
XT.WF_LAYOUTS = { 9, 18, 19 }                -- in data pool STUNT
XT.WF_ADDR = 'DataPool "STUNT" Layout %d.%d'
XT.WF_TEXT = { [3] = "4", [4] = "8" }        -- direct button n -> new text
XT.WF_HIDE = { 5, 6 }
XT.WF_EXPECT = { [9] = 12, [18] = 9, [19] = 12 }   -- _3.._6 per row; layout 18 has no _5 buttons (structure 163400)

function XT.wfCmd(t, v) return string.format('Set DataPool "STUNT" MAtricks "WASH STUNT PT" Property %s %d', t.prop, v) end

function XT.wfCue(cue)
  local parts = children(cue)
  local pt = parts[1]
  return { name = normName(str(cue.name)), parts = #parts, part = pt and normName(str(pt.name)) or nil,
           partNo = pt and get(pt, "PART") or nil, command = pt and get(pt, "COMMAND") or nil,
           lines = pt and #children(pt) or 0, pt = pt }
end

-- Does cue c of t hold value v (name, part name, command, one part, no lines)? Returns ok, why.
function XT.wfCueIs(t, seq, c, v)
  local h = cueByNo(seq, c)
  if not h then return false, string.format("cue %d missing", c) end
  local q = XT.wfCue(h)
  local want = string.format("%s = %d", t.label, v)
  if q.name == want and q.part == want and q.parts == 1 and q.lines == 0 and q.command == XT.wfCmd(t, v) then return true end
  return false, string.format("cue %d is '%s' / part '%s' (%d parts, %d lines, %s), expected value %d", c, q.name,
    tostring(q.part), q.parts, q.lines, tostring(q.command), v)
end

-- "base" (as in the base show), "target" (done), or "differs" with the reasons.
function XT.wfState(t, seq)
  local base, target, why = true, true, {}
  for c = 1, 6 do
    local ok, w = XT.wfCueIs(t, seq, c, c)
    if not ok then base = false; why[#why + 1] = "base: " .. w end
  end
  local c7 = cueByNo(seq, 7)
  if c7 then
    local q = XT.wfCue(c7)
    if q.parts ~= 1 or q.lines ~= 0 or (q.command and q.command ~= "") then base = false; why[#why + 1] = "base: cue 7 is not empty" end
  end
  for c, v in ipairs(XT.WF_VALUE) do
    local ok, w = XT.wfCueIs(t, seq, c, v)
    if not ok then target = false; why[#why + 1] = "target: " .. w end
  end
  for _, c in ipairs({ 5, 6, 7 }) do
    if cueByNo(seq, c) then target = false; why[#why + 1] = string.format("target: cue %d still there", c) end
  end
  if target then return "target", {}, false end
  if base then return "base", {}, c7 ~= nil end
  return "differs", why, false
end

function XT.wfStuntPool()
  for _, dp in ipairs(children(ShowData().DataPools)) do
    if normName(str(dp.name)) == "STUNT" then return dp end
  end
  return nil
end

-- The direct-button elements to change: { layout, el, address, n, prop, from, to, now }.
function XT.wfElements()
  local out, problems = {}, {}
  local dp = XT.wfStuntPool()
  if not dp then return out, { "data pool STUNT not found" } end
  local layouts = {}
  for _, l in ipairs(children(dp.Layouts)) do layouts[number(get(l, "No")) or -1] = l end
  for _, lno in ipairs(XT.WF_LAYOUTS) do
    local lay = layouts[lno]
    if not lay then problems[#problems + 1] = string.format("STUNT Layout %d not found", lno) else
      for _, el in ipairs(children(lay)) do
        local nm = normName(str(el.name))
        for _, t in ipairs(XT.WASH_FORM) do
          local n = number(nm:match("^" .. t.button:gsub("_", "%%_") .. "(%d)$"))
          local rec
          if n and XT.WF_TEXT[n] then rec = { prop = "CustomTextText", from = tostring(n), to = XT.WF_TEXT[n] } end
          if n and (n == 5 or n == 6) then rec = { prop = "VisibilityElement", from = "Visible", to = "Hidden" } end
          if rec then
            local ci = cmdlineIndex(el)
            rec.layout, rec.el, rec.n, rec.name = lno, el, n, nm
            rec.address = ci and string.format(XT.WF_ADDR, lno, ci) or nil
            rec.now = get(el, rec.prop:upper())
            rec.status = (rec.now == rec.to) and "target" or ((rec.now == rec.from) and "base" or "differs")
            if not rec.address then rec.status = "differs"; problems[#problems + 1] = nm .. ": no command index" end
            out[#out + 1] = rec
          end
        end
      end
    end
  end
  return out, problems
end

-- Every element of the three layouts: text, visibility and position, to catch a wrong target.
function XT.wfSnap()
  local snap = {}
  local dp = XT.wfStuntPool()
  if not dp then return snap end
  for _, l in ipairs(children(dp.Layouts)) do
    local lno = number(get(l, "No"))
    for _, el in ipairs(children(l)) do
      snap[#snap + 1] = string.format("L%s %s: %s|%s|%s|%s", tostring(lno), tostring(cmdlineIndex(el)), tostring(get(el, "CUSTOMTEXTTEXT")),
        tostring(get(el, "VISIBILITYELEMENT")), tostring(get(el, "POSX")), tostring(get(el, "POSY")))
    end
  end
  return snap
end

function XT.wfSetEl(e, value, undo, log)
  local cmd = string.format('Set %s Property "%s" "%s"', e.address, e.prop, value)
  local res = run(cmd, undo)
  local now = get(e.el, e.prop:upper())
  log[#log + 1] = string.format("%s -> %s, reads %s", cmd, res, tostring(now))
  return isOk(res) and now == value
end

-- Probe: one element (Layout 9, WASH_PT_GROUPS_6): text and visibility set and set back, under one undo.
function XT.wfProbe()
  local els = XT.wfElements()
  local e
  for _, x in ipairs(els) do if x.layout == 9 and x.name == "WASH_PT_GROUPS_6" then e = x end end
  report.washFormProbe = { element = e and e.address or nil }
  if not e then warn("Layout 9 WASH_PT_GROUPS_6 not found") return end
  if not askConfirm("WOT_Tools: washform probe", "Set the text and visibility of STUNT Layout 9 button WASH_PT_GROUPS_6 and set them back.\nOne undo: one Oops reverts it.") then return end
  local before = XT.wfSnap()
  OPEN_UNDO = CreateUndo("WOT washform probe " .. tostring(VENUE))
  local undo, log = OPEN_UNDO, {}
  local t0, v0 = get(e.el, "CUSTOMTEXTTEXT"), get(e.el, "VISIBILITYELEMENT")
  local r = { address = e.address, textBefore = t0, visBefore = v0, log = log }
  report.washFormProbe = r
  e.prop = "CustomTextText"
  r.textSet = XT.wfSetEl(e, "6P", undo, log)
  r.textBack = XT.wfSetEl(e, t0, undo, log)
  e.prop = "VisibilityElement"
  r.visSet = XT.wfSetEl(e, "Hidden", undo, log)
  r.visBack = XT.wfSetEl(e, v0, undo, log)
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  local after = XT.wfSnap()
  r.elements, r.changedElsewhere = #before, minus(after, before)
  note("probe %s: text set %s / back %s, visibility set %s / back %s, %d of %d elements differ after",
    e.address, tostring(r.textSet), tostring(r.textBack), tostring(r.visSet), tostring(r.visBack), #r.changedElsewhere, #before)
end

function XT.toolWashForm(mode)
  if mode == "probe" then return XT.wfProbe() end
  local apply = (mode == "apply")
  report.dryRun = not apply
  report.washForm = { sequences = {}, elements = {} }
  local todo, blocked = {}, false
  for _, t in ipairs(XT.WASH_FORM) do
    local no, seq = sequenceNo(t.sequence)
    local r = { sequence = t.sequence, no = t.no }
    report.washForm.sequences[#report.washForm.sequences + 1] = r
    if not seq or no ~= t.no then
      r.status = "missing"; blocked = true; warn("%s is Sequence %s, expected %d", t.sequence, tostring(no), t.no)
    else
      r.cuesBefore = cueList(seq)
      local st, why, c7 = XT.wfState(t, seq)
      r.status, r.problems = st, why
      if st == "differs" then blocked = true; warn("%s: %s", t.sequence, table.concat(why, "; ")) end
      if st == "base" then
        local p3 = tostring(XT.wfCue(cueByNo(seq, 3)).partNo or 0)
        local function L(c, v) return { string.format('Label Sequence %d Cue %d "%s = %d"', t.no, c, t.label, v),
                                         string.format('Label Sequence %d Cue %d Part %s "%s = %d"', t.no, c, p3, t.label, v) } end
        local a, b = L(3, 4), L(4, 8)
        r.commands = {
          string.format("Delete Sequence %d Cue 3 /NoConfirmation", t.no),
          string.format("Copy Sequence %d Cue 4 At Sequence %d Cue 3 /NoConfirmation", t.no, t.no),
          a[1], a[2],
          string.format("Delete Sequence %d Cue 4 /NoConfirmation", t.no),
          string.format("Copy Sequence %d Cue 3 At Sequence %d Cue 4 /NoConfirmation", t.no, t.no),
          b[1], b[2],
          "LUA cue 4 part Command = " .. XT.wfCmd(t, 8),
          string.format("Delete Sequence %d Cue 5 /NoConfirmation", t.no),
          string.format("Delete Sequence %d Cue 6 /NoConfirmation", t.no),
        }
        if c7 then r.commands[#r.commands + 1] = string.format("Delete Sequence %d Cue 7 /NoConfirmation", t.no) end
        todo[#todo + 1] = { t = t, seq = seq, r = r }
      end
    end
    note("%s (Sequence %d): %s", t.sequence, t.no, tostring(r.status))
  end
  local els, probs = XT.wfElements()
  for _, pr in ipairs(probs) do blocked = true; warn("%s", pr) end
  local ecount = { base = 0, target = 0, differs = 0 }
  for _, e in ipairs(els) do
    ecount[e.status] = ecount[e.status] + 1
    report.washForm.elements[#report.washForm.elements + 1] = { layout = e.layout, name = e.name, address = e.address,
      prop = e.prop, now = e.now, to = e.to, status = e.status }
    if e.status == "differs" then blocked = true; warn("Layout %d %s: %s is %s, expected %s or %s", e.layout, e.name, e.prop, tostring(e.now), e.from, e.to) end
  end
  report.washForm.elementCounts = ecount
  local perLayout = {}
  for _, e in ipairs(els) do perLayout[e.layout] = (perLayout[e.layout] or 0) + 1 end
  for lno, want in pairs(XT.WF_EXPECT) do
    if (perLayout[lno] or 0) ~= want then blocked = true; warn("Layout %d: %d button elements found, expected %d", lno, perLayout[lno] or 0, want) end
  end
  note("%d button elements: %d to change, %d done, %d differ%s", #els, ecount.base, ecount.target, ecount.differs, blocked and "; BLOCKED" or "")
  if not apply or (#todo == 0 and ecount.base == 0) then return end
  if blocked then warn("blocked: not applying") return end
  if not askConfirm("WOT_Tools: washform", string.format(
      "Wash PT FORM buttons 0-4 become 0, 1, 2, 4, 8 (%d sequences: cue 3 = 4, cue 4 = 8, cues 5-7 deleted;\n" ..
      "%d buttons: '3' -> '4', '4' -> '8', 5 and 6 hidden).\nOne undo: one Oops reverts it.", #todo, ecount.base)) then return end
  OPEN_UNDO = CreateUndo("WOT washform " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { commands = 0, failed = 0, log = {} }
  report.applied = applied
  local snapBefore = XT.wfSnap()
  for _, x in ipairs(todo) do
    for _, cmd in ipairs(x.r.commands) do
      if applied.failed > 0 then break end
      if cmd:sub(1, 4) == "LUA " then
        local new = cueByNo(x.seq, 4)
        local q = new and XT.wfCue(new)
        local want = XT.wfCmd(x.t, 8)
        local okS, e = false, "cue 4 not found as one part"
        if q and q.pt and q.parts == 1 then okS, e = pcall(function() q.pt:Set("Command", want) end) end
        local now = q and q.pt and get(q.pt, "COMMAND") or nil
        applied.log[#applied.log + 1] = string.format("%s cue 4: Lua part:Set(\"Command\") -> %s, reads %s", x.t.sequence, okS and "OK" or tostring(e), tostring(now))
        if okS and now == want then applied.commands = applied.commands + 1
        else applied.failed = applied.failed + 1; warn("%s: cue 4 command reads %s; stopped, Oops once", x.t.sequence, tostring(now)) end
      else
        local res = run(cmd, undo)
        applied.log[#applied.log + 1] = cmd .. " -> " .. res
        if isOk(res) then applied.commands = applied.commands + 1
        else applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped, Oops once", cmd, res) end
      end
    end
    breathe()
  end
  for _, e in ipairs(els) do
    if applied.failed == 0 and e.status == "base" then
      if XT.wfSetEl(e, e.to, undo, applied.log) then applied.commands = applied.commands + 1
      else applied.failed = applied.failed + 1; warn("Layout %d %s: %s did not read back %s; stopped, Oops once", e.layout, e.name, e.prop, e.to) end
      breathe()
    end
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  -- Read back: sequences at target, elements at target, no other layout element changed.
  local off = 0
  for _, x in ipairs(todo) do
    x.r.cuesAfter = cueList(x.seq)
    local st, why = XT.wfState(x.t, x.seq)
    x.r.readBack, x.r.readBackProblems = st, why
    if st ~= "target" then off = off + 1; warn("read-back %s: %s", x.t.sequence, table.concat(why, "; ")) end
  end
  local els2 = XT.wfElements()
  local touched = {}
  for _, e in ipairs(els2) do
    if e.status ~= "target" then off = off + 1; warn("read-back Layout %d %s: %s is %s", e.layout, e.name, e.prop, tostring(e.now)) end
    touched[#touched + 1] = e.address
  end
  local other = {}
  local isTouched = {}
  for _, a in ipairs(touched) do isTouched[(a:gsub('^DataPool "STUNT" Layout ', "L"):gsub("%.", " "))] = true end
  for _, k in ipairs(minus(XT.wfSnap(), snapBefore)) do
    if not isTouched[k:match("^(L%d+ %d+):")] then other[#other + 1] = k end
  end
  applied.otherElementsChanged = other
  if #other > 0 then off = off + 1; warn("%d other layout elements changed: %s", #other, table.concat(other, "; ")) end
  applied.offTarget = off
  note("applied: %d commands, %d failed, %d off target, %d other elements changed", applied.commands, applied.failed, off, #other)
end

------------------------------------------------------------------------------
-- tool: structure (read only: no Cmd, no selection). Discovery for the whole-show review: what the
-- inventory doesn't read. Every pool of every data pool (class, count, names), pages with their
-- executors, timecode shows (events and what they name), plugins and their components, macros,
-- the master pool (speed masters), ShowData's own pools (appearances, ...) and the patch's fixture
-- types. For groups, presets, sequences, MAtricks, macros, appearances and fixture types it counts
-- the objects that reference each one (GetReferences), to find unused objects.
------------------------------------------------------------------------------
-- The structure and xyz tools live in one table: main() hit Lua's 200-local limit (v0.14.0 failed to load).
XT.STRUCT_DEEP = { pages = true, timecodes = true, plugins = true, macros = true, layouts = true,
                      timers = true, quickeys = true, worlds = true, filters = true, configurations = true }
XT.STRUCT_REFS = { groups = true, sequences = true, matricks = true, macros = true, presetpools = true,
                      appearances = true, fixturetypes = true, plugins = true, worlds = true, filters = true }
XT.STRUCT_CAP = 20000

function XT.refInfo(h)
  local okR, refs = pcall(function() return h:GetReferences() end)   -- Object API: a method
  if not okR or type(refs) ~= "table" then return { error = tostring(refs) } end
  local out = { count = #refs, first = {} }
  for i, r in ipairs(refs) do
    if i > 6 then break end
    out.first[#out.first + 1] = addr(r, true) or (class(r) .. " " .. tostring(str(r.name)))
  end
  return out
end

function XT.structWalk(h, depth, maxDepth, budget)
  local rec = { class = class(h), name = str(h.name), no = get(h, "No"), props = allProps(h) }
  budget.n = budget.n + 1
  breathe()
  local kids = children(h)
  rec.childCount = #kids
  if depth < maxDepth and budget.n < XT.STRUCT_CAP then
    rec.children = {}
    for _, c in ipairs(kids) do
      if budget.n >= XT.STRUCT_CAP then rec.truncated = true; break end
      rec.children[#rec.children + 1] = XT.structWalk(c, depth + 1, maxDepth, budget)
    end
  end
  return rec
end

function XT.structPool(pool, key, budget)
  local rec = { class = class(pool), name = str(pool.name), objects = {} }
  local kids = children(pool)
  rec.count = #kids
  local deep, refs = XT.STRUCT_DEEP[key], XT.STRUCT_REFS[key]
  for _, o in ipairs(kids) do
    local orec
    if deep then
      orec = XT.structWalk(o, 0, (key == "timecodes") and 8 or 3, budget)
    else
      orec = { class = class(o), name = str(o.name), no = get(o, "No"), childCount = #children(o) }
      if key == "presetpools" then
        orec.presets = {}
        for _, p in ipairs(children(o)) do
          local pr = { name = str(p.name), no = get(p, "No"), mode = get(p, "PresetMode"), refs = XT.refInfo(p) }
          orec.presets[#orec.presets + 1] = pr
          breathe()
        end
      end
    end
    if refs then orec.refs = XT.refInfo(o) end
    rec.objects[#rec.objects + 1] = orec
    breathe()
  end
  return rec
end

function XT.toolStructure()
  local budget = { n = 0 }
  local t0 = os.time()
  report.structure = { dataPools = {}, showData = {}, masters = {}, patch = {} }
  local S = report.structure
  -- every data pool: each child pool
  for _, dp in ipairs(children(ShowData().DataPools)) do
    local dprec = { name = str(dp.name), pools = {} }
    for _, pool in ipairs(children(dp)) do
      local key = tostring(str(pool.name) or class(pool)):lower():gsub("%s", "")
      local okP, prec = pcall(XT.structPool, pool, key, budget)
      if okP then dprec.pools[#dprec.pools + 1] = prec
      else dprec.pools[#dprec.pools + 1] = { name = str(pool.name), error = tostring(prec) }; warn("pool %s/%s: %s", tostring(dprec.name), tostring(str(pool.name)), tostring(prec)) end
    end
    S.dataPools[#S.dataPools + 1] = dprec
    note("data pool %s: %d pools", tostring(dprec.name), #dprec.pools)
  end
  -- ShowData's own children (appearances, user profiles, ...): name, class, count; appearances in full
  for _, c in ipairs(children(ShowData())) do
    local key = tostring(str(c.name) or class(c)):lower():gsub("%s", "")
    if key ~= "datapools" then
      local rec = { name = str(c.name), class = class(c), count = #children(c) }
      if key == "appearances" then
        local okP, prec = pcall(XT.structPool, c, key, budget)
        rec.pool = okP and prec or { error = tostring(prec) }
      end
      S.showData[#S.showData + 1] = rec
    end
  end
  -- masters (speed, playback, grand, ...)
  local okM, mp = pcall(MasterPool)
  if okM and mp then S.masters = XT.structWalk(mp, 0, 3, budget) else warn("MasterPool: %s", tostring(mp)) end
  -- patch: children, fixture types with their reference count
  local okPa, patch = pcall(Patch)
  if okPa and patch then
    for _, c in ipairs(children(patch)) do
      local key = tostring(str(c.name) or class(c)):lower():gsub("%s", "")
      local rec = { name = str(c.name), class = class(c), count = #children(c) }
      if key == "fixturetypes" then
        local okP, prec = pcall(XT.structPool, c, key, budget)
        rec.pool = okP and prec or { error = tostring(prec) }
      end
      S.patch[#S.patch + 1] = rec
    end
  else warn("Patch: %s", tostring(patch)) end
  S.objectsWalked, S.seconds = budget.n, os.time() - t0
  if budget.n >= XT.STRUCT_CAP then warn("walk capped at %d objects", XT.STRUCT_CAP) end
  note("structure: %d objects walked in %d s", budget.n, S.seconds)
end

------------------------------------------------------------------------------
-- xyz: read only (no Cmd, no selection). Discovery for the XYZ/MArker pilot (improvements B7):
-- the Viper fixture type and its DMX modes (the XYZ cell), MArker types, IDTypes, XYZ/MArker
-- attributes, the spots' patch properties, and the pilot preset's values.
------------------------------------------------------------------------------
XT.XYZ_TYPE_MATCH = "MAC Viper Profile"
XT.XYZ_FIDS = { 201, 202, 203, 204, 205, 206 }
XT.XYZ_PRESET = { pool = 2, name = "SATELITT SENTER" }

function XT.findPreset(poolNo, name)
  local okP, pool = pcall(function() return DataPool().PresetPools[poolNo] end)
  if not okP or not pool then return nil, nil end
  for _, pr in ipairs(children(pool)) do
    if normName(str(pr.name)) == normName(name) then return pr, pool end
  end
  return nil, pool
end

function XT.toolXyz()
  local X = { fixtureTypes = {}, idTypes = {}, attributes = {}, fixtures = {}, preset = {}, freePositionPresets = {} }
  report.xyz = X
  local okPa, patch = pcall(Patch)
  if not okPa or not patch then warn("Patch: %s", tostring(patch)); return end
  for _, c in ipairs(children(patch)) do
    local key = tostring(str(c.name) or class(c)):lower():gsub("%s", "")
    if key == "fixturetypes" then
      for _, ft in ipairs(children(c)) do
        local nm = tostring(str(ft.name))
        if nm:find(XT.XYZ_TYPE_MATCH, 1, true) or nm:lower():find("marker", 1, true) then
          local e = { name = nm, addr = addr(ft, true), addrPlain = addr(ft, false), cmdIndex = cmdlineIndex(ft),
                      props = propTable(ft, 60), children = {} }
          for _, sub in ipairs(children(ft)) do
            local se = { class = class(sub), name = str(sub.name), count = #children(sub) }
            if tostring(se.name):lower():find("mode", 1, true) then
              se.modes = {}
              for _, m in ipairs(children(sub)) do
                se.modes[#se.modes + 1] = { name = str(m.name), class = class(m), addr = addr(m, true), addrPlain = addr(m, false),
                                            cmdIndex = cmdlineIndex(m), props = propTable(m, 60) }
              end
            end
            e.children[#e.children + 1] = se
          end
          X.fixtureTypes[#X.fixtureTypes + 1] = e
        end
      end
      X.fixtureTypeCount = #children(c)
    elseif key == "idtypes" then
      for _, it in ipairs(children(c)) do
        X.idTypes[#X.idTypes + 1] = { name = str(it.name), class = class(it), addr = addr(it, true), count = #children(it), props = allProps(it) }
      end
    elseif key == "attributedefinitions" then
      for _, sub in ipairs(children(c)) do
        for _, a in ipairs(children(sub)) do
          local nm = tostring(str(a.name))
          local low = nm:lower()
          if low:find("xyz", 1, true) or low:find("marker", 1, true) or low:find("distance", 1, true)
             or low == "pan" or low == "tilt" then
            X.attributes[#X.attributes + 1] = { list = str(sub.name), name = nm, props = allProps(a) }
          end
        end
      end
    end
  end
  -- the spots: every patch property (IDType, CID, mode, position, rotation)
  local map = patchMap()
  for _, fid in ipairs(XT.XYZ_FIDS) do
    local fx = map[fid]
    X.fixtures[#X.fixtures + 1] = fx and { fid = fid, addr = addr(fx, true), props = allProps(fx) } or { fid = fid, missing = true }
  end
  -- the pilot preset: properties, references, values of every type it holds
  local pr, pool = XT.findPreset(XT.XYZ_PRESET.pool, XT.XYZ_PRESET.name)
  if pr then
    local vals = presetValues(pr)
    X.preset = { addr = addr(pr, true), props = allProps(pr), refs = XT.refInfo(pr), typeCounts = typeCounts(vals), values = vals,
                 recipeLines = #children(pr) }
  else
    warn("preset %d %q not found", XT.XYZ_PRESET.pool, XT.XYZ_PRESET.name)
  end
  -- free numbers in the Position pool (1-60), for the pilot presets
  if pool then
    local used = {}
    for _, p2 in ipairs(children(pool)) do
      local n = tonumber(get(p2, "NO") or "") or (function() local ok, i = pcall(function() return p2:Index() end); return ok and i or nil end)()
      if n then used[n] = true end
    end
    for n = 1, 60 do if not used[n] then X.freePositionPresets[#X.freePositionPresets + 1] = n end end
  end
  note("xyz: %d fixture types matched, %d IDTypes, %d attributes, preset %s",
    #X.fixtureTypes, #X.idTypes, #X.attributes, pr and "found" or "missing")
end

------------------------------------------------------------------------------
-- xyz pilot (improvements B7). Dry run: syntax check of the XYZ switch (a no-op Set), the MArker
-- library file, and SATELITT SENTER's values on the Vipers (programmer, then ClearAll).
-- Apply, under one undo (asks first): XYZ on for the Viper mode, MArker type imported, MArker 1
-- added (AddFixtures makes its own undo entry), two NEW presets; SATELITT SENTER is not touched.
------------------------------------------------------------------------------
XT.PILOT = {
  modeAddr = "FixtureType 75.6.2",            -- MAC Viper Profile, DMX mode Extended (xyz run 19:22)
  select = "Fixture 201 Thru 205",            -- the Vipers (206 is the dummy)
  source = 'Preset 2."SATELITT SENTER"',
  xyzPreset = { no = 29, name = "SATELITT SENTER XYZ" },
  markerPreset = { no = 30, name = "SENTER MK1" },
  markerName = "MARKER 1", markerCid = "1",
  markerPos = { PosX = "0.000", PosY = "-3.000", PosZ = "0.800" },   -- deck centre, on the deck top
  libFile = "ma lighting@marker.xml",
  importForms = { 'Import FixtureType Library "ma lighting@marker.xml"', 'Import FixtureType Library "MArker"' },
}

function XT.fixtureTypesPool()
  local okPa, patch = pcall(Patch)
  if not okPa or not patch then return nil end
  for _, c in ipairs(children(patch)) do
    if tostring(str(c.name) or class(c)):lower():gsub("%s", "") == "fixturetypes" then return c end
  end
  return nil
end

function XT.findType(name)
  for _, ft in ipairs(children(XT.fixtureTypesPool())) do
    if tostring(str(ft.name)) == name then return ft end
  end
  return nil
end

function XT.findMode(ft, modeName)
  for _, sub in ipairs(children(ft)) do
    if tostring(str(sub.name)) == "DMXModes" then
      for _, m in ipairs(children(sub)) do if tostring(str(m.name)) == modeName then return m end end
    end
  end
  return nil
end

-- A patched object by name anywhere under the stages (the MArker has no FID).
function XT.findByName(name)
  local okPa, patch = pcall(Patch)
  local found = nil
  local function walk(h, depth)
    if found or depth > 6 then return end
    for _, c in ipairs(children(h)) do
      if tostring(str(c.name)) == name and class(c) == "Fixture" then found = c; return end
      walk(c, depth + 1)
    end
  end
  if okPa and patch then
    for _, c in ipairs(children(patch)) do
      if tostring(str(c.name)) == "Stages" then walk(c, 0) end
    end
  end
  return found
end

-- Every Fixture in the patch whose name, fixture type or IDType mentions "marker" (any case)
function XT.findMarkers()
  local okPa, patch = pcall(Patch)
  local out = {}
  local function walk(h, depth)
    if depth > 9 then return end
    for _, c in ipairs(children(h)) do
      if class(c) == "Fixture" then
        local nm, ft, it = tostring(str(c.name)), tostring(get(c, "FixtureType")), tostring(get(c, "IDType"))
        if (nm .. " " .. ft .. " " .. it):lower():find("marker", 1, true) then
          out[#out + 1] = { h = c, name = nm, fixtureType = ft, idType = it, fid = tostring(get(c, "FID")),
                            cid = tostring(get(c, "CID")), addr = tostring(addr(c, false)) }
        end
      end
      walk(c, depth + 1)
    end
  end
  if okPa and patch then walk(patch, 0) end
  return out
end

-- The pilot's marker: the one named MARKER 1 (any case), else the only marker in the patch
function XT.pilotMarker(R)
  local list = XT.findMarkers()
  R.markerCandidates = {}
  for _, m in ipairs(list) do
    R.markerCandidates[#R.markerCandidates + 1] = { name = m.name, fixtureType = m.fixtureType, idType = m.idType, fid = m.fid, cid = m.cid, addr = m.addr }
  end
  for _, m in ipairs(list) do if m.name:upper() == XT.PILOT.markerName:upper() then return m.h end end
  if #list == 1 then return list[1].h end
  return nil
end

-- Programmer values on the Vipers, per fixture: { [id] = { attr = absolute } }
function XT.vipersNow()
  local vals = progValues()
  local out = {}
  for id, rec in pairs(vals) do
    local a = {}
    for attr, c in pairs(rec.channels or {}) do
      a[attr] = (c.steps[1] and c.steps[1].absolute) or c.absPreset or true
    end
    if next(a) then out[tostring(id)] = a end
  end
  return out
end

function XT.libPaths()
  local okP, base = pcall(GetPath, Enums.PathType.Library)
  local out = {}
  if okP and base then
    out[#out + 1] = base .. "/fixturetypes/" .. XT.PILOT.libFile
    out[#out + 1] = (base:gsub("gma3_library/?$", "gma3_2.5.1/shared/lib_fixture_types/grandma3/")) .. XT.PILOT.libFile
  end
  local res = {}
  for _, path in ipairs(out) do
    local f = io.open(path, "r")
    res[#res + 1] = { path = path, exists = f ~= nil }
    if f then f:close() end
  end
  return res
end

function XT.xyzPilot(apply)
  local P = XT.PILOT
  local R = { steps = {} }
  report.pilot = R
  local function step(name, rec) rec.step = name; R.steps[#R.steps + 1] = rec; note("%s: %s", name, tostring(rec.ok)); return rec end
  local okM, mode = pcall(FromAddr, P.modeAddr)
  if not (okM and mode) then mode = XT.findMode(XT.findType("MAC Viper Profile"), "Extended") end
  R.mode = { addr = P.modeAddr, found = mode ~= nil, toAddr = mode and addr(mode, false) or nil,
             name = mode and str(mode.name) or nil, xyz = mode and get(mode, "XYZ") or nil }
  if not (mode and R.mode.name == "Extended" and R.mode.toAddr == P.modeAddr) then
    warn("mode %s not found, or its address differs (%s)", P.modeAddr, tostring(R.mode.toAddr)); return end
  R.library = XT.libPaths()
  local marker = XT.findType("MArker")
  R.markerTypeInShow = marker ~= nil
  R.markerFixture = XT.pilotMarker(R) and true or false

  -- SATELITT SENTER on the Vipers, as it plays today
  SELECTION_UNDO = SELECTION_UNDO or CreateUndo("WOT xyz pilot (selection)")
  run("ClearAll"); run(P.select); run("At " .. P.source)
  R.sourceValues = XT.vipersNow()
  run("ClearAll")

  if not apply then
    local before = R.mode.xyz
    local cmd = string.format('Set %s Property "XYZ" "%s"', P.modeAddr, tostring(before))
    local u = CreateUndo("WOT xyz syntax check")
    local res = run(cmd, u)
    pcall(CloseUndo, u)
    step("syntax check (no-op)", { command = cmd, result = res, ok = isOk(res) and get(mode, "XYZ") == before })
    R.ready = { xyzOn = before == "Yes", markerType = marker ~= nil, markerFixture = R.markerFixture }
    R.plan = {
      before == "Yes" and "XYZ: on" or "XYZ: OFF, switch it on in the Patch first",
      marker and "MArker type: already in the show" or ("import the MArker type: " .. table.concat(P.importForms, " | then ")),
      R.markerFixture and "MArker 1: already patched" or ("AddFixtures: MArker mode Still, IDType MArker, CID " .. P.markerCid .. ", name " .. P.markerName),
      "Set <MArker 1> PosX/PosY/PosZ " .. P.markerPos.PosX .. "/" .. P.markerPos.PosY .. "/" .. P.markerPos.PosZ,
      P.select .. '; At ' .. P.source .. '; On FeatureGroup "Position"."XYZ"; Store Preset 2.' .. P.xyzPreset.no .. ' "' .. P.xyzPreset.name .. '"',
      P.select .. '; Attribute "XYZ_MArker" At ' .. P.markerCid .. '; Store Preset 2.' .. P.markerPreset.no .. ' "' .. P.markerPreset.name .. '"',
    }
    return
  end

  if not askConfirm("WOT_Tools: xyz pilot",
    "XYZ pilot on the TEST copy only:\nXYZ on for MAC Viper Profile (Extended), MArker type + MArker 1,\nnew Preset 2.29 and 2.30. SATELITT SENTER is not changed.\nOne undo (AddFixtures adds its own: two Oops).") then return end
  OPEN_UNDO = CreateUndo("WOT xyz pilot")
  local undo = OPEN_UNDO

  -- 1. XYZ on
  -- 1. XYZ on. The command line refuses it ('Illegal property', dry run 19:24): the Patch's
  -- Fixture Type editor does it; the apply only checks.
  local r1 = step("xyz on", { before = get(mode, "XYZ") })
  r1.ok = r1.before == "Yes"
  if not r1.ok then warn("XYZ is off for %s: switch it on in the Patch (Fixture Types, Edit, XYZ cell)", P.modeAddr); pcall(CloseUndo, undo); OPEN_UNDO = nil; return end

  -- 2. MArker type
  local r2 = step("marker type", { tries = {} })
  marker = XT.findType("MArker")
  for _, cmd in ipairs(P.importForms) do
    if marker then break end
    local res = run(cmd, undo)
    marker = XT.findType("MArker")
    r2.tries[#r2.tries + 1] = { command = cmd, result = res, found = marker ~= nil }
  end
  r2.ok = marker ~= nil
  if not r2.ok then warn("MArker type not imported; import it in the Patch, then run again"); pcall(CloseUndo, undo); OPEN_UNDO = nil; return end
  r2.addr = addr(marker, false)
  local still = XT.findMode(marker, "Still")
  r2.stillMode = still and addr(still, false) or nil

  -- 3. MArker 1
  local r3 = step("marker fixture", {})
  local mk = XT.pilotMarker(r3)
  if not mk and #r3.markerCandidates > 1 then
    warn("%d markers in the patch, none named %s: rename the one to use", #r3.markerCandidates, P.markerName)
    pcall(CloseUndo, undo); OPEN_UNDO = nil; return
  end
  if not mk then
    if not still then warn("MArker mode Still not found"); pcall(CloseUndo, undo); OPEN_UNDO = nil; return end
    local okA, res = pcall(AddFixtures, { mode = still, amount = 1, undo = "WOT xyz pilot: MArker 1",
                                           idtype = "MArker", cid = P.markerCid, name = P.markerName })
    r3.addFixtures = okA and tostring(res) or ("error: " .. tostring(res))
    mk = XT.pilotMarker(r3)
  else
    r3.existing = true
  end
  r3.ok = mk ~= nil
  if not mk then warn("MArker 1 not added"); pcall(CloseUndo, undo); OPEN_UNDO = nil; return end
  r3.address = objectAddress(mk, "cmdIndex")
  r3.sets = {}
  for _, prop in ipairs({ "PosX", "PosY", "PosZ" }) do
    local cmd = string.format('Set %s Property "%s" "%s"', tostring(r3.address), prop, P.markerPos[prop])
    r3.sets[#r3.sets + 1] = { command = cmd, result = run(cmd, undo) }
  end
  r3.props = allProps(mk)

  -- 4. SATELITT SENTER as XYZ (converted by onPC when XYZ is knocked in)
  local r4 = step("xyz preset", { commands = {} })
  local function go(cmd) local res = run(cmd, undo); r4.commands[#r4.commands + 1] = { command = cmd, result = res }; return res end
  go("ClearAll"); go(P.select); go("At " .. P.source); go('On FeatureGroup "Position"."XYZ"')
  r4.programmer = XT.vipersNow()
  go(string.format("Store Preset 2.%d", P.xyzPreset.no))
  go(string.format('Label Preset 2.%d "%s"', P.xyzPreset.no, P.xyzPreset.name))
  go("ClearAll")

  -- 5. The Vipers aimed at MArker 1
  local r5 = step("marker preset", { commands = {} })
  local function go5(cmd) local res = run(cmd, undo); r5.commands[#r5.commands + 1] = { command = cmd, result = res }; return res end
  go5("ClearAll"); go5(P.select); go5('Attribute "XYZ_MArker" At ' .. P.markerCid)
  r5.programmer = XT.vipersNow()
  go5(string.format("Store Preset 2.%d", P.markerPreset.no))
  go5(string.format('Label Preset 2.%d "%s"', P.markerPreset.no, P.markerPreset.name))
  go5("ClearAll")

  pcall(CloseUndo, undo); OPEN_UNDO = nil

  -- read back
  local pool = DataPool().PresetPools[2]
  R.readBack = {}
  for _, want in ipairs({ P.xyzPreset, P.markerPreset }) do
    local pr = XT.findPreset(2, want.name)
    R.readBack[#R.readBack + 1] = { no = want.no, name = want.name, found = pr ~= nil,
      addr = pr and addr(pr, true) or nil, values = pr and presetValues(pr) or nil }
  end
  local src = XT.findPreset(2, "SATELITT SENTER")
  R.sourceAfter = src and presetValues(src) or nil
  r4.ok = R.readBack[1].found; r5.ok = R.readBack[2].found
  note("xyz pilot: presets %s/%s", tostring(r4.ok), tostring(r5.ok))
end

------------------------------------------------------------------------------
-- tool: handfix. Q2 and Q7 of venues/improvements.md (Martin, 2026-12-04: "All three"):
--   handfix                 dry run of all three: show check, plan, a programmer trial of the
--                           preset values (ClearAll after; nothing stored)
--   handfix execs apply     the 4 new bumps on page 1 executors 204/205/207/208 (Martin's pick),
--                           key/fader/fix copied from their sibling bump (102 or 107)
--   handfix presets apply   SHUTTER FAST for the VDO (values of the Atomic 3K, same DMX layout) and
--                           SEA GREEN for the Mini-B (from the type whose colours match the Mini-B's)
--   handfix macros apply    the 7 FX colour macro lines; a line changes only while it holds the
--                           expected text. The first Set tries two quoting forms and reads back.
-- Each apply: show check (Stavanger: BLIND G3 at 5121, no MArker pilot), Confirm, one undo, read back.
------------------------------------------------------------------------------
XT.HF = {
  page = 1,
  execs = {
    { seq = "BLIND G3", seqNo = 5121, exec = 204, like = 102 },
    { seq = "BLIND L/R", seqNo = 5122, exec = 205, like = 102 },
    { seq = "COL STR G3", seqNo = 5087, exec = 207, like = 107 },
    { seq = "COL STR L/R", seqNo = 5088, exec = 208, like = 107 },
  },
  execProps = { { read = "KEYPRESS", set = "KeyPress" }, { read = "FADER", set = "Fader" }, { read = "FIX", set = "Fix" } },
  presets = {
    { pool = 5, name = "SHUTTER FAST", targetType = "76 VDO Atomic Bold", fid = "401", donorType = "10 Atomic 3K LED" },
    { pool = 4, name = "SEA GREEN", targetType = "74 Mini-B", fid = "101", matchPool = 4 },
  },
  cto = "CTO (1/2)",   -- Martin, 2026-12-04
  ctb = "CTB FULL",
}

function XT.hfCopy(src, band)
  return string.format('Copy DataPool "DEFAULT" Preset 4."%s" At Preset 4."%s" "%s" /Overwrite /NoConfirmation', src, band, band)
end

XT.HF.macros = {
  { no = 5102, name = "FX_LOW_CTO", line = 2, from = "", to = XT.hfCopy(XT.HF.cto, "FX_LOW") },
  { no = 5103, name = "FX_LOW_CTB", line = 2, from = "", to = XT.hfCopy(XT.HF.ctb, "FX_LOW") },
  { no = 5120, name = "FX_HIGH_CTO", line = 2, from = "", to = XT.hfCopy(XT.HF.cto, "FX_HIGH") },
  { no = 5121, name = "FX_HIGH_CTB", line = 2, from = "", to = XT.hfCopy(XT.HF.ctb, "FX_HIGH") },
  { no = 5105, name = "FX_LOW_LAVENDER", line = 2,
    from = 'Copy DataPool "DEFAULT"Preset 4."LAVENDER" At Preset 4."FX_LOW" "FX_LOW" /Overwrite /NoConfirmation', to = XT.hfCopy("LAVENDER", "FX_LOW") },
  { no = 5122, name = "FX_HIGH_AMBER", line = 2,
    from = 'Copy DataPool "DEFAULT"Preset 4."AMBER" At Preset 4."FX_HIGH" "FX_HIGH" /Overwrite /NoConfirmation', to = XT.hfCopy("AMBER", "FX_HIGH") },
  { no = 5116, name = "FX_HIGH_BLUE", line = 2,
    from = 'Copy DataPool "DEFAULT" DataPool "DEFAULT" Preset 4."BLUE" At Preset 4."FX_HIGH" "FX_HIGH" /Overwrite /NoConfirmation', to = XT.hfCopy("BLUE", "FX_HIGH") },
}

-- An empty macro line reads as nil, "" or "None".
function XT.hfCmdText(v)
  if v == nil or v == "None" then return "" end
  return tostring(v)
end

-- Stavanger, not the TEST copy: BLIND G3 at 5121, no MArker fixture, no pilot preset 2.29.
function XT.hfShowCheck()
  local why = {}
  local s = seqByNo(5121)
  if not (s and normName(str(s.name)) == "BLIND G3") then why[#why + 1] = "Sequence 5121 is not BLIND G3" end
  if #XT.findMarkers() > 0 then why[#why + 1] = "a MArker fixture is patched (the XYZ pilot's TEST copy?)" end
  local p29 = XT.findPreset(2, "SATELITT SENTER XYZ")
  if p29 then why[#why + 1] = "Preset 2 SATELITT SENTER XYZ exists (the XYZ pilot's TEST copy?)" end
  report.showCheck = { ok = #why == 0, reasons = why }
  if #why > 0 then warn("show check: %s; applies blocked", table.concat(why, "; ")) end
  return #why == 0
end

------------------------------------------------------------------------------ executors
function XT.hfPage()
  for _, pg in ipairs(children(DataPool().Pages)) do
    if number(get(pg, "No")) == XT.HF.page then return pg end
  end
  return nil
end

function XT.hfExec(page, no)
  for _, e in ipairs(children(page)) do
    if number(get(e, "No")) == no then return e end
  end
  return nil
end

function XT.hfExecRead(e)
  if not e then return { exists = false } end
  local r = { exists = true, object = get(e, "OBJECT"), config = get(e, "EXECUTORCONFIGURATION") }
  for _, p in ipairs(XT.HF.execProps) do r[p.read] = get(e, p.read) end
  return r
end

function XT.hfExecPlan()
  local page = XT.hfPage()
  local rows = {}
  if not page then warn("Page %d not found", XT.HF.page); return rows, nil end
  for _, t in ipairs(XT.HF.execs) do
    local s = seqByNo(t.seqNo)
    local cur = XT.hfExecRead(XT.hfExec(page, t.exec))
    local sib = XT.hfExecRead(XT.hfExec(page, t.like))
    local obj = cur.object
    local free = (not cur.exists) or obj == nil or obj == "" or obj == "None"
    local done = (not free) and tostring(obj):find(tostring(t.seqNo), 1, true) ~= nil and tostring(obj):find(t.seq, 1, true) ~= nil
    local row = { seq = t.seq, seqNo = t.seqNo, exec = t.exec, like = t.like, sequenceFound = s ~= nil and normName(str(s.name)) == t.seq,
                  now = cur, sibling = sib, status = done and "same" or (free and "assign" or "occupied") }
    if not row.sequenceFound then row.status = "blocked"; warn("Sequence %d is not %s", t.seqNo, t.seq) end
    if row.status == "occupied" then warn("Executor %d.%d holds %s: not touched", XT.HF.page, t.exec, tostring(obj)) end
    rows[#rows + 1] = row
  end
  return rows, page
end

function XT.hfExecs(apply)
  local rows, page = XT.hfExecPlan()
  report.execs = rows
  local n = 0
  for _, r in ipairs(rows) do if r.status == "assign" then n = n + 1 end end
  note("executors: %d to assign", n)
  if not apply or n == 0 or not page then return end
  for _, r in ipairs(rows) do if r.status == "occupied" or r.status == "blocked" then warn("executors apply blocked"); return end end
  if not XT.hfShowCheck() then return end
  if not askConfirm("WOT_Tools: handfix execs", string.format(
      "Assign %d new bumps to page %d executors (204, 205, 207, 208), key/fader/fix as their sibling bump.\nOne undo: one Oops reverts it.", n, XT.HF.page)) then return end
  OPEN_UNDO = CreateUndo("WOT handfix execs " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { commands = {}, failed = 0, mismatches = {} }
  report.applied = applied
  for _, r in ipairs(rows) do
    if r.status == "assign" then
      local at = string.format("Page %d.%d", XT.HF.page, r.exec)
      local c = string.format("Assign Sequence %d At %s", r.seqNo, at)
      local res = run(c, undo)
      applied.commands[#applied.commands + 1] = { command = c, result = res }
      if not isOk(res) then applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", c, res); break end
      local after = XT.hfExecRead(XT.hfExec(page, r.exec))
      r.afterAssign = after
      for _, p in ipairs(XT.HF.execProps) do
        local want = r.sibling[p.read]
        if want and want ~= "" and after[p.read] ~= want then
          local c2 = string.format('Set %s Property "%s" "%s"', at, p.set, want)
          local res2 = run(c2, undo)
          applied.commands[#applied.commands + 1] = { command = c2, result = res2 }
          if not isOk(res2) then applied.failed = applied.failed + 1; warn("refused: %s -> %s", c2, res2) end
        end
      end
      local rb = XT.hfExecRead(XT.hfExec(page, r.exec))
      r.readBack = rb
      if not (rb.object and rb.object:find(tostring(r.seqNo), 1, true)) then
        applied.mismatches[#applied.mismatches + 1] = string.format("%s: object reads %s", at, tostring(rb.object))
      end
      for _, p in ipairs(XT.HF.execProps) do
        if r.sibling[p.read] and rb[p.read] ~= r.sibling[p.read] then
          applied.mismatches[#applied.mismatches + 1] = string.format("%s: %s %s, sibling %s", at, p.read, tostring(rb[p.read]), tostring(r.sibling[p.read]))
        end
      end
    end
  end
  pcall(CloseUndo, undo); OPEN_UNDO = nil
  note("executors applied: %d commands, %d failed, %d read-back mismatches", #applied.commands, applied.failed, #applied.mismatches)
end

------------------------------------------------------------------------------ presets
function XT.hfPart(vals, t)
  local parts = vals[t]
  if not parts then return nil, nil end
  if parts["0"] then return "0", parts["0"] end
  return next(parts)
end

-- The type whose values equal the target type's in every Color preset both have values in.
function XT.hfDonor(spec, attrsWanted)
  local pool = DataPool().PresetPools[spec.matchPool]
  local score = {}
  for _, p in ipairs(children(pool)) do
    local vals = presetValues(p)
    local _, tv = XT.hfPart(vals, spec.targetType)
    if tv then
      for t in pairs(vals) do
        if t ~= spec.targetType then
          local _, dv = XT.hfPart(vals, t)
          score[t] = score[t] or { type = t, shared = 0, equal = 0, firstDiff = nil }
          local s = score[t]
          s.shared = s.shared + 1
          local same = true
          for attr, v in pairs(tv) do
            local d = dv and dv[attr]
            if not d or math.abs((d.abs or -99) - (v.abs or -99)) > 0.6 then
              same = false
              if not s.firstDiff then s.firstDiff = string.format("%s %s: %s vs %s", str(p.name), attr, tostring(d and d.abs), tostring(v.abs)) end
            end
          end
          if same then s.equal = s.equal + 1 end
        end
      end
    end
    breathe()
  end
  local list, best = {}, nil
  for _, s in pairs(score) do
    list[#list + 1] = s
    if s.equal == s.shared and s.shared >= 3 and (not best or s.shared > best.shared) then best = s end
  end
  table.sort(list, function(a, b) return a.equal > b.equal end)
  return best and best.type or nil, list
end

-- The fixture spec ("401" or "401.1") that holds attr for the target type.
function XT.hfSpec(spec, part)
  if part == nil or part == "0" then return spec.fid end
  return spec.fid .. "." .. part
end

function XT.hfPresetPlan()
  local rows = {}
  for _, spec in ipairs(XT.HF.presets) do
    local p = XT.findPreset(spec.pool, spec.name)
    local row = { pool = spec.pool, name = spec.name, targetType = spec.targetType, fid = spec.fid, found = p ~= nil, h = p }
    rows[#rows + 1] = row
    if not p then warn("Preset %d %s not found", spec.pool, spec.name); row.status = "blocked"
    else
      row.no = number(get(p, "No"))
      local vals = presetValues(p)
      row.before = vals
      row.counts = typeCounts(vals)
      local donor = spec.donorType
      if not donor then
        -- the donor must match the target's attributes in other presets
        donor, row.donorScores = XT.hfDonor(spec)
      end
      row.donorType = donor
      if vals[spec.targetType] then row.status = "has values"
      elseif not donor or not vals[donor] then row.status = "blocked"; warn("%s: no donor type with values (%s)", spec.name, tostring(donor))
      else
        row.status = "add"
        row.values = {}   -- { spec, attr, abs, cf }
        for part, attrs in pairs(vals[donor]) do
          for attr, v in pairs(attrs) do
            row.values[#row.values + 1] = { part = part, attr = attr, abs = v.abs, cf = v.cf }
          end
        end
        -- target part for each attribute, from the patch's UI channels
        local where = {}
        for _, info in pairs(uiInfo()) do
          if info.type == spec.targetType and info.attr then where[info.attr] = where[info.attr] or info.part end
        end
        for _, v in ipairs(row.values) do
          v.targetPart = where[v.attr]
          if not v.targetPart then row.status = "blocked"; warn("%s: %s has no %s", spec.name, spec.targetType, v.attr) end
        end
      end
    end
  end
  return rows
end

-- Type each value for the target (as typed, or 100 - v where onPC reads it back inverted), read back.
function XT.hfLoad(row, undo, modes)
  run("ClearAll", undo)
  local out = { typed = {}, bad = {} }
  for _, v in ipairs(row.values) do
    local sel = XT.hfSpec({ fid = row.fid }, v.targetPart)
    run("Fixture " .. sel, undo)
    local mode = modes[v.attr] or "plain"
    local typed = (mode == "inverted") and (100 - v.abs) or v.abs
    local res = run(string.format('Attribute "%s" At %.3f', v.attr, typed), undo)
    out.typed[#out.typed + 1] = { fixture = sel, attr = v.attr, typed = typed, mode = mode, result = res }
    run("ClearSelection", undo)
  end
  run("Fixture " .. row.fid, undo)
  pcall(coroutine.yield, 0.2)
  local pv = progValues()
  out.read = {}
  for _, v in ipairs(row.values) do
    local id = XT.hfSpec({ fid = row.fid }, v.targetPart)
    local ch = pv[id] and pv[id].channels and pv[id].channels[v.attr]
    local st = ch and ch.steps and ch.steps[1]
    local got = st and st.absolute
    out.read[v.attr] = { got = got, cf = st and st.channelFunction, want = v.abs, wantCf = v.cf }
    if not got or math.abs(got - v.abs) > 0.6 or (st.channelFunction or 0) ~= (v.cf or 0) then
      out.bad[#out.bad + 1] = { attr = v.attr, got = got, cf = st and st.channelFunction, want = v.abs, wantCf = v.cf }
    end
  end
  return out
end

-- Programmer trial: plain first; an attribute that reads back as 100 - v is typed inverted next time.
function XT.hfTrial(row)
  local modes = {}
  local t1 = XT.hfLoad(row, nil, modes)
  local again = false
  for _, b in ipairs(t1.bad) do
    if b.got and math.abs(b.got - (100 - b.want)) <= 0.6 then modes[b.attr] = "inverted"; again = true end
  end
  local t2 = again and XT.hfLoad(row, nil, modes) or nil
  run("ClearAll")
  local final = t2 or t1
  return { first = t1, second = t2, modes = modes, ok = #final.bad == 0, bad = final.bad }
end

function XT.hfPresets(apply)
  local rows = XT.hfPresetPlan()
  report.presets = {}
  local adds = {}
  for _, r in ipairs(rows) do
    local rec = { pool = r.pool, no = r.no, name = r.name, targetType = r.targetType, status = r.status, donorType = r.donorType,
                  donorScores = r.donorScores, values = r.values, typeChannels = r.counts }
    if r.status == "add" then
      r.trial = XT.hfTrial(r)
      rec.trial = r.trial
      if not r.trial.ok then warn("%s: programmer trial, %d values did not read back; apply blocked", r.name, #r.trial.bad) end
      adds[#adds + 1] = r
    end
    report.presets[#report.presets + 1] = rec
  end
  note("presets: %d to add", #adds)
  if not apply or #adds == 0 then return end
  for _, r in ipairs(rows) do if r.status == "blocked" or (r.trial and not r.trial.ok) then warn("presets apply blocked"); return end end
  if not XT.hfShowCheck() then return end
  local names = {}
  for _, r in ipairs(adds) do names[#names + 1] = string.format("%s (%s)", r.name, r.targetType) end
  if not askConfirm("WOT_Tools: handfix presets", "Store values into " .. table.concat(names, ", ") ..
      ".\nOther fixture types' values are kept (/Global /Merge). One undo: one Oops reverts it.") then return end
  OPEN_UNDO = CreateUndo("WOT handfix presets " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { stores = 0, failed = 0, log = {}, mismatches = {} }
  report.applied = applied
  for _, r in ipairs(adds) do
    local l = XT.hfLoad(r, undo, r.trial.modes)
    if #l.bad > 0 then applied.failed = applied.failed + 1; warn("%s: programmer values wrong; stopped", r.name); break end
    local c = string.format("Store Preset %d.%d /Global /Merge", r.pool, r.no)
    local res = run(c, undo)
    applied.log[#applied.log + 1] = c .. " -> " .. res
    run("ClearAll", undo)
    if not isOk(res) then applied.failed = applied.failed + 1; warn("refused: %s -> %s; stopped", c, res); break end
    applied.stores = applied.stores + 1
    -- read back: target values at want, every other type's values as before
    local after = presetValues(r.h)
    for _, v in ipairs(r.values) do
      local now = after[r.targetType] and after[r.targetType][v.targetPart] and after[r.targetType][v.targetPart][v.attr]
      if not now or math.abs((now.abs or -99) - v.abs) > 0.6 or (now.cf or 0) ~= (v.cf or 0) then
        applied.mismatches[#applied.mismatches + 1] = string.format("%s: %s %s = %s/cf %s, want %.2f/cf %s", r.name, r.targetType, v.attr,
          tostring(now and now.abs), tostring(now and now.cf), v.abs, tostring(v.cf))
      end
    end
    for t, parts in pairs(r.before) do
      for part, attrs in pairs(parts) do
        for attr, v in pairs(attrs) do
          local now = after[t] and after[t][part] and after[t][part][attr]
          if not now or math.abs((now.abs or -99) - (v.abs or -99)) > 0.01 or (now.cf or 0) ~= (v.cf or 0) then
            applied.mismatches[#applied.mismatches + 1] = string.format("%s: %s %s.%s changed (%s -> %s)", r.name, t, part, attr,
              tostring(v.abs), tostring(now and now.abs))
          end
        end
      end
    end
    breathe()
  end
  pcall(CloseUndo, undo); OPEN_UNDO = nil
  note("presets applied: %d stored, %d failed, %d read-back mismatches", applied.stores, applied.failed, #applied.mismatches)
end

------------------------------------------------------------------------------ macros
function XT.hfMacroLine(m)
  for _, pool in ipairs({ DataPool().Macros }) do
    for _, mac in ipairs(children(pool)) do
      if number(get(mac, "No")) == m.no then
        for _, ml in ipairs(children(mac)) do
          if number(get(ml, "No")) == m.line then return mac, ml end
        end
        return mac, nil
      end
    end
  end
  return nil, nil
end

function XT.hfMacroPlan()
  local rows = {}
  for _, m in ipairs(XT.HF.macros) do
    local mac, ml = XT.hfMacroLine(m)
    local now = ml and XT.hfCmdText(get(ml, "Command")) or nil
    local row = { no = m.no, name = m.name, line = m.line, macroName = mac and str(mac.name) or nil, now = now, from = m.from, to = m.to }
    if not mac or normName(str(mac.name)) ~= m.name then row.status = "blocked"; warn("Macro %d is not %s (%s)", m.no, m.name, tostring(row.macroName))
    elseif not ml then row.status = "blocked"; warn("Macro %d %s has no line %d", m.no, m.name, m.line)
    elseif now == m.to then row.status = "same"
    elseif now == m.from then row.status = "set"
    else row.status = "differs"; warn("Macro %d line %d reads %q, not the expected text: left alone", m.no, m.line, now) end
    row.ml = ml
    rows[#rows + 1] = row
  end
  return rows
end

-- The macro text has double quotes, so the outer string needs another form. Tried in order, read back.
XT.HF.forms = {
  function(a, text) return string.format("Set %s Property \"Command\" '%s'", a, text) end,
  function(a, text) return string.format('Set %s Property "Command" "%s"', a, (text:gsub('"', '\\"'))) end,
}

function XT.hfMacros(apply)
  local rows = XT.hfMacroPlan()
  report.macroFix = {}
  local n = 0
  for _, r in ipairs(rows) do
    if r.status == "set" then n = n + 1 end
    report.macroFix[#report.macroFix + 1] = { no = r.no, name = r.name, line = r.line, status = r.status, now = r.now, to = r.to }
  end
  note("macros: %d lines to set", n)
  if not apply or n == 0 then return end
  if not XT.hfShowCheck() then return end
  if not askConfirm("WOT_Tools: handfix macros", string.format(
      "Set line 2 of %d FX colour macros (CTO = %s, CTB = %s; fix 5105, 5122, 5116).\nOne undo: one Oops reverts it.", n, XT.HF.cto, XT.HF.ctb)) then return end
  OPEN_UNDO = CreateUndo("WOT handfix macros " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { commands = {}, failed = 0, form = nil, mismatches = {} }
  report.applied = applied
  for _, r in ipairs(rows) do
    if r.status == "set" then
      local a = string.format("Macro %d.%d", r.no, r.line)
      local forms = applied.form and { XT.HF.forms[applied.form] } or XT.HF.forms
      local done = false
      for i, f in ipairs(forms) do
        local c = f(a, r.to)
        local res = run(c, undo)
        local got = XT.hfCmdText(get(r.ml, "Command"))
        applied.commands[#applied.commands + 1] = { command = c, result = res, readBack = got }
        if got == r.to then done = true; applied.form = applied.form or i; break end
      end
      if not done then
        applied.failed = applied.failed + 1
        warn("Macro %d line %d: no form read back as the target; stopped (Oops reverts any partial text)", r.no, r.line)
        break
      end
    end
  end
  for _, r in ipairs(rows) do
    local got = r.ml and XT.hfCmdText(get(r.ml, "Command"))
    r.readBack = got
    if (r.status == "set" or r.status == "same") and got ~= r.to and applied.failed == 0 then
      applied.mismatches[#applied.mismatches + 1] = string.format("Macro %d: %q", r.no, tostring(got))
    end
  end
  pcall(CloseUndo, undo); OPEN_UNDO = nil
  note("macros applied: %d commands, %d failed, %d read-back mismatches, form %s", #applied.commands, applied.failed, #applied.mismatches, tostring(applied.form))
end

function XT.toolHandfix(args)
  local part, apply = args[2], args[3] == "apply"
  report.dryRun = not apply
  if not apply then XT.hfShowCheck() end
  if part == "execs" or not apply then XT.hfExecs(apply and part == "execs") end
  if part == "presets" or not apply then
    SELECTION_UNDO = SELECTION_UNDO or CreateUndo("WOT handfix (selection only)")
    XT.hfPresets(apply and part == "presets")
  end
  if part == "macros" or not apply then XT.hfMacros(apply and part == "macros") end
  if apply and part ~= "execs" and part ~= "presets" and part ~= "macros" then warn("handfix: say execs, presets or macros before apply") end
end

------------------------------------------------------------------------------
-- tool: offcue [apply]. Blinder bumps release colour only once the dimmer is out (Martin
-- 2026-12-04): on each sequence's OffCue part the Color feature group (PRESET4) gets fade 0 and a
-- delay. BUMP_FADE bumps: a fixed 2 s; timecode bumps: their own OffCue dimmer fade + delay + 0.1 s.
-- Dry run: reads the OffCue parts, the address candidates (ToAddr, CmdlineIndex) and sends each
-- candidate as a no-op Set (current value) on the first numeric target. Apply: one undo; the first
-- set is checked against every cue part of the target sequences, and it stops if anything else moved.
------------------------------------------------------------------------------
XT.OFFCUE = {
  { no = 5110, name = "BLINDER-BUMP", fade = 0, delay = 2 },
  { no = 5118, name = "BLINDER FB", fade = 0, delay = 2 },
  { no = 5119, name = "BLIND G4#2", fade = 0, delay = 2 },
  { no = 5121, name = "BLIND G3", fade = 0, delay = 2 },
  { no = 5122, name = "BLIND L/R", fade = 0, delay = 2 },
  { no = 196, name = "TRUMPET FULL BUMP", fade = 0, delay = 0.1 },     -- OffCue dimmer 0/0
  { no = 582, name = "ALLSANG KLAPP SANG 2 [07]", fade = 0, delay = 0.6 }, -- dimmer 0.5/0
  { no = 628, name = "SNARE 1 [07]", fade = 0, delay = 0.5 },          -- dimmer 0.2/0.2
  { no = 631, name = "SNARE BUMP2 [07]", fade = 0, delay = 0.6 },      -- dimmer 0.5/0
  { no = 635, name = "CLAP 1 [07]", fade = 0, delay = 0.2 },           -- dimmer 0/0.1
}
XT.OC_PROPS = { fade = "Preset4Fade", delay = "Preset4Delay" }

function XT.ocSeq(no)
  for _, s in ipairs(children(DataPool().Sequences)) do
    if number(get(s, "No")) == no then return s end
  end
  return nil
end

function XT.ocPart(seq)
  for _, c in ipairs(children(seq)) do
    if class(c) == "Cue" and str(c.name) == "OffCue" then return c, children(c)[1] end
  end
  return nil, nil
end

-- Every cue part's Preset4 fade/delay in the target sequences, for the unexpected-change check.
function XT.ocSnap()
  local out = {}
  for _, t in ipairs(XT.OFFCUE) do
    local seq = XT.ocSeq(t.no)
    for _, c in ipairs(seq and children(seq) or {}) do
      for _, pt in ipairs(children(c)) do
        out[#out + 1] = { h = pt, name = string.format("%d %s/%s", t.no, str(c.name), str(pt.name)),
          v = tostring(get(pt, "PRESET4FADE")) .. "|" .. tostring(get(pt, "PRESET4DELAY")) .. "|" .. tostring(get(pt, "PRESET1FADE")) .. "|" .. tostring(get(pt, "PRESET1DELAY")) }
      end
    end
  end
  return out
end

function XT.ocCandidates(t, cue, pt)
  local list, seen = {}, {}
  local function add(form, a) if a and not seen[a] then seen[a] = true; list[#list + 1] = { form = form, address = a } end end
  local ta = addr(pt, false)                              -- e.g. Sequence 5118.<cue>.<part>
  if ta then
    local c, p = ta:match("^Sequence %d+%.([^%.]+)%.([^%.]+)$")
    -- "Cue -1" (ToAddr's number for the OffCue) resolves to Cue 1 on the command line: it set cue 1's
    -- Preset4Fade on 196 in the v0.17.0 dry run (2026-12-04 14:19). Never offered again.
    if c and p and not c:match("^%-") then add("toAddr numbers", string.format("Sequence %d Cue %s Part %s", t.no, c, p)) end
  end
  add("cue name", string.format('Sequence %d Cue "OffCue" Part 0', t.no))
  local ci, pi = cmdlineIndex(cue), cmdlineIndex(pt)
  if ci and pi then add("cmdIndex", string.format("Sequence %d.%d.%d", t.no, ci, pi)) end
  return list
end

function XT.toolOffcue(apply)
  report.dryRun = not apply
  report.offcue = {}
  local firstNumeric = nil
  for _, t in ipairs(XT.OFFCUE) do
    local seq = XT.ocSeq(t.no)
    local rec = { no = t.no, name = t.name, target = { fade = t.fade, delay = t.delay } }
    report.offcue[#report.offcue + 1] = rec
    if not seq then rec.error = "no such sequence"; warn("Sequence %d %s: not found", t.no, t.name)
    elseif normName(str(seq.name)) ~= t.name then rec.error = "name " .. str(seq.name); warn("Sequence %d is %s, expected %s: skipped", t.no, str(seq.name), t.name)
    else
      local cue, pt = XT.ocPart(seq)
      if not pt then rec.error = "no OffCue part"; warn("Sequence %d: no OffCue part", t.no) else
        rec.before = { fade = get(pt, "PRESET4FADE"), delay = get(pt, "PRESET4DELAY"), dimFade = get(pt, "PRESET1FADE"), dimDelay = get(pt, "PRESET1DELAY") }
        rec.toAddrCue, rec.toAddrPart, rec.toAddrPartName = addr(cue, false), addr(pt, false), addr(pt, true)
        rec.cmdIndexCue, rec.cmdIndexPart, rec.cueNo = cmdlineIndex(cue), cmdlineIndex(pt), get(cue, "No")
        rec.candidates = XT.ocCandidates(t, cue, pt)
        rec.change = not (number(rec.before.fade) == t.fade and number(rec.before.delay) == t.delay)
        rec.h, rec.cue = pt, cue
        -- The no-op check needs a value only the OffCue part has in its sequence: a wrong target then moves.
        local unique = number(rec.before.fade) ~= nil
        for _, c2 in ipairs(children(seq)) do
          for _, p2 in ipairs(children(c2)) do
            if p2 ~= pt and get(p2, "PRESET4FADE") == rec.before.fade then unique = false end
          end
        end
        if not firstNumeric and unique then firstNumeric = rec end
      end
    end
  end
  -- No-op syntax check: each candidate sets Preset4Fade to its current value on one numeric target.
  report.syntaxChecks = {}
  local form = nil
  if firstNumeric then
    local snap0 = XT.ocSnap()
    local u = CreateUndo("WOT offcue syntax check")
    report.partsBefore = {}
    for _, x in ipairs(snap0) do report.partsBefore[#report.partsBefore + 1] = x.name .. " = " .. x.v end
    for _, c in ipairs(firstNumeric.candidates) do
      if form then break end                -- stop at the first form that passes
      local before = XT.ocSnap()
      local cmd = string.format('Set %s Property "%s" "%s"', c.address, XT.OC_PROPS.fade, (tostring(firstNumeric.before.fade):gsub("^%s+", "")))
      local res = run(cmd, u)
      local moved = {}
      for i, x in ipairs(XT.ocSnap()) do if before[i] and before[i].v ~= x.v then moved[#moved + 1] = x.name .. ": " .. before[i].v .. " -> " .. x.v end end
      report.syntaxChecks[#report.syntaxChecks + 1] = { form = c.form, command = cmd, result = res, moved = moved }
      note("syntax check (%s): %s -> %s%s", c.form, cmd, tostring(res), #moved > 0 and (" MOVED " .. table.concat(moved, ", ")) or "")
      if #moved > 0 then warn("syntax check %s changed another part: oops once in onPC (undo 'WOT offcue syntax check')", c.form); break end
      if isOk(res) then form = c.form end
    end
    pcall(CloseUndo, u)
  end
  report.addressForm = form
  local n = 0
  for _, r in ipairs(report.offcue) do
    if r.change then n = n + 1 end
    if r.before then note("%d %s: colour %s/%s -> %g/%g (dimmer %s/%s)%s", r.no, r.name, tostring(r.before.fade), tostring(r.before.delay),
      r.target.fade, r.target.delay, tostring(r.before.dimFade), tostring(r.before.dimDelay), r.change and "" or ", same") end
  end
  note("%d of %d OffCue parts to change; address form: %s", n, #XT.OFFCUE, tostring(form))
  local function clean() for _, r in ipairs(report.offcue) do r.h, r.cue = nil, nil end end
  if not apply then clean(); return end
  if not form then clean(); warn("not applying: no address form passed the syntax check"); return end
  if n == 0 then clean(); note("nothing to apply"); return end
  if not askConfirm("WOT_Tools: offcue", string.format("Colour release after the dimmer on %d bump sequences (OffCue Color fade 0, delay 2 s or the bump's own time). One undo.", n)) then clean(); return end
  OPEN_UNDO = CreateUndo("WOT offcue " .. tostring(VENUE))
  local undo, sent, failed, first = OPEN_UNDO, 0, 0, true
  local applied = { sets = 0, failed = 0, mismatches = 0 }
  report.applied = applied
  for _, r in ipairs(report.offcue) do
    if r.change and not applied.stopped then
      local a = nil
      for _, c in ipairs(r.candidates) do if c.form == form then a = c.address end end
      local snapA = first and XT.ocSnap() or nil
      r.results = {}
      for _, k in ipairs({ "fade", "delay" }) do
        local cmd = string.format('Set %s Property "%s" "%g"', a, XT.OC_PROPS[k], r.target[k])
        local res = run(cmd, undo)
        r.results[#r.results + 1] = { command = cmd, result = res }
        applied.sets = applied.sets + 1
        if not isOk(res) then applied.failed = applied.failed + 1 end
      end
      r.after = { fade = get(r.h, "PRESET4FADE"), delay = get(r.h, "PRESET4DELAY"), dimFade = get(r.h, "PRESET1FADE"), dimDelay = get(r.h, "PRESET1DELAY") }
      if number(r.after.fade) ~= r.target.fade or math.abs((number(r.after.delay) or -1) - r.target.delay) > 0.001 then
        applied.mismatches = applied.mismatches + 1; warn("%d %s: reads %s/%s after the set", r.no, r.name, tostring(r.after.fade), tostring(r.after.delay))
      end
      if r.after.dimFade ~= r.before.dimFade or r.after.dimDelay ~= r.before.dimDelay then warn("%d %s: dimmer timing changed too: oops", r.no, r.name) end
      if snapA then
        first = false
        local others = {}
        for i, s in ipairs(XT.ocSnap()) do if snapA[i] and snapA[i].v ~= s.v and s.h ~= r.h then others[#others + 1] = s.name end end
        if #others > 0 then applied.stopped = true; warn("first set also changed %s: stopped. Oops once", table.concat(others, ", ")) end
      end
      breathe()
    end
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  clean()
  note("applied: %d sets, %d failed, %d read-back mismatches%s", applied.sets, applied.failed, applied.mismatches, applied.stopped and ", STOPPED" or "")
end

------------------------------------------------------------------------------
-- tool: phasercopy [apply]. Song phaser presets with their own MAtricks (Group 3), used on the
-- washes (Martin 2026-12-04: "copy both"): copy the preset to a free slot for the 8 washes with
-- Group 4 and Measure 4 (washes keep units per step; step-locked shapes Measure x 4/3), then point
-- only the wash line at the copy. Spot and blinder lines keep the original.
-- Apply, one undo: Copy Preset .. At .. /NoConfirmation, Label, Set on the copy's line (the first
-- set is checked: only the copy may change), Assign Preset .. At <sequence line>; all read back.
------------------------------------------------------------------------------
XT.PC = {
  { pool = 24, from = 105, fromName = "FYFAEN CHORUS KLAPP [01]", to = 109, name = "FYFAEN CHORUS KLAPP [01] W8",
    set = { { prop = "XGroup", read = "XGROUP", value = "4" }, { prop = "Measure", read = "MEASURE", value = "4" } },
    seq = 197, seqName = "FYFAEN CHORUS 1 [01]", cue = 1, group = "WASH SYM" },
  { pool = 24, from = 106, fromName = "FYFAEN BLINDER CLAPP", to = 110, name = "FYFAEN BLINDER CLAPP W8",
    set = { { prop = "XGroup", read = "XGROUP", value = "4" }, { prop = "Measure", read = "MEASURE", value = "4" } },
    seq = 211, seqName = "CLAP CHASE FYF[01]", cue = 1, group = "WASH XY" },
}

function XT.pcPreset(pool, no)
  local okP, p = pcall(function() return DataPool().PresetPools[pool] end)
  if not okP or not p then return nil, nil end
  for _, pr in ipairs(children(p)) do
    if number(get(pr, "No")) == no then return pr, p end
  end
  return nil, p
end

function XT.pcLines(pr)
  local out = {}
  for _, ln in ipairs(pr and children(pr) or {}) do out[#out + 1] = ln end
  return out
end

-- The wash line in the sequence: its part's cue = t.cue, selection = t.group, preset = the source.
function XT.pcSeqLine(t, presetNo)
  local seq = XT.ocSeq(t.seq)
  if not seq then return nil, "no sequence" end
  if normName(str(seq.name)) ~= t.seqName then return nil, "sequence is " .. str(seq.name) end
  for _, c in ipairs(children(seq)) do
    if class(c) == "Cue" and number(get(c, "No")) == t.cue then
      for _, pt in ipairs(children(c)) do
        for _, ln in ipairs(children(pt)) do
          local okG, gh = pcall(function() return ln:Get("SELECTION") end)
          local gname = (okG and type(gh) == "userdata") and normName(str(gh.name)) or ""
          if gname == t.group and refNum(ln, "PRESET") == string.format("Preset %d.%d", t.pool, presetNo) then
            local partNo = (addr(pt, false) or ""):match("%.(%d+)$")
            local ci = cmdlineIndex(ln)
            return ln, nil, partNo and ci and string.format("Sequence %d Cue %g Part %s.%d", t.seq, t.cue, partNo, ci) or nil
          end
        end
      end
    end
  end
  return nil, "no line " .. t.group .. " / Preset " .. t.pool .. "." .. presetNo
end

-- Every recipe line in the pool: for the unexpected-change check.
function XT.pcSnap(pool)
  local out = {}
  local _, p = XT.pcPreset(pool, -1)
  for _, pr in ipairs(p and children(p) or {}) do
    for _, ln in ipairs(children(pr)) do
      out[#out + 1] = { h = ln, name = str(pr.name), v = tostring(get(ln, "XGROUP")) .. "|" .. tostring(get(ln, "MEASURE")) .. "|" .. tostring(get(ln, "XWINGS")) }
    end
  end
  return out
end

function XT.toolPhaserCopy(apply)
  report.dryRun = not apply
  report.phaserCopy = {}
  local ok = true
  for _, t in ipairs(XT.PC) do
    local rec = { from = t.from, to = t.to, name = t.name, sequence = t.seqName, group = t.group }
    report.phaserCopy[#report.phaserCopy + 1] = rec
    local src, pool = XT.pcPreset(t.pool, t.from)
    rec.poolName = pool and str(pool.name) or nil
    if not src or normName(str(src.name)) ~= t.fromName then
      ok = false; warn("Preset %d.%d is %s, expected %s", t.pool, t.from, src and str(src.name) or "missing", t.fromName)
    else
      rec.sourceLines = {}
      for _, ln in ipairs(XT.pcLines(src)) do
        rec.sourceLines[#rec.sourceLines + 1] = { addr = addr(ln, false), cmdIndex = cmdlineIndex(ln), xgroup = get(ln, "XGROUP"),
          xwings = get(ln, "XWINGS"), measure = get(ln, "MEASURE"), speed = get(ln, "SPEEDX"), preset = refNum(ln, "PRESET") }
      end
      if #rec.sourceLines ~= 1 then ok = false; warn("Preset %d.%d has %d lines, expected 1", t.pool, t.from, #rec.sourceLines) end
    end
    local dst = XT.pcPreset(t.pool, t.to)
    rec.targetSlot = dst and ("taken by " .. str(dst.name)) or "free"
    if dst and normName(str(dst.name)) ~= t.name then ok = false; warn("Preset %d.%d is taken by %s", t.pool, t.to, str(dst.name)) end
    rec.done = dst ~= nil and normName(str(dst.name)) == t.name
    local ln, err, a = XT.pcSeqLine(t, rec.done and t.to or t.from)
    rec.seqLine = ln and str(ln.name) or err
    rec.seqLineAddress = a
    if not ln then ok = false; warn("%s: %s", t.seqName, tostring(err)) end
    note("%s: Preset %d.%d %s -> %d.%d %s (slot %s); wash line %s at %s", t.seqName, t.pool, t.from, t.fromName, t.pool, t.to, t.name,
      rec.targetSlot, tostring(rec.seqLine), tostring(a))
  end
  if not apply then return end
  if not ok then warn("not applying: see the warnings"); return end
  if not askConfirm("WOT_Tools: phasercopy", "Copy 2 song phaser presets for the 8 washes (Group 4, Measure 4) and point the wash lines at the copies. One undo.") then return end
  OPEN_UNDO = CreateUndo("WOT phasercopy " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { commands = 0, failed = 0, mismatches = 0 }
  report.applied = applied
  local function send(rec, cmd)
    local res = run(cmd, undo)
    rec.commands = rec.commands or {}
    rec.commands[#rec.commands + 1] = { command = cmd, result = res }
    applied.commands = applied.commands + 1
    if not isOk(res) then applied.failed = applied.failed + 1 end
    return isOk(res)
  end
  for i, t in ipairs(XT.PC) do
    local rec = report.phaserCopy[i]
    if applied.failed > 0 or applied.stopped then break end
    local dst = XT.pcPreset(t.pool, t.to)
    if not dst then
      send(rec, string.format("Copy Preset %d.%d At Preset %d.%d /NoConfirmation", t.pool, t.from, t.pool, t.to))
      dst = XT.pcPreset(t.pool, t.to)
      if not dst then applied.failed = applied.failed + 1; warn("Preset %d.%d did not appear after the copy; stopped", t.pool, t.to); break end
      send(rec, string.format('Label Preset %d.%d "%s"', t.pool, t.to, t.name))
    end
    local nl = XT.pcLines(dst)[1]
    if not nl then applied.failed = applied.failed + 1; warn("copy %d.%d has no line; stopped", t.pool, t.to); break end
    local la = addr(nl, false)
    rec.copyLineAddress = la
    for _, s in ipairs(t.set) do
      local before = XT.pcSnap(t.pool)
      send(rec, string.format('Set %s Property "%s" "%s"', la, s.prop, s.value))
      local others = {}
      for k, x in ipairs(XT.pcSnap(t.pool)) do if before[k] and before[k].v ~= x.v and x.h ~= nl then others[#others + 1] = x.name end end
      if #others > 0 then applied.stopped = true; warn("Set on %s also changed %s: stopped. Oops once", la, table.concat(others, ", ")); break end
      if number(get(nl, s.read)) ~= number(s.value) then applied.mismatches = applied.mismatches + 1; warn("%s %s reads %s", la, s.prop, tostring(get(nl, s.read))) end
    end
    if applied.stopped then break end
    rec.copyAfter = { xgroup = get(nl, "XGROUP"), xwings = get(nl, "XWINGS"), measure = get(nl, "MEASURE"), speed = get(nl, "SPEEDX"), name = str(dst.name) }
    local ln, err, a = XT.pcSeqLine(t, t.from)
    if ln and a then
      send(rec, string.format("Assign Preset %d.%d At %s", t.pool, t.to, a))
      rec.seqLineAfter = { preset = refNum(ln, "PRESET"), name = str(ln.name), failedCook = get(ln, "FAILEDCOOKEDPART") }
      if rec.seqLineAfter.preset ~= string.format("Preset %d.%d", t.pool, t.to) then applied.mismatches = applied.mismatches + 1; warn("%s: wash line reads %s", t.seqName, tostring(rec.seqLineAfter.preset)) end
    else
      rec.seqLineAfter = { note = tostring(err) }
    end
    breathe()
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d commands, %d failed, %d read-back mismatches%s", applied.commands, applied.failed, applied.mismatches, applied.stopped and ", STOPPED" or "")
end

------------------------------------------------------------------------------
-- tool: fxform (read only). Martin 2026-12-04: the FX form buttons (STUNT SINE/SNAP/RAMP..., macros
-- `Assign Shape "<s>" At Preset 22.*.* If Tag "STUNT DIM FX"`) don't change the plate FX. Both W-DIM-FX
-- and S-PLATE-DIM-FX use the same SHOW PHASERS presets. Load cue 1 of each into the programmer on
-- its group and dump the Dimmer phaser of the first units, every step field, to compare a wash with
-- a VDO. Programmer and selection only, under the selection undo; ends with ClearAll.
------------------------------------------------------------------------------
XT.FXF = {
  { sequence = "W-DIM-FX", no = 5019, cue = 1, part = 0, group = 20 },
  { sequence = "S-PLATE-DIM-FX", no = 5073, cue = 1, part = 0, group = 26 },
  { sequence = "S-DIM-FX", no = 5037, cue = 1, part = 0, group = 22 },
}

function XT.fxfDump(ph)
  local d = { top = {}, steps = {} }
  for k, v in pairs(ph) do
    if type(v) == "table" then
      local s = {}
      for k2, v2 in pairs(v) do s[tostring(k2)] = type(v2) == "table" and "table" or tostring(v2) end
      d.steps[tostring(k)] = s
    else
      d.top[tostring(k)] = tostring(v)
    end
  end
  return d
end

function XT.toolFxform()
  report.fxform = {}
  for _, t in ipairs(XT.FXF) do
    local rec = { sequence = t.sequence, cue = t.cue, group = t.group, units = {} }
    report.fxform[#report.fxform + 1] = rec
    local seq = XT.ocSeq(t.no)
    rec.sequenceFound = seq and str(seq.name) or nil
    if not seq or normName(str(seq.name)) ~= t.sequence then
      warn("Sequence %d is %s, expected %s", t.no, tostring(rec.sequenceFound), t.sequence)
    else
      run("ClearAll")
      rec.select = run("Group " .. t.group)
      rec.at = run(string.format("At Sequence %d Cue %d Part %d", t.no, t.cue, t.part))
      pcall(coroutine.yield, 0.2)
      local okF, idx = pcall(SelectionFirst)
      local guard, kept = 0, 0
      while okF and idx and guard < 100 and kept < 4 do
        local okS, sel = pcall(GetSubfixture, idx)
        for _, sf in ipairs((okS and sel) and channelOwners(sel, {}, 0) or {}) do
          local okU, chans = pcall(GetUIChannels, sf)
          for _, ui in ipairs((okU and type(chans) == "table") and chans or {}) do
            local okA, a = pcall(GetAttributeByUIChannel, ui)
            local attr = (okA and a) and str(a.name) or ""
            if attr == "Dimmer" then
              local okP, ph = pcall(GetProgPhaser, ui, false)
              if okP and type(ph) == "table" and ((tonumber(ph.mask_active_phaser) or 0) ~= 0 or (tonumber(ph.mask_active_value) or 0) ~= 0) then
                rec.units[#rec.units + 1] = { subfixture = subfixtureId(sf), class = class(sf), ui = ui, phaser = XT.fxfDump(ph) }
                kept = kept + 1
              end
            end
          end
        end
        local okN, nidx = pcall(SelectionNext, idx)
        if not okN then break end
        idx, guard = nidx, guard + 1
      end
      note("%s cue %d on Group %d: %d units with a Dimmer phaser dumped", t.sequence, t.cue, t.group, kept)
    end
    breathe()
  end
  run("ClearAll")
end

------------------------------------------------------------------------------
-- tool: vdomaster [apply]. Rules vdo_master (Martin 2026-12-04, "Yes, build it"): append a line
-- VDO MASTER + Dimmer "100" last in each cue part with a dimmer phaser on a full VDO group, so the
-- VDO's master dimmer stays at full and only the parts run the FX form (fxform read: master x part).
-- Same verified forms as colourlines (Append, Assign Group/Preset At <line>). Apply, one undo: after
-- the first line, load that part on the phaser's group and read the VDO parent: its Dimmer must be
-- static (no phaser) and a part's Dimmer still a phaser, else stop (Oops once).
------------------------------------------------------------------------------
-- BEGIN GENERATED: vdomaster (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261204_144321.json --write)
-- Per cue part: the group that gets a line (appended last) and its preset.
XT.VDO_LINES = {
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 1, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 30, phaserRef = "Preset 22.101", partsGroup = "VDO PARTS SYM", partsGroupNo = 71 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 2, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 30, phaserRef = "Preset 22.102", partsGroup = "VDO PARTS SYM", partsGroupNo = 71 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 3, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 29, phaserRef = "Preset 22.103", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 4, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 29, phaserRef = "Preset 22.104", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 5, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 29, phaserRef = "Preset 22.105", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 6, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 29, phaserRef = "Preset 22.106", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 7, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 30, phaserRef = "Preset 22.107", partsGroup = "VDO PARTS SYM", partsGroupNo = 71 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 8, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 12, phaserRef = "Preset 22.107", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "B-DIM-FX", no = 5109, cue = 9, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 29, phaserRef = "Preset 22.109", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "BLINDER RND", no = 5120, cue = 1, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 11, phaserRef = "GENERATOR", partsGroup = "VDO PARTS LIN", partsGroupNo = 69 },
  { role = "VDO", sequence = "CLAP CHASE FYF[01]", no = 211, cue = 1, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 29, phaserRef = "Preset 24.106", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "KLAPP CHASE FREDAG", no = 255, cue = 1, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 12, phaserRef = "Shape 4", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "PLATE RND", no = 5089, cue = 1, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 7, phaserRef = "GENERATOR", partsGroup = "VDO PARTS LIN", partsGroupNo = 69 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 1, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 26, phaserRef = "Preset 22.101", partsGroup = "VDO PARTS SYM", partsGroupNo = 71 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 2, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 26, phaserRef = "Preset 22.102", partsGroup = "VDO PARTS SYM", partsGroupNo = 71 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 3, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 25, phaserRef = "Preset 22.103", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 4, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 25, phaserRef = "Preset 22.104", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 5, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 25, phaserRef = "Preset 22.105", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 6, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 25, phaserRef = "Preset 22.106", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 7, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 7, phaserRef = "Preset 22.107", partsGroup = "VDO PARTS LIN", partsGroupNo = 69 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 8, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 8, phaserRef = "Preset 22.107", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 9, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 25, phaserRef = "Preset 22.109", partsGroup = "VDO PARTS GRID", partsGroupNo = 70 },
  { role = "VDO", sequence = "S-PLATE-DIM-FX", no = 5073, cue = 10, part = 1, group = "VDO MASTER", groupNo = 68, presetPool = 1, presetName = "100", phaserGroupNo = 26, phaserRef = "Preset 22.109", partsGroup = "VDO PARTS SYM", partsGroupNo = 71 },
}
-- END GENERATED: vdomaster

function XT.vmCheck(t)
  local c = { }
  run("ClearAll")
  c.select = run(string.format('Group %d', t.phaserGroupNo or 26))
  c.at = run(string.format("At Sequence %d Cue %g Part %d", t.no, t.cue, t.part - 1))
  pcall(coroutine.yield, 0.2)
  local vals = progValues()
  local parentPh, partPh = nil, nil
  for id, rec in pairs(vals) do
    local d = rec.channels and rec.channels.Dimmer
    if d and id:match("^4%d%d$") and parentPh == nil then parentPh = (d.maskPhaser or 0) ~= 0 and #d.steps > 1; c.parent = id; c.parentSteps = #d.steps end
    if d and id:match("^4%d%d%.%d$") and partPh == nil then partPh = (d.maskPhaser or 0) ~= 0 and #d.steps > 1; c.part = id; c.partSteps = #d.steps end
  end
  run("ClearAll")
  c.parentPhaser, c.partPhaser = parentPh, partPh
  c.ok = (parentPh == false) and (partPh == true)
  return c
end

XT.VM_PROPS = { "SELECTION", "PRESET", "GENERATOR", "VALUES", "MATRICKS", "XGROUP", "XWINGS", "XBLOCK", "XWIDTH", "XSHUFFLE",
  "XSHIFT", "YGROUP", "YWINGS", "YBLOCK", "YWIDTH", "PHASEFROMX", "PHASETOX", "SPEEDX", "MEASURE", "FADEX", "DELAYX", "PHASEX" }

function XT.vmSnap(ln)
  local o = {}
  for _, k in ipairs(XT.VM_PROPS) do o[k] = tostring(k == "SELECTION" and refNum(ln, k) or get(ln, k)) end
  return o
end

-- The phaser line in the part: on group g, its PRESET = t.phaserRef (or a GENERATOR line).
function XT.vmPhaserLine(pt, t, g)
  for _, ln in ipairs(children(pt)) do
    if refNum(ln, "SELECTION") == ("Group " .. g) then
      local pre = refNum(ln, "PRESET")
      if (t.phaserRef == "GENERATOR" and (pre == nil or pre == "" or pre == "None") and get(ln, "GENERATOR") and get(ln, "GENERATOR") ~= "")
        or pre == t.phaserRef then return ln end
    end
  end
  return nil
end

function XT.toolVdoMaster(apply)
  report.dryRun = not apply
  report.vdoMaster = {}
  local L = XT.VDO_LINES
  local counts = { todo = 0, done = 0, missing = 0 }
  local gs = {}
  for _, gr in ipairs(children(DataPool().Groups)) do gs[number(get(gr, "No")) or -1] = normName(str(gr.name)) end
  local need = { [L[1] and L[1].groupNo or -1] = L[1] and L[1].group }
  for _, t in ipairs(L) do need[t.partsGroupNo] = t.partsGroup end
  report.groups = {}
  local groupsOk = true
  for no, name in pairs(need) do
    report.groups[#report.groups + 1] = string.format("%d %s: %s", no, name, gs[no] == name and "ok" or ("found " .. tostring(gs[no])))
    if gs[no] ~= name then groupsOk = false end
  end
  local presetNo = L[1] and colourPresetNo(L[1]) or nil
  report.presetNo = presetNo
  for _, t in ipairs(L) do
    local pt, why = cuePart(t)
    local row = { sequence = t.sequence, cue = t.cue, part = t.part, from = t.phaserGroupNo, to = t.partsGroupNo, ref = t.phaserRef }
    if not pt then row.status, row.error = "missing", why
    else
      local onOld, onNew = XT.vmPhaserLine(pt, t, t.phaserGroupNo), XT.vmPhaserLine(pt, t, t.partsGroupNo)
      row.master = presetNo and hasColourLine(pt, t, presetNo) or false
      if onNew and row.master then row.status = "done"
      elseif onOld or onNew then row.status = "todo"; row.repoint = onOld ~= nil
      else row.status, row.error = "missing", "no phaser line " .. tostring(t.phaserRef) end
    end
    counts[row.status] = counts[row.status] + 1
    report.vdoMaster[#report.vdoMaster + 1] = row
  end
  report.counts = counts
  note("%d parts: %d to do, %d done, %d missing; groups %s; Dimmer preset 1.%s", #L, counts.todo, counts.done, counts.missing,
    groupsOk and "ok" or "MISSING (groups apply first)", tostring(presetNo))
  if not apply or counts.todo == 0 then return end
  if not groupsOk then warn("groups missing: run groups apply first") return end
  if not presetNo then warn("Dimmer preset %s not found", L[1].presetName) return end
  if counts.missing > 0 then warn("missing parts: not applying") return end
  if not askConfirm("WOT_Tools: vdomaster", string.format(
      "%d VDO FX cue parts: phaser line to the VDO PARTS group (no parent), plus VDO MASTER at Dimmer 100. First part checked in the programmer. One undo.", counts.todo)) then return end
  OPEN_UNDO = CreateUndo("WOT vdomaster " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { parts = 0, commands = 0, failed = 0, mismatches = 0, log = {}, failedCook = {} }
  report.applied = applied
  for i, r in ipairs(report.vdoMaster) do
    if r.status == "todo" and applied.failed == 0 and not applied.stopped then
      local t = L[i]
      local pt = cuePart(t)
      local ln = XT.vmPhaserLine(pt, t, t.phaserGroupNo)
      if ln then
        local a = lineAddress(t, pt, ln)
        local before = XT.vmSnap(ln)
        local cmd = string.format("Assign Group %d At %s", t.partsGroupNo, tostring(a))
        local res = a and run(cmd, undo) or "no address"
        applied.commands = applied.commands + 1
        applied.log[#applied.log + 1] = cmd .. " -> " .. res
        local after = XT.vmSnap(ln)
        r.before, r.after = before, after
        if not isOk(res) or after.SELECTION ~= ("Group " .. t.partsGroupNo) then
          applied.failed = applied.failed + 1; warn("%s cue %g: assign %s -> %s, reads %s; stopped", t.sequence, t.cue, tostring(a), res, after.SELECTION)
        else
          for k, v in pairs(before) do
            if k ~= "SELECTION" and after[k] ~= v then
              applied.mismatches = applied.mismatches + 1
              warn("%s cue %g: %s changed %s -> %s on the Assign; stopped, Oops once", t.sequence, t.cue, k, v, after[k])
              applied.stopped = true
            end
          end
        end
      end
      if applied.failed == 0 and not applied.stopped and not hasColourLine(pt, t, presetNo) then
        local ml, _, log, fs, fp = addColourLine(t, pt, presetNo, t.presetName, undo, COLOUR_FORMS)
        for _, l in ipairs(log) do applied.log[#applied.log + 1] = l end
        applied.commands = applied.commands + 2
        if not (ml and fs and fp) then applied.failed = applied.failed + 1; warn("%s cue %g: master line not set; stopped", t.sequence, t.cue) end
      end
      if applied.failed == 0 and not applied.stopped then
        applied.parts = applied.parts + 1
        for _, l2 in ipairs(children(pt)) do
          local f = get(l2, "FAILEDCOOKEDPART")
          if f and f ~= "None" and f ~= "" then applied.failedCook[#applied.failedCook + 1] = string.format("%s cue %g: %s", t.sequence, t.cue, f) end
        end
        if applied.parts == 1 then
          SELECTION_UNDO = undo
          applied.firstCheck = XT.vmCheck(t)
          if not applied.firstCheck.ok then
            applied.stopped = true
            warn("first part: VDO parent %s Dimmer phaser=%s, part %s phaser=%s; stopped, Oops once", tostring(applied.firstCheck.parent),
              tostring(applied.firstCheck.parentPhaser), tostring(applied.firstCheck.part), tostring(applied.firstCheck.partPhaser))
          end
        end
      end
      breathe()
    end
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  SELECTION_UNDO = nil
  note("applied: %d parts, %d commands, %d failed, %d mismatches, %d failed cooks%s", applied.parts, applied.commands, applied.failed,
    applied.mismatches, #applied.failedCook, applied.stopped and ", STOPPED" or "")
end

------------------------------------------------------------------------------
-- tool: presetprobe (read only). Martin 2026-12-04: "not able to change [colour] in prog by presets,
-- it just says it is referenced". Per selection: ClearAll, select, At Preset 4.<n>, read the
-- programmer's colour channels per subfixture; ends with ClearAll. Selection undo only.
------------------------------------------------------------------------------
XT.PP_SEL = { "Fixture 101", "Fixture 401", "Fixture 401.1", "Fixture 401.2", "Fixture 301", "Fixture 301.2", "Fixture 201" }
XT.PP_PRESETS = { 2, 10 }   -- RED, BLUE

function XT.toolPresetProbe()
  report.presetProbe = {}
  for _, pno in ipairs(XT.PP_PRESETS) do
    for _, sel in ipairs(XT.PP_SEL) do
      local rec = { selection = sel, preset = "4." .. pno, units = {} }
      run("ClearAll")
      rec.select = run(sel)
      rec.at = run("At Preset 4." .. pno)
      pcall(coroutine.yield, 0.15)
      local vals = progValues()
      for id, r in pairs(vals) do
        local ch = {}
        for attr, c in pairs(r.channels or {}) do
          if attr:find("Color") or attr:find("CTC") or attr:find("CTO") or attr:find("CTB") then
            ch[attr] = { abs = c.steps[1] and c.steps[1].absolute, preset = c.absPreset, maskValue = c.maskValue }
          end
        end
        rec.units[id] = { class = r.class, uiChannels = r.uiChannels, colour = ch }
      end
      report.presetProbe[#report.presetProbe + 1] = rec
    end
  end
  run("ClearAll")
  note("%d probes", #report.presetProbe)
end

------------------------------------------------------------------------------
-- tool: atomiccolour [apply]. Martin 2026-12-04: Color presets do nothing on the Atomic plates
-- (presetprobe 15:55: RED/BLUE give 301/301.2 no values; Mini-B, VDO, Viper do). Same as vdocolour
-- (SlimPAR RGB into each Color preset, /Global /Merge, typed 100 - value, programmer trial first),
-- with the Atomic 3K LED [Beam Plate] (.2) as the target type. Also WARMWHITE.
------------------------------------------------------------------------------
function XT.toolAtomicColour(apply)
  local saved = { VDO_PARTS, VDO_TYPE }
  VDO_PARTS, VDO_TYPE = { "301.2" }, "10 Atomic 3K LED"
  UIMAP = nil
  report.target = VDO_TYPE .. " " .. VDO_PARTS[1]
  local ok, err = pcall(toolVdoColour, apply)
  VDO_PARTS, VDO_TYPE = saved[1], saved[2]
  if not ok then error(err, 0) end
end

------------------------------------------------------------------------------
-- tool: colourtable (read only): every Color preset's values per fixture type and part (preset data).
------------------------------------------------------------------------------
function XT.toolColourTable()
  report.colourTable = {}
  for _, p in ipairs(children(colourPool())) do
    local vals = presetValues(p)
    local row = { no = number(get(p, "No")), name = str(p.name), mode = get(p, "PresetMode"), types = {} }
    for t, parts in pairs(vals) do
      row.types[t] = {}
      for part, attrs in pairs(parts) do
        local o = {}
        for a, v in pairs(attrs) do o[a] = v.abs and math.floor(v.abs * 10 + 0.5) / 10 or v.abs end
        row.types[t][part] = o
      end
    end
    report.colourTable[#report.colourTable + 1] = row
  end
  note("%d presets", #report.colourTable)
end

------------------------------------------------------------------------------
-- tool: minibcolour [apply]. Martin 2026-12-04 ("the clay paky washes"): colourtable 15:57 shows the
-- Mini-B values in the Color presets are leftovers of the Spiider (BLUE = R9 G100 B61 W8, CYAN and
-- LAVENDER alike, SEA GREEN missing). Same as vdocolour (SlimPAR RGB, typed 100 - value, programmer
-- trial, /Global /Merge, read-back of every type) for the Mini-B (101), W 0 except WHITE (W 100).
-- WARMWHITE is left out (blinder only). Every preset whose Mini-B RGBW is off is rewritten.
------------------------------------------------------------------------------
function XT.toolMiniBColour(apply)
  local saved = { VDO_PARTS, VDO_TYPE, vdoTargets }
  VDO_PARTS, VDO_TYPE = { "101" }, "74 Mini-B"
  UIMAP = nil
  report.target = VDO_TYPE .. " " .. VDO_PARTS[1]
  local orig = saved[3]
  vdoTargets = function()
    local out = {}
    for _, r in ipairs(orig()) do
      if r.no ~= WARMWHITE.no then
        r.values.ColorRGB_W = { abs = (normName(r.name) == "WHITE") and 100 or 0, cf = 0 }
        local now = r.vdoNow and r.vdoNow["0"]
        local same = now ~= nil
        for attr, v in pairs(r.values) do
          local n = now and now[attr]
          if not n or math.abs((n.abs or -99) - v.abs) > 0.6 then same = false end
        end
        r.status = same and "same" or "add"
        out[#out + 1] = r
      end
    end
    return out
  end
  local ok, err = pcall(toolVdoColour, apply)
  VDO_PARTS, VDO_TYPE, vdoTargets = saved[1], saved[2], saved[3]
  if not ok then error(err, 0) end
end

------------------------------------------------------------------------------
-- tool: dmxprobe (read only, programmer): Mini-B 101 at 1.106 (17 ch). DMX before, with Preset 4.2
-- RED and 4.10 BLUE in the programmer, and with RGB typed; ends with ClearAll. Selection undo only.
------------------------------------------------------------------------------
function XT.dmxRead()
  local o = {}
  for a = 106, 122 do local ok, v = pcall(GetDMXValue, a, 1, false); o[#o + 1] = ok and v or tostring(v) end
  return table.concat(o, " ")
end

function XT.toolDmxProbe()
  local P = {}
  report.dmxProbe = P
  run("ClearAll")
  P[#P + 1] = { step = "cleared", dmx = XT.dmxRead() }
  local steps = { { "Fixture 101", "At Preset 4.2" }, { "At Preset 4.10" }, { 'Attribute "ColorRGB_R" At 0', 'Attribute "ColorRGB_G" At 0', 'Attribute "ColorRGB_B" At 0' },
    { 'Attribute "ColorRGB_R" At 100', 'Attribute "ColorRGB_G" At 100', 'Attribute "ColorRGB_B" At 100' }, { "At 100" } }
  for _, cmds in ipairs(steps) do
    local res = {}
    for _, c in ipairs(cmds) do res[#res + 1] = c .. " -> " .. run(c) end
    pcall(coroutine.yield, 0.3)
    P[#P + 1] = { step = table.concat(res, "; "), dmx = XT.dmxRead() }
  end
  local okR, rts = pcall(GetRTChannels, 101)
  report.rt = {}
  run("ClearAll")
  note("%d steps", #P)
end

------------------------------------------------------------------------------
-- tool: beamprobe (read only, selection). Martin 2026-12-04: the VDO master alone lights the beams
-- (.1). Reads every UI channel descriptor (GetUIChannel) of 401, 401.1, 401.2 for the defaults, and
-- tests which commands select only the beam parts. Ends with ClearAll. Selection undo only.
------------------------------------------------------------------------------
XT.BP_SEL = { "Fixture 401.1 Thru 412.1", "Fixture 401.1 Thru 404.1", "Fixture 401.1 + 402.1", "Fixture 401 Thru 412.1" }

function XT.bpFlat(t, depth)
  local o = {}
  if type(t) ~= "table" then return tostring(t) end
  for k, v in pairs(t) do
    if type(v) == "table" and (depth or 0) < 1 then o[tostring(k)] = XT.bpFlat(v, (depth or 0) + 1)
    elseif type(v) == "userdata" then local okA, a = pcall(ToAddr, v); o[tostring(k)] = okA and tostring(a) or tostring(v)
    else o[tostring(k)] = tostring(v) end
  end
  return o
end

function XT.bpSelected()
  local ids = {}
  local okF, idx = pcall(SelectionFirst)
  local guard = 0
  while okF and idx and guard < 500 do
    local okS, sf = pcall(GetSubfixture, idx)
    ids[#ids + 1] = (okS and sf) and subfixtureId(sf) or ("?" .. tostring(idx))
    local okN, nidx = pcall(SelectionNext, idx)
    if not okN then break end
    idx, guard = nidx, guard + 1
  end
  return ids
end

XT.BP_UNITS = { "Fixture 401", "Fixture 301" }

function XT.bpDefaults()
  report.defaults = {}
  for _, u in ipairs(XT.BP_UNITS) do
    run("ClearAll")
    run(u)
    local okF, idx = pcall(SelectionFirst)
    local okS, sel = pcall(GetSubfixture, okF and idx or 0)
    for _, sf in ipairs((okS and sel) and channelOwners(sel, {}, 0) or {}) do
      local id = subfixtureId(sf)
      local list = {}
      local okU, chans = pcall(GetUIChannels, sf)
      for _, ui in ipairs((okU and type(chans) == "table") and chans or {}) do
        local okA, a = pcall(GetAttributeByUIChannel, ui)
        local okD, d = pcall(GetUIChannel, ui)
        local rec = { attribute = (okA and a) and str(a.name) or tostring(ui), functions = {} }
        local lc = okD and type(d) == "table" and d.logical_channel
        if lc then
          local okC, kids = pcall(function() return lc:Children() end)
          for _, k in ipairs((okC and type(kids) == "table") and kids or {}) do
            local pr = allProps(k)
            rec.functions[#rec.functions + 1] = (pr.ORIGINALATTRIBUTE or pr.ATTRIBUTE or "?") .. " " .. (pr.DMXFROM or "") .. "-" .. (pr.DMXTO or "") .. " default " .. (pr.DEFAULT or "?")
          end
          rec.master = allProps(lc).MASTER
        end
        list[#list + 1] = rec
      end
      report.defaults[id] = list
    end
  end
  report.plateTest = {}
  for _, c in ipairs({ 'Group "PLATE LIN"', 'Group "STROBE LIN"' }) do
    run("ClearAll")
    local r1 = run(c)
    local r2 = run("At 100")
    pcall(coroutine.yield, 0.15)
    local vals = progValues()
    local dims = {}
    for id, r in pairs(vals) do
      local o = {}
      for attr, ch in pairs(r.channels or {}) do o[attr] = ch.steps and ch.steps[1] and ch.steps[1].absolute end
      dims[id] = o
    end
    report.plateTest[#report.plateTest + 1] = { command = c, select = r1, at = r2, count = select(2, pcall(SelectionCount)), values = dims }
  end
  run("ClearAll")
end

function XT.toolBeamProbe()
  XT.bpDefaults()
  report.channels = {}
  run("ClearAll")
  report.select401 = run("Fixture 401")
  local okF, idx = pcall(SelectionFirst)
  local okS, sel = pcall(GetSubfixture, okF and idx or 0)
  for _, sf in ipairs((okS and sel) and channelOwners(sel, {}, 0) or {}) do
    local id = subfixtureId(sf)
    local list = {}
    local okU, chans = pcall(GetUIChannels, sf)
    for _, ui in ipairs((okU and type(chans) == "table") and chans or {}) do
      local okA, a = pcall(GetAttributeByUIChannel, ui)
      local okD, d = pcall(GetUIChannel, ui)
      local rec = { ui = ui, attribute = (okA and a) and str(a.name) or nil, descriptor = okD and XT.bpFlat(d) or tostring(d) }
      if rec.attribute == "Dimmer" and okD and type(d) == "table" then
        local lc = d.logical_channel
        if lc then
          rec.logical = allProps(lc)
          rec.functions = {}
          local okC, kids = pcall(function() return lc:Children() end)
          for _, k in ipairs((okC and type(kids) == "table") and kids or {}) do rec.functions[#rec.functions + 1] = allProps(k) end
        end
        local okCF, cf = pcall(GetChannelFunction, ui, tonumber(d.attr_index) or 0)
        if okCF and cf then rec.channelFunction = allProps(cf) end
      end
      list[#list + 1] = rec
    end
    report.channels[id] = list
  end
  report.selectTests = {}
  for _, c in ipairs(XT.BP_SEL) do
    run("ClearAll")
    local res = run(c)
    local okC, n = pcall(SelectionCount)
    report.selectTests[#report.selectTests + 1] = { command = c, result = res, count = okC and n or nil, selected = XT.bpSelected() }
  end
  run("ClearAll")
  note("%d units read, %d select tests", 0, #report.selectTests)
end

------------------------------------------------------------------------------
-- tool: picker [apply]. The colour picker on the STUNT page: the STUNT-BUTTONS <COLOUR>_ROW<n> buttons
-- go to COLORSTACKROW<n>, one cue per colour, one line each. Martin 2026-12-05: row 1 WASH, 2 SPOT,
-- 3 PLATE (VDO beams), 4 backplates (Atomic [Beam Plate] + VDO [Backlights]), 5 LEDPAR SAT, 6 LEDPAR
-- STAGE. Rows 4-6 had no group on their lines (base show). Each stack line gets its row's group with
-- Assign Group <n> At <line> (verified: keeps the preset), one undo; every other line property read back
-- unchanged, else stop (Oops once). The groups are the role groups themselves, so the picker follows them.
------------------------------------------------------------------------------
XT.PICKER = {
  { sequence = "COLORSTACKROW1", no = 5144, group = "WASH LIN", groupNo = 1 },
  { sequence = "COLORSTACKROW2", no = 5145, group = "row2", groupNo = 145 },
  { sequence = "COLORSTACKROW3", no = 5146, group = "VDO BEAMS", groupNo = 72 },
  { sequence = "COLORSTACKROW4", no = 5147, group = "STROBE BL ALL", groupNo = 139 },
  { sequence = "COLORSTACKROW5", no = 5148, group = "LEDPAR SAT", groupNo = 49 },
  { sequence = "COLORSTACKROW6", no = 5149, group = "LEDPAR STAGE", groupNo = 31 },
}

function XT.pkLines(t)
  local no, seq = sequenceNo(t.sequence)
  if not seq or no ~= t.no then return nil, string.format("Sequence %s is not %s", tostring(no), t.sequence) end
  local out = {}
  for _, c in ipairs(children(seq)) do
    local n = number(get(c, "No"))
    if class(c) == "Cue" and n and n >= 1 then
      for _, pt in ipairs(children(c)) do
        for _, ln in ipairs(children(pt)) do out[#out + 1] = { cue = n, cueName = str(c.name), pt = pt, ln = ln } end
      end
    end
  end
  return out
end

function XT.toolPicker(apply)
  report.dryRun = not apply
  report.picker = {}
  local gs = {}
  for _, gr in ipairs(children(DataPool().Groups)) do gs[number(get(gr, "No")) or -1] = normName(str(gr.name)) end
  local counts = { todo = 0, same = 0 }
  local blocked = false
  local plan = {}
  for _, t in ipairs(XT.PICKER) do
    local rec = { sequence = t.sequence, group = t.group, groupNo = t.groupNo, groupFound = gs[t.groupNo], lines = {} }
    report.picker[#report.picker + 1] = rec
    if gs[t.groupNo] ~= t.group then
      blocked = true
      warn("Group %d is %s, expected %s%s", t.groupNo, tostring(gs[t.groupNo]), t.group, t.groupNo == 72 and " (groups apply first)" or "")
    end
    local lines, why = XT.pkLines(t)
    if not lines then blocked = true; warn("%s", why); lines = {} end
    for _, l in ipairs(lines) do
      local sel = refNum(l.ln, "SELECTION")
      local row = { cue = l.cue, cueName = l.cueName, preset = refNum(l.ln, "PRESET"), selection = sel,
                    failedCook = get(l.ln, "FAILEDCOOKEDPART") }
      row.status = (sel == "Group " .. t.groupNo) and "same" or "todo"
      counts[row.status] = counts[row.status] + 1
      rec.lines[#rec.lines + 1] = row
      plan[#plan + 1] = { t = t, l = l, row = row }
    end
    note("%s -> Group %d %s: %d lines, %d to point", t.sequence, t.groupNo, t.group, #rec.lines,
      #(function() local o = {} for _, r in ipairs(rec.lines) do if r.status == "todo" then o[#o + 1] = r end end return o end)())
  end
  report.counts = counts
  note("%d stack lines: %d to point at their row group, %d same%s", counts.todo + counts.same, counts.todo, counts.same,
    blocked and "; BLOCKED" or "")
  if not apply or counts.todo == 0 then return end
  if blocked then warn("blocked: not applying") return end
  if not askConfirm("WOT_Tools: picker", string.format(
      "%d colour stack lines get their row's group (1 WASH, 2 SPOT, 3 VDO BEAMS, 4 STROBE BL ALL, 5 LEDPAR SAT, 6 LEDPAR STAGE).\nOne undo: one Oops reverts it.", counts.todo)) then return end
  OPEN_UNDO = CreateUndo("WOT picker " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { commands = 0, failed = 0, mismatches = 0, log = {}, failedCook = {} }
  report.applied = applied
  for _, p in ipairs(plan) do
    if p.row.status == "todo" and applied.failed == 0 and applied.mismatches == 0 then
      local tt = { no = p.t.no, cue = p.l.cue }
      local a = lineAddress(tt, p.l.pt, p.l.ln)
      local before = XT.vmSnap(p.l.ln)
      local cmd = string.format("Assign Group %d At %s", p.t.groupNo, tostring(a))
      local res = a and run(cmd, undo) or "no address"
      applied.commands = applied.commands + 1
      applied.log[#applied.log + 1] = cmd .. " -> " .. res
      local after = XT.vmSnap(p.l.ln)
      p.row.after = after.SELECTION
      if not isOk(res) or after.SELECTION ~= ("Group " .. p.t.groupNo) then
        applied.failed = applied.failed + 1
        warn("%s cue %g: %s -> %s, reads %s; stopped, Oops once", p.t.sequence, p.l.cue, tostring(a), res, tostring(after.SELECTION))
      else
        for k, v in pairs(before) do
          if k ~= "SELECTION" and after[k] ~= v then
            applied.mismatches = applied.mismatches + 1
            warn("%s cue %g: %s changed %s -> %s on the Assign; stopped, Oops once", p.t.sequence, p.l.cue, k, v, tostring(after[k]))
          end
        end
      end
      local f = get(p.l.ln, "FAILEDCOOKEDPART")
      p.row.failedCookAfter = f
      if f and f ~= "None" and f ~= "" then applied.failedCook[#applied.failedCook + 1] = string.format("%s cue %g: %s", p.t.sequence, p.l.cue, f) end
      breathe()
    end
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d commands, %d failed, %d mismatches, %d lines with a failed cook", applied.commands, applied.failed,
    applied.mismatches, #applied.failedCook)
end

------------------------------------------------------------------------------
-- tool: picker stage [apply]. Martin 2026-12-05: the picker has no 7th row, so row 4 (backplates:
-- Atomic [Beam Plate] + VDO [Backlights], STROBE BL ALL) also colours LEDPAR STAGE. Each COLORSTACKROW4
-- cue gets a second line [31 'LEDPAR STAGE'/<the cue's colour preset>]: part:Append + Assign Group and
-- Assign Preset (verified, colourlines). A cue that already has a LEDPAR STAGE line is left alone. One
-- undo; the first line of each cue is read back unchanged. Row 6 still colours LEDPAR STAGE alone.
------------------------------------------------------------------------------
XT.PICKER_STAGE = { sequence = "COLORSTACKROW4", no = 5147, group = "LEDPAR STAGE", groupNo = 31 }

function XT.toolPickerStage(apply)
  local T = XT.PICKER_STAGE
  report.dryRun = not apply
  report.pickerStage = {}
  local gs = {}
  for _, gr in ipairs(children(DataPool().Groups)) do gs[number(get(gr, "No")) or -1] = normName(str(gr.name)) end
  if gs[T.groupNo] ~= T.group then warn("Group %d is %s, expected %s; stopped", T.groupNo, tostring(gs[T.groupNo]), T.group) return end
  local no, seq = sequenceNo(T.sequence)
  if not seq or no ~= T.no then warn("Sequence %s is not %s; stopped", tostring(no), T.sequence) return end
  local plan, counts = {}, { add = 0, same = 0, skip = 0 }
  for _, c in ipairs(children(seq)) do
    local n = number(get(c, "No"))
    if class(c) == "Cue" and n and n >= 1 then
      local pt = children(c)[1]
      local lines = pt and children(pt) or {}
      local rec = { cue = n, cueName = str(c.name), lines = #lines }
      local has, presetNo
      for _, ln in ipairs(lines) do
        if refNum(ln, "SELECTION") == "Group " .. T.groupNo then has = true end
      end
      if lines[1] then
        rec.first = tostring(refNum(lines[1], "SELECTION")) .. " / " .. tostring(refNum(lines[1], "PRESET"))
        presetNo = number((refNum(lines[1], "PRESET") or ""):match("^Preset 4%.(%d+)$"))
      end
      rec.presetNo = presetNo
      if has then rec.status = "same"
      elseif not presetNo or #lines ~= 1 then rec.status = "skip"; warn("%s cue %g: %d lines, first %s; skipped", T.sequence, n, #lines, tostring(rec.first))
      else rec.status = "add"; plan[#plan + 1] = { rec = rec, pt = pt, first = lines[1] } end
      counts[rec.status] = counts[rec.status] + 1
      report.pickerStage[#report.pickerStage + 1] = rec
    end
  end
  report.counts = counts
  note("%s: %d cues get a %s line, %d have one, %d skipped", T.sequence, counts.add, T.group, counts.same, counts.skip)
  if not apply or counts.add == 0 then return end
  if not askConfirm("WOT_Tools: picker stage", string.format(
      "%d colour cues of picker row 4 get a second line: LEDPAR STAGE with the cue's colour.\nOne undo: one Oops reverts it.", counts.add)) then return end
  OPEN_UNDO = CreateUndo("WOT picker stage " .. tostring(VENUE))
  local undo = OPEN_UNDO
  local applied = { appended = 0, failed = 0, mismatches = 0, log = {}, failedCook = {} }
  report.applied = applied
  for _, p in ipairs(plan) do
    if applied.failed == 0 and applied.mismatches == 0 then
      local before = XT.vmSnap(p.first)
      local ln, a, log, fs, fp = addColourLine({ no = T.no, cue = p.rec.cue, groupNo = T.groupNo, presetPool = 4 },
        p.pt, p.rec.presetNo, "", undo, COLOUR_FORMS)
      for _, x in ipairs(log or {}) do applied.log[#applied.log + 1] = x end
      if ln then applied.appended = applied.appended + 1 end
      if not ln or not a or fs ~= "assign" or fp ~= "assign" then
        applied.failed = applied.failed + 1
        warn("%s cue %g: append %s, group %s, preset %s; stopped, Oops once", T.sequence, p.rec.cue, tostring(a), tostring(fs), tostring(fp))
      else
        local after = XT.vmSnap(p.first)
        for k, v in pairs(before) do
          if after[k] ~= v then
            applied.mismatches = applied.mismatches + 1
            warn("%s cue %g: first line %s changed %s -> %s; stopped, Oops once", T.sequence, p.rec.cue, k, v, tostring(after[k]))
          end
        end
        p.rec.added = normName(str(ln.name))
        local f = get(ln, "FAILEDCOOKEDPART")
        if f and f ~= "None" and f ~= "" then applied.failedCook[#applied.failedCook + 1] = string.format("cue %g: %s", p.rec.cue, f) end
      end
      breathe()
    end
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  note("applied: %d lines appended, %d failed, %d mismatches, %d failed cooks", applied.appended, applied.failed,
    applied.mismatches, #applied.failedCook)
end

------------------------------------------------------------------------------
-- tool: blinderdim [apply]. BLINDER DIM (Sequence 5108, STUNT page exec 211, HTP master fader) cue 1
-- holds stored values for the Atomics 301-306 and the arena lights 701-704 (LEDPAR SAT) besides the
-- VDOs 401-412 (stored 2026-12-05 16:34; 12-03 it was the VDOs only), so the fader set and released
-- the PL-1 colours (Martin 2026-12-05: remove them). Read: per selection, ClearAll, select,
-- At Sequence 5108 Cue 1 Part 0, read the programmer. Apply, one undo: select each of them, Remove
-- (remove values), Store Sequence 5108 Cue 1 Part 0 /Merge (manual 2.5: remove values stored with
-- merge take the stored values out), then read again: the removed sets read nothing, the VDO sets and
-- the part's lines unchanged, else warn (Oops once).
------------------------------------------------------------------------------
XT.BD = { sequence = "BLINDER DIM", no = 5108, cue = 1, part = 1,
  remove = { "Fixture 301 Thru 306", "Fixture 301 Thru 306.1", "Fixture 301 Thru 306.2", "Fixture 701 Thru 704" },
  keep = { "Fixture 401 Thru 412", "Fixture 401 Thru 412.1", "Fixture 401 Thru 412.2" } }

function XT.bdRead(sel, partNo)
  run("ClearAll")
  local rec = { selection = sel, select = run(sel) }
  rec.selected = #XT.bpSelected()
  rec.at = run(string.format("At Sequence %d Cue %g Part %s", XT.BD.no, XT.BD.cue, partNo))
  pcall(coroutine.yield, 0.2)
  local vals, active = progValues()
  rec.active, rec.units = active, {}
  for id, r in pairs(vals) do
    local attrs = {}
    for attr, ch in pairs(r.channels or {}) do attrs[attr] = chanValue(ch) end
    if next(attrs) then rec.units[id] = attrs end
  end
  run("ClearAll")
  return rec
end

function XT.bdReadAll(partNo)
  local o = { remove = {}, keep = {} }
  for _, s in ipairs(XT.BD.remove) do o.remove[#o.remove + 1] = XT.bdRead(s, partNo) end
  for _, s in ipairs(XT.BD.keep) do o.keep[#o.keep + 1] = XT.bdRead(s, partNo) end
  return o
end

function XT.bdLines(pt)
  local o = {}
  for _, ln in ipairs(children(pt)) do o[#o + 1] = tostring(refNum(ln, "SELECTION")) .. " / " .. tostring(refNum(ln, "PRESET")) end
  return table.concat(o, "; ")
end

function XT.toolBlinderDim(apply)
  report.dryRun = not apply
  SELECTION_UNDO = CreateUndo("WOT blinderdim (selection only)")   -- main closes it
  local t = XT.BD
  local pt, why = cuePart(t)
  if not pt then warn("BLINDER DIM cue 1: %s", tostring(why)) return end
  local partNo = (addr(pt, false) or ""):match("%.(%d+)$") or "0"
  report.part = { address = addr(pt, false), partNo = partNo, lines = XT.bdLines(pt), ownData = get(pt, "OWNNONCOOKEDDATAPRESENT") }
  report.before = XT.bdReadAll(partNo)
  local toRemove, badSelect, seen = 0, 0, {}
  for _, r in ipairs(report.before.remove) do
    for id in pairs(r.units) do if not seen[id] then seen[id] = true; toRemove = toRemove + 1 end end
    if not isOk(r.select) or r.selected == 0 then badSelect = badSelect + 1; warn("%s -> %s, %d selected", r.selection, r.select, r.selected) end
  end
  for _, r in ipairs(report.before.keep) do
    if not isOk(r.select) or r.selected == 0 then badSelect = badSelect + 1; warn("%s -> %s, %d selected", r.selection, r.select, r.selected) end
  end
  note("BLINDER DIM cue 1 part %s: %d units to clear (301-306, 701-704); lines %s", partNo, toRemove, report.part.lines)
  if not apply or toRemove == 0 then return end
  if badSelect > 0 then warn("a selection failed: not applying") return end
  if not askConfirm("WOT_Tools: blinderdim", string.format(
      "Remove the stored values of %d units (Atomics 301-306, arena lights 701-704) from BLINDER DIM cue 1. The VDOs 401-412 keep theirs.\nOne undo: one Oops reverts it.", toRemove)) then return end
  pcall(CloseUndo, SELECTION_UNDO)
  OPEN_UNDO = CreateUndo("WOT blinderdim " .. tostring(VENUE))
  local undo = OPEN_UNDO
  SELECTION_UNDO = undo   -- the read-back selections go into the same undo
  local applied = { log = {}, failed = 0, problems = {} }
  report.applied = applied
  local function go(c)
    local res = run(c, undo)
    applied.log[#applied.log + 1] = c .. " -> " .. res
    if not isOk(res) then applied.failed = applied.failed + 1 end
    return res
  end
  go("ClearAll")
  for _, s in ipairs(t.remove) do
    go(s)
    go("Remove")
  end
  if applied.failed == 0 then
    go(string.format("Store Sequence %d Cue %g Part %s /Merge /NoConfirmation", t.no, t.cue, partNo))
  else
    warn("a select or Remove failed: nothing stored; Oops once to clear the programmer")
  end
  go("ClearAll")
  report.after = XT.bdReadAll(partNo)
  report.part.linesAfter = XT.bdLines(pt)
  for _, r in ipairs(report.after.remove) do
    for id in pairs(r.units) do applied.problems[#applied.problems + 1] = r.selection .. ": " .. id .. " still holds values" end
  end
  for i, r in ipairs(report.after.keep) do
    local b = report.before.keep[i]
    for id, attrs in pairs(b.units) do
      for attr, v in pairs(attrs) do
        local now = r.units[id] and r.units[id][attr]
        if now ~= v then applied.problems[#applied.problems + 1] = string.format("%s %s: %s -> %s", id, attr, tostring(v), tostring(now)) end
      end
    end
  end
  if report.part.linesAfter ~= report.part.lines then
    applied.problems[#applied.problems + 1] = "lines changed: " .. report.part.linesAfter
  end
  pcall(CloseUndo, undo)
  OPEN_UNDO, SELECTION_UNDO = nil, nil
  for _, p in ipairs(applied.problems) do warn("%s", p) end
  note("applied: %d commands, %d failed, %d read-back problems%s", #applied.log, applied.failed, #applied.problems,
    #applied.problems > 0 and " (Oops once to revert)" or "")
end

local function outPath(tool)
  local okP, base = pcall(GetPath, Enums.PathType.Library)
  if not okP or not base then base = "" end
  local dir = base .. "/" .. OUT_DIR_NAME
  pcall(CreateDirectoryRecursive, dir)
  local okT, stamp = pcall(os.date, "%Y%m%d_%H%M%S")
  return dir .. "/WOT_tools_" .. tool .. "_" .. ((okT and stamp) or "run") .. ".json"
end

local function main(display, argument)
  counter = 0
  SELECTION_UNDO, OPEN_UNDO = nil, nil
  UIMAP = nil   -- the patch may differ from the last run (another show loaded)
  report = { plugin = "WOT_Tools", pluginVersion = VERSION, log = {}, warnings = {} }
  local okV, ver = pcall(Version)
  local okT, now = pcall(os.date, "%Y-%m-%d %H:%M:%S")
  report.software, report.created = okV and ver or nil, okT and now or nil
  report.argument = (argument ~= nil) and tostring(argument) or nil

  local args = {}
  for w in tostring(argument or ""):gmatch("%S+") do args[#args + 1] = w:lower() end
  local tool = args[1] or "help"
  local apply = (args[2] == "apply")
  report.dryRun = not apply

  local function selectionOnly(name, fn)
    SELECTION_UNDO = CreateUndo("WOT " .. name .. " (selection only)")
    fn()
  end
  local known = { positions = true, layouts = true, stored = true, groups = true, gridprobe = true, strobes = true, timecode = true, bumps = true, recipes = true, tempo = true, cuelit = true, colourprobe = true, vdocolour = true, colourlines = true, macros = true, stuntgroups = true, newbumps = true, structure = true, xyz = true, handfix = true, offcue = true, phasercopy = true, fxform = true, vdomaster = true, presetprobe = true, atomiccolour = true, colourtable = true, minibcolour = true, dmxprobe = true, beamprobe = true, picker = true, blinderdim = true, washform = true }
  if known[tool] then
    local okRun, err = pcall(function()
      if tool == "positions" then toolPositions(apply)
      elseif tool == "layouts" then
        if args[2] == "dump" then toolLayoutsDump() else toolLayouts(apply) end
      elseif tool == "stored" then selectionOnly("stored", toolStored)
      elseif tool == "groups" then toolGroups(apply)
      elseif tool == "gridprobe" then selectionOnly("gridprobe", toolGridProbe)
      elseif tool == "timecode" then toolTimecode()
      elseif tool == "bumps" then
        if args[2] == "probe" then probeBumps() else toolBumps(apply) end
      elseif tool == "recipes" then toolRecipes(apply)
      elseif tool == "tempo" then toolTempo()
      elseif tool == "cuelit" then selectionOnly("cuelit", toolCueLit)
      elseif tool == "macros" then toolMacros()
      elseif tool == "structure" then XT.toolStructure()
      elseif tool == "xyz" then
        if args[2] == "pilot" then
          apply = (args[3] == "apply"); report.dryRun = not apply
          XT.xyzPilot(apply)
        else XT.toolXyz() end
      elseif tool == "handfix" then XT.toolHandfix(args)
      elseif tool == "offcue" then XT.toolOffcue(args[2] == "apply")
      elseif tool == "phasercopy" then XT.toolPhaserCopy(args[2] == "apply")
      elseif tool == "fxform" then selectionOnly("fxform", XT.toolFxform)
      elseif tool == "vdomaster" then XT.toolVdoMaster(args[2] == "apply")
      elseif tool == "colourtable" then XT.toolColourTable()
      elseif tool == "dmxprobe" then selectionOnly("dmxprobe", XT.toolDmxProbe)
      elseif tool == "beamprobe" then selectionOnly("beamprobe", XT.toolBeamProbe)
      elseif tool == "washform" then XT.toolWashForm(args[2])
      elseif tool == "picker" and args[2] == "stage" then XT.toolPickerStage(args[3] == "apply")
      elseif tool == "picker" then XT.toolPicker(args[2] == "apply")
      elseif tool == "blinderdim" then XT.toolBlinderDim(args[2] == "apply")
      elseif tool == "minibcolour" then selectionOnly("minibcolour", function() XT.toolMiniBColour(args[2] == "apply") end)
      elseif tool == "presetprobe" then selectionOnly("presetprobe", XT.toolPresetProbe)
      elseif tool == "atomiccolour" then selectionOnly("atomiccolour", function() XT.toolAtomicColour(args[2] == "apply") end)
      elseif tool == "stuntgroups" then toolStuntGroups(apply)
      elseif tool == "newbumps" then toolNewBumps(apply)
      elseif tool == "vdocolour" then selectionOnly("vdocolour", function() toolVdoColour(apply) end)
      elseif tool == "colourlines" then toolColourLines(args[2])
      elseif tool == "colourprobe" then
        if args[2] == "trial" then selectionOnly("colourprobe", toolColourTrial) else selectionOnly("colourprobe", toolColourProbe) end
      elseif tool == "strobes" then
        if args[2] == "probe" then selectionOnly("strobes", probeStrobeColour)
        elseif args[2] == "stunt" then selectionOnly("strobes", function() toolStrobes(args[3] == "apply", XT.STUNT_STROBE_PARTS) end)
        else selectionOnly("strobes", function() toolStrobes(apply) end) end
      end
    end)
    if not okRun then
      report.error = tostring(err)
      ErrPrintf("WOT_Tools: %s failed: %s", tool, tostring(err))
    end
    if SELECTION_UNDO then pcall(CloseUndo, SELECTION_UNDO); SELECTION_UNDO = nil end
    if OPEN_UNDO then
      pcall(CloseUndo, OPEN_UNDO); OPEN_UNDO = nil
      warn("the run stopped half-way: one Oops in onPC reverts what it changed")
    end
  else
    tool = "help"
    report.tools = { "positions", "positions apply", "layouts", "layouts apply", "layouts dump", "groups", "groups apply", "stored", "gridprobe", "strobes", "strobes apply", "strobes probe", "timecode", "bumps", "bumps apply", "bumps probe", "recipes", "recipes apply", "tempo", "cuelit", "colourprobe", "colourprobe trial", "vdocolour", "vdocolour apply", "colourlines", "colourlines probe", "colourlines apply", "macros", "stuntgroups", "stuntgroups apply", "newbumps", "newbumps apply", "structure", "xyz", "xyz pilot", "xyz pilot apply", "handfix", "handfix execs apply", "handfix presets apply", "handfix macros apply", "offcue", "offcue apply", "strobes stunt", "strobes stunt apply", "phasercopy", "phasercopy apply", "fxform", "vdomaster", "vdomaster apply", "presetprobe", "atomiccolour", "atomiccolour apply", "colourtable", "minibcolour", "minibcolour apply", "dmxprobe", "beamprobe", "picker", "picker apply", "picker stage", "picker stage apply", "blinderdim", "blinderdim apply", "washform", "washform probe", "washform apply" }
    -- Discovery: where does onPC keep the loaded show's name? (no API for it in HelpLua)
    local okS, status = pcall(GetShowFileStatus)
    report.showProbe = { showFileStatus = okS and tostring(status) or nil,
                         showData = allProps(ShowData()), rootChildren = {} }
    for i, c in ipairs(children(Root())) do
      if i > 40 then break end
      report.showProbe.rootChildren[#report.showProbe.rootChildren + 1] = class(c) .. " " .. tostring(str(c.name))
    end
    note("argument received: %s", tostring(argument))
  end
  report.tool = tool

  local buf = {}
  encode(report, buf, 0)
  local file = outPath(tool)
  local f = io.open(file, "w")
  if f then
    f:write(table.concat(buf))
    f:close()
    Printf("WOT_Tools: report written: %s", file)
  else
    ErrPrintf("WOT_Tools: could not write %s", file)
  end
end

return main
