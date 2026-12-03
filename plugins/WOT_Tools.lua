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

local VERSION = "0.12.1"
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
  { fid = 201, x = -2.353, y = -1, z = 1.85, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 5
  { fid = 202, x = 2.353, y = -1, z = 1.85, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 13
  { fid = 203, x = -4.706, y = -1, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 1
  { fid = 204, x = 0, y = -1, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 9
  { fid = 205, x = 4.706, y = -1, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 17
  { fid = 206, x = 0.588, y = -1, z = 0.85, rx = 180, ry = 0, rz = 180, dummy = true },  -- SPOT FLOOR col 10
  { fid = 301, x = -4.706, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 1
  { fid = 302, x = 0, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 9
  { fid = 303, x = 4.706, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 17
  { fid = 304, x = -2.353, y = -1, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 5
  { fid = 305, x = 2.353, y = -1, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 13
  { fid = 306, x = 0.588, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180, dummy = true },  -- STROBE RISER col 10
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
  { layout = 1, id = "203", x = -200, y = -250, w = 50, h = 50 },  -- ALL: SPOT FLOOR col 1
  { layout = 1, id = "201", x = -100, y = -50, w = 50, h = 50 },  -- ALL: SPOT RISER col 5
  { layout = 1, id = "204", x = 0, y = -250, w = 50, h = 50 },  -- ALL: SPOT FLOOR col 9
  { layout = 1, id = "206", x = 38, y = -250, w = 25, h = 50 },  -- ALL: SPOT FLOOR col 10 dummy
  { layout = 1, id = "202", x = 100, y = -50, w = 50, h = 50 },  -- ALL: SPOT RISER col 13
  { layout = 1, id = "205", x = 200, y = -250, w = 50, h = 50 },  -- ALL: SPOT FLOOR col 17
  { layout = 1, id = "301", x = -200, y = -50, w = 50, h = 50 },  -- ALL: STROBE RISER col 1
  { layout = 1, id = "301.1", x = -212, y = -87, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "301.2", x = -187, y = -87, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "304", x = -100, y = -250, w = 50, h = 50 },  -- ALL: STROBE FLOOR col 5
  { layout = 1, id = "304.1", x = -112, y = -287, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "304.2", x = -87, y = -287, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "302", x = 0, y = -50, w = 50, h = 50 },  -- ALL: STROBE RISER col 9
  { layout = 1, id = "302.1", x = -12, y = -87, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "302.2", x = 13, y = -87, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "306", x = 38, y = -50, w = 25, h = 50 },  -- ALL: STROBE RISER col 10 dummy
  { layout = 1, id = "306.1", x = 31, y = -87, w = 13, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "306.2", x = 44, y = -87, w = 13, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "305", x = 100, y = -250, w = 50, h = 50 },  -- ALL: STROBE FLOOR col 13
  { layout = 1, id = "305.1", x = 88, y = -287, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "305.2", x = 113, y = -287, w = 25, h = 25, part = true },  -- ALL: part 2
  { layout = 1, id = "303", x = 200, y = -50, w = 50, h = 50 },  -- ALL: STROBE RISER col 17
  { layout = 1, id = "303.1", x = 188, y = -87, w = 25, h = 25, part = true },  -- ALL: part 1
  { layout = 1, id = "303.2", x = 213, y = -87, w = 25, h = 25, part = true },  -- ALL: part 2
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
  { layout = 4, id = "203", x = -200, y = -50, w = 50, h = 50 },  -- SPOT: SPOT FLOOR col 1
  { layout = 4, id = "201", x = -100, y = 50, w = 50, h = 50 },  -- SPOT: SPOT RISER col 5
  { layout = 4, id = "204", x = 0, y = -50, w = 50, h = 50 },  -- SPOT: SPOT FLOOR col 9
  { layout = 4, id = "206", x = 38, y = -50, w = 25, h = 50 },  -- SPOT: SPOT FLOOR col 10 dummy
  { layout = 4, id = "202", x = 100, y = 50, w = 50, h = 50 },  -- SPOT: SPOT RISER col 13
  { layout = 4, id = "205", x = 200, y = -50, w = 50, h = 50 },  -- SPOT: SPOT FLOOR col 17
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
  { layout = 10, id = "301", x = -200, y = 50, w = 50, h = 50 },  -- STROBE: STROBE RISER col 1
  { layout = 10, id = "301.1", x = -212, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "301.2", x = -187, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "304", x = -100, y = -50, w = 50, h = 50 },  -- STROBE: STROBE FLOOR col 5
  { layout = 10, id = "304.1", x = -112, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "304.2", x = -87, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "302", x = 0, y = 50, w = 50, h = 50 },  -- STROBE: STROBE RISER col 9
  { layout = 10, id = "302.1", x = -12, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "302.2", x = 13, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "306", x = 38, y = 50, w = 25, h = 50 },  -- STROBE: STROBE RISER col 10 dummy
  { layout = 10, id = "306.1", x = 31, y = 13, w = 13, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "306.2", x = 44, y = 13, w = 13, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "305", x = 100, y = -50, w = 50, h = 50 },  -- STROBE: STROBE FLOOR col 13
  { layout = 10, id = "305.1", x = 88, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "305.2", x = 113, y = -87, w = 25, h = 25, part = true },  -- STROBE: part 2
  { layout = 10, id = "303", x = 200, y = 50, w = 50, h = 50 },  -- STROBE: STROBE RISER col 17
  { layout = 10, id = "303.1", x = 188, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 1
  { layout = 10, id = "303.2", x = 213, y = 13, w = 25, h = 25, part = true },  -- STROBE: part 2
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

-- BEGIN GENERATED: groups (tools/rig.py lua venues/stavanger/rules.yaml --inventory WOT_inventory_20261203_115613.json.gz)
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
  { no = 3, name = "SPOT LIN", layout = "lin", cells = { { "203", 0, 0 }, { "201", 1, 0 }, { "204", 2, 0 }, { "206", 3, 0 }, { "202", 4, 0 }, { "205", 5, 0 } } },  -- rule SPOT LIN
  { no = 4, name = "SPOT GRID", layout = "grid", cells = { { "203", 0, 1 }, { "201", 1, 0 }, { "204", 2, 1 }, { "206", 3, 1 }, { "202", 4, 0 }, { "205", 5, 1 } } },  -- rule SPOT (GRID|XY)
  { no = 21, name = "SPOT XY", layout = "grid", cells = { { "203", 0, 1 }, { "201", 1, 0 }, { "204", 2, 1 }, { "206", 3, 1 }, { "202", 4, 0 }, { "205", 5, 1 } } },  -- rule SPOT (GRID|XY)
  { no = 22, name = "SPOT SYM", layout = "sym", cells = { { "206", 0, 0 }, { "202", 1, 0 }, { "205", 2, 0 }, { "203", 3, 0 }, { "201", 4, 0 }, { "204", 5, 0 } } },  -- rule SPOT SYM
  { no = 39, name = "SPOT LEFT", layout = "lin", cells = { { "203", 0, 0 }, { "204", 1, 0 }, { "206", 2, 0 }, { "205", 3, 0 } } },  -- rule SPOT LEFT
  { no = 40, name = "SPOT RIGHT", layout = "lin", cells = { { "201", 0, 0 }, { "202", 1, 0 } } },  -- rule SPOT RIGHT
  { no = 58, name = "SPOT FLOOR", layout = "lin", cells = { { "203", 0, 0 }, { "201", 1, 0 }, { "204", 2, 0 }, { "206", 3, 0 }, { "202", 4, 0 }, { "205", 5, 0 } } },  -- rule SPOT FLOOR
  { no = 57, name = "SPOT LX", layout = "empty", cells = {  } },  -- rule SPOT LX
  { no = 9, name = "STROBE LIN", layout = "lin", cells = { { "301.1", 0, 0 }, { "304.1", 1, 0 }, { "302.1", 2, 0 }, { "306.1", 3, 0 }, { "305.1", 4, 0 }, { "303.1", 5, 0 } } },  -- rule STROBE LIN
  { no = 10, name = "STROBE GRID", layout = "grid", cells = { { "301.1", 0, 0 }, { "304.1", 1, 1 }, { "302.1", 2, 0 }, { "306.1", 3, 0 }, { "305.1", 4, 1 }, { "303.1", 5, 0 } } },  -- rule STROBE (GRID|XY|SYM)
  { no = 27, name = "STROBE XY", layout = "grid", cells = { { "301.1", 0, 0 }, { "304.1", 1, 1 }, { "302.1", 2, 0 }, { "306.1", 3, 0 }, { "305.1", 4, 1 }, { "303.1", 5, 0 } } },  -- rule STROBE (GRID|XY|SYM)
  { no = 28, name = "STROBE SYM", layout = "grid", cells = { { "301.1", 0, 0 }, { "304.1", 1, 1 }, { "302.1", 2, 0 }, { "306.1", 3, 0 }, { "305.1", 4, 1 }, { "303.1", 5, 0 } } },  -- rule STROBE (GRID|XY|SYM)
  { no = 45, name = "STROBE LEFT", layout = "lin", cells = { { "304.1", 0, 0 }, { "305.1", 1, 0 } } },  -- rule STROBE LEFT
  { no = 46, name = "STROBE RIGHT", layout = "lin", cells = { { "301.1", 0, 0 }, { "302.1", 1, 0 }, { "306.1", 2, 0 }, { "303.1", 3, 0 } } },  -- rule STROBE RIGHT
  { no = 64, name = "STROBE FLOOR", layout = "lin", cells = { { "301.1", 0, 0 }, { "304.1", 1, 0 }, { "302.1", 2, 0 }, { "306.1", 3, 0 }, { "305.1", 4, 0 }, { "303.1", 5, 0 } } },  -- rule STROBE FLOOR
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
  { no = 127, name = "COLOR 2", layout = "lin", cells = { { "203", 0, 0 }, { "201", 1, 0 }, { "204", 2, 0 }, { "206", 3, 0 }, { "202", 4, 0 }, { "205", 5, 0 } } },  -- rule COLOR 2|row2
  { no = 145, name = "row2", layout = "lin", cells = { { "203", 0, 0 }, { "201", 1, 0 }, { "204", 2, 0 }, { "206", 3, 0 }, { "202", 4, 0 }, { "205", 5, 0 } } },  -- rule COLOR 2|row2
  { no = 67, name = "STROBE ALL", layout = "grid", cells = { { "301.1", 0, 1 }, { "401", 1, 0 }, { "401.1", 1, 0 }, { "401.2", 1, 0 }, { "405", 1, 1 }, { "405.1", 1, 1 }, { "405.2", 1, 1 }, { "409", 1, 2 }, { "409.1", 1, 2 }, { "409.2", 1, 2 }, { "304.1", 2, 2 }, { "402", 3, 0 }, { "402.1", 3, 0 }, { "402.2", 3, 0 }, { "406", 3, 1 }, { "406.1", 3, 1 }, { "406.2", 3, 1 }, { "410", 3, 2 }, { "410.1", 3, 2 }, { "410.2", 3, 2 }, { "302.1", 4, 1 }, { "306.1", 5, 1 }, { "403", 6, 0 }, { "403.1", 6, 0 }, { "403.2", 6, 0 }, { "407", 6, 1 }, { "407.1", 6, 1 }, { "407.2", 6, 1 }, { "411", 6, 2 }, { "411.1", 6, 2 }, { "411.2", 6, 2 }, { "305.1", 7, 2 }, { "404", 8, 0 }, { "404.1", 8, 0 }, { "404.2", 8, 0 }, { "408", 8, 1 }, { "408.1", 8, 1 }, { "408.2", 8, 1 }, { "412", 8, 2 }, { "412.1", 8, 2 }, { "412.2", 8, 2 }, { "303.1", 9, 1 } } },  -- rule new: STROBE ALL
  { no = 81, name = "STROBE BL LIN", layout = "lin", cells = { { "301.2", 0, 0 }, { "304.2", 1, 0 }, { "302.2", 2, 0 }, { "306.2", 3, 0 }, { "305.2", 4, 0 }, { "303.2", 5, 0 } } },  -- rule mirror of STROBE LIN
  { no = 82, name = "STROBE BL GRID", layout = "grid", cells = { { "301.2", 0, 0 }, { "304.2", 1, 1 }, { "302.2", 2, 0 }, { "306.2", 3, 0 }, { "305.2", 4, 1 }, { "303.2", 5, 0 } } },  -- rule mirror of STROBE GRID
  { no = 99, name = "STROBE BL XY", layout = "grid", cells = { { "301.2", 0, 0 }, { "304.2", 1, 1 }, { "302.2", 2, 0 }, { "306.2", 3, 0 }, { "305.2", 4, 1 }, { "303.2", 5, 0 } } },  -- rule mirror of STROBE XY
  { no = 100, name = "STROBE BL SYM", layout = "grid", cells = { { "301.2", 0, 0 }, { "304.2", 1, 1 }, { "302.2", 2, 0 }, { "306.2", 3, 0 }, { "305.2", 4, 1 }, { "303.2", 5, 0 } } },  -- rule mirror of STROBE SYM
  { no = 117, name = "STROBE BL LEFT", layout = "lin", cells = { { "304.2", 0, 0 }, { "305.2", 1, 0 } } },  -- rule mirror of STROBE LEFT
  { no = 118, name = "STROBE BL RIGHT", layout = "lin", cells = { { "301.2", 0, 0 }, { "302.2", 1, 0 }, { "306.2", 2, 0 }, { "303.2", 3, 0 } } },  -- rule mirror of STROBE RIGHT
  { no = 136, name = "STROBE BL FLOOR", layout = "lin", cells = { { "301.2", 0, 0 }, { "304.2", 1, 0 }, { "302.2", 2, 0 }, { "306.2", 3, 0 }, { "305.2", 4, 0 }, { "303.2", 5, 0 } } },  -- rule mirror of STROBE FLOOR
  { no = 83, name = "BOLD BL LIN", layout = "lin", cells = { { "401.2", 0, 0 }, { "405.2", 1, 0 }, { "409.2", 2, 0 }, { "402.2", 3, 0 }, { "406.2", 4, 0 }, { "410.2", 5, 0 }, { "403.2", 6, 0 }, { "407.2", 7, 0 }, { "411.2", 8, 0 }, { "404.2", 9, 0 }, { "408.2", 10, 0 }, { "412.2", 11, 0 } } },  -- rule mirror of BLINDER LIN
  { no = 102, name = "BOLD BL SYM", layout = "sym", cells = { { "407.2", 0, 0 }, { "403.2", 1, 0 }, { "404.2", 2, 0 }, { "408.2", 3, 0 }, { "412.2", 4, 0 }, { "411.2", 5, 0 }, { "410.2", 6, 0 }, { "409.2", 7, 0 }, { "405.2", 8, 0 }, { "401.2", 9, 0 }, { "402.2", 10, 0 }, { "406.2", 11, 0 } } },  -- rule mirror of BLINDER SYM
  { no = 84, name = "BOLD BL GRID", layout = "grid", cells = { { "401.2", 0, 0 }, { "405.2", 0, 1 }, { "409.2", 0, 2 }, { "402.2", 1, 0 }, { "406.2", 1, 1 }, { "410.2", 1, 2 }, { "403.2", 2, 0 }, { "407.2", 2, 1 }, { "411.2", 2, 2 }, { "404.2", 3, 0 }, { "408.2", 3, 1 }, { "412.2", 3, 2 } } },  -- rule mirror of BLINDER GRID
  { no = 101, name = "BOLD BL XY", layout = "grid", cells = { { "401.2", 0, 0 }, { "405.2", 0, 1 }, { "409.2", 0, 2 }, { "402.2", 1, 0 }, { "406.2", 1, 1 }, { "410.2", 1, 2 }, { "403.2", 2, 0 }, { "407.2", 2, 1 }, { "411.2", 2, 2 }, { "404.2", 3, 0 }, { "408.2", 3, 1 }, { "412.2", 3, 2 } } },  -- rule mirror of BLINDER XY
  { no = 119, name = "BOLD BL LEFT", layout = "grid", cells = { { "401.2", 0, 0 }, { "405.2", 0, 1 }, { "409.2", 0, 2 }, { "402.2", 1, 0 }, { "406.2", 1, 1 }, { "410.2", 1, 2 } } },  -- rule mirror of BLINDER LEFT
  { no = 120, name = "BOLD BL RIGHT", layout = "grid", cells = { { "403.2", 0, 0 }, { "407.2", 0, 1 }, { "411.2", 0, 2 }, { "404.2", 1, 0 }, { "408.2", 1, 1 }, { "412.2", 1, 2 } } },  -- rule mirror of BLINDER RIGHT
  { no = 137, name = "BOLD BL LX", layout = "lin", cells = { { "401.2", 0, 0 }, { "402.2", 1, 0 }, { "403.2", 2, 0 }, { "404.2", 3, 0 } } },  -- rule mirror of BLINDER LX
  { no = 138, name = "BOLD BL FLOOR", layout = "grid", cells = { { "405.2", 0, 0 }, { "409.2", 0, 1 }, { "406.2", 1, 0 }, { "410.2", 1, 1 }, { "407.2", 2, 0 }, { "411.2", 2, 1 }, { "408.2", 3, 0 }, { "412.2", 3, 1 } } },  -- rule mirror of BLINDER FLOOR
  { no = 139, name = "STROBE BL ALL", layout = "grid", cells = { { "301.2", 0, 1 }, { "401.2", 1, 0 }, { "405.2", 1, 1 }, { "409.2", 1, 2 }, { "304.2", 2, 2 }, { "402.2", 3, 0 }, { "406.2", 3, 1 }, { "410.2", 3, 2 }, { "302.2", 4, 1 }, { "306.2", 5, 1 }, { "403.2", 6, 0 }, { "407.2", 6, 1 }, { "411.2", 6, 2 }, { "305.2", 7, 2 }, { "404.2", 8, 0 }, { "408.2", 8, 1 }, { "412.2", 8, 2 }, { "303.2", 9, 1 } } },  -- rule mirror of STROBE ALL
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
    warn("no element with a unique value for the syntax check")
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
  for _, row in ipairs(rows) do
    if H[row] and row.change and #row.change > 0 then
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

local function toolStrobes(apply)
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
local LIT_SEQUENCES = { "COL STR G4", "KEY BUMPS [07]", "PLATE G4B#2", "DANS PÅ BORDET INTRO", "BLIND G4#2", "COLORSTACKROW1", "BLIND G3", "COL STR G3", "BLIND L/R", "COL STR L/R" }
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
-- BEGIN GENERATED: bumps (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_153412.json.gz --write)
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

-- BEGIN GENERATED: recipes (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_153412.json.gz --write)
-- Per recipe line: sequence, cue, part (Index), line (Index), line name, and per property the
-- value the inventory read (from) and the target (to). The plugin changes a line only while it holds from.
local RECIPE_TARGETS = {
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
-- BEGIN GENERATED: colourlines (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_153412.json.gz --write)
-- Per cue part: the role group that gets a colour line (appended last) and the colour preset.
local COLOUR_LINES = {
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
-- bump sequence at a free pool number, renamed, the cues past the new count deleted, then each
-- step line set to its target (one row per cue). One undo; a dry run only reports.
------------------------------------------------------------------------------
-- BEGIN GENERATED: newbumps (tools/recipes.py venues/stavanger/rules.yaml WOT_inventory_20261203_153412.json.gz --write)
-- New bumps: copy of `from` (fromNo) at Sequence no, renamed, cues in `delete` deleted, then per step
-- line (cue, part Index, line Index, name as copied) the MAtricks targets.
local NEW_BUMPS = {
  { name = "BLIND G3", no = 5121, from = "BLIND G4#2", fromNo = 5119, delete = { 4 }, lines = {
      { cue = 1, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 1 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 2, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 2 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 3, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 3 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
  } },
  { name = "COL STR G3", no = 5087, from = "COL STR G4", fromNo = 5085, delete = { 4 }, lines = {
      { cue = 1, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 1 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 2, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 2 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
      { cue = 3, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "YGroup", to = 3 }, { prop = "Y", to = 3 }, { prop = "XGroup", to = "None" }, { prop = "X", to = "None" } } },
  } },
  { name = "BLIND L/R", no = 5122, from = "BLIND G4#2", fromNo = 5119, delete = { 3, 4 }, lines = {
      { cue = 1, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 47, group = "BLINDER LEFT", toName = "[47 'BLINDER LEFT'/11 '100']" } },
      { cue = 2, part = 1, line = 1, name = "[29 'BLINDER XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 48, group = "BLINDER RIGHT", toName = "[48 'BLINDER RIGHT'/11 '100']" } },
  } },
  { name = "COL STR L/R", no = 5088, from = "COL STR G4", fromNo = 5085, delete = { 3, 4 }, lines = {
      { cue = 1, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 43, group = "PLATE LEFT", toName = "[43 'PLATE LEFT'/11 '100']" } },
      { cue = 2, part = 1, line = 1, name = "[25 'PLATE XY'/11 '100']", sets = { { prop = "X", to = "None" }, { prop = "XGroup", to = "None" } }, assign = { groupNo = 44, group = "PLATE RIGHT", toName = "[44 'PLATE RIGHT'/11 '100']" } },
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
    out[#out + 1] = { rule = "newbumps", sequence = b.name, no = b.no, cue = l.cue, part = l.part, line = l.line, name = l.name, sets = l.sets, assign = l.assign }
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
        local ln, address, why = recipeLine(t)
        if not ln then applied.failed = applied.failed + 1; warn("%s cue %g: %s; stopped", t.sequence, t.cue, tostring(why)); break end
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
-- tool: stuntgroups [apply]. Adds cue 8 "GROUP = 8" to WASH STUNT PT GROUPS: a copy of
-- cue 6 whose part command sets the STUNT MAtricks "WASH STUNT PT" to XGroup 8 (one step
-- per wash on 8 washes). Copy and labels under one undo; the part command is set with Lua
-- on the new part, which the same undo removes again.
------------------------------------------------------------------------------
local STUNT_CUE = { sequence = "WASH STUNT PT GROUPS", no = 5164, from = 6, to = 8, name = "GROUP = 8" }

local function cueByNo(seq, c)
  for _, h in ipairs(children(seq)) do
    local n = number(get(h, "No"))
    if class(h) == "Cue" and n and math.abs(n - c) < 1e-6 then return h end
  end
  return nil
end

local function commandPart(cue)
  for _, pt in ipairs(children(cue)) do
    local c = get(pt, "COMMAND")
    if c and c:find("XGROUP", 1, true) then return pt, c end
  end
  return nil
end

local function toolStuntGroups(apply)
  local t = STUNT_CUE
  local no, seq = sequenceNo(t.sequence)
  local r = { sequence = t.sequence, no = no }
  report.stuntGroups = r
  if not seq or no ~= t.no then warn("sequence %s is %s, expected %d", t.sequence, tostring(no), t.no); return end
  local src = cueByNo(seq, t.from)
  local srcPart, srcCmd
  if src then srcPart, srcCmd = commandPart(src) end
  if not srcPart then warn("cue %d has no XGROUP command part", t.from); return end
  local want = srcCmd:gsub("XGROUP%s+%d+", "XGROUP " .. t.to)
  r.sourceCommand, r.targetCommand = srcCmd, want
  r.sourcePart = get(srcPart, "PART")
  local cues = {}
  for _, h in ipairs(children(seq)) do
    if class(h) == "Cue" then cues[#cues + 1] = string.format("%s '%s'", tostring(get(h, "No")), str(h.name)) end
  end
  r.cuesBefore = cues
  local dst = cueByNo(seq, t.to)
  if dst then
    local _, c = commandPart(dst)
    r.status = (c == want) and "same" or "differs"
    r.existing = { name = str(dst.name), command = c }
    if r.status == "differs" then warn("cue %d already exists and is not the planned cue; left alone", t.to) end
    note("cue %d: %s", t.to, r.status)
    return
  end
  r.status = "add"
  r.commands = {
    string.format("Copy Sequence %d Cue %d At Sequence %d Cue %d /NoConfirmation", t.no, t.from, t.no, t.to),
    string.format('Label Sequence %d Cue %d "%s"', t.no, t.to, t.name),
    string.format('Label Sequence %d Cue %d Part %s "%s"', t.no, t.to, tostring(r.sourcePart or 0), t.name),
  }
  note("cue %d to add: copy of cue %d, command %s", t.to, t.from, want)
  if not apply then return end
  if not askConfirm("WOT_Tools: stuntgroups", string.format("Add cue %d '%s' to %s:\n%s\nOne undo: one Oops reverts it.", t.to, t.name, t.sequence, want)) then return end
  OPEN_UNDO = CreateUndo("WOT stuntgroups " .. tostring(VENUE))
  local undo = OPEN_UNDO
  r.log = {}
  for _, cmd in ipairs(r.commands) do
    local res = run(cmd, undo)
    r.log[#r.log + 1] = cmd .. " -> " .. res
    if not isOk(res) then warn("refused: %s -> %s; stopped", cmd, res); pcall(CloseUndo, undo); OPEN_UNDO = nil; return end
  end
  local new = cueByNo(seq, t.to)
  local pt = new and commandPart(new)
  if not pt then warn("cue %d not found after the copy", t.to); pcall(CloseUndo, undo); OPEN_UNDO = nil; return end
  local okS, e = pcall(function() pt:Set("Command", want) end)
  r.log[#r.log + 1] = "Lua part:Set(\"Command\") -> " .. (okS and "OK" or tostring(e))
  pcall(CloseUndo, undo)
  OPEN_UNDO = nil
  -- Read back
  local _, c = commandPart(new)
  r.readBack = { cue = str(new.name), part = str(pt.name), command = c }
  r.ok = (c == want) and normName(str(new.name)) == t.name and normName(str(pt.name)) == t.name
  local _, c6 = commandPart(cueByNo(seq, t.from))
  r.sourceUnchanged = (c6 == srcCmd)
  if not r.ok or not r.sourceUnchanged then warn("read-back differs: %s / %s / %s; cue %d %s", tostring(c), str(new.name), str(pt.name), t.from, r.sourceUnchanged and "unchanged" or "CHANGED") end
  note("applied: cue %d '%s', command %s, read back %s", t.to, str(new.name), tostring(c), r.ok and "OK" or "differs")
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
  local known = { positions = true, layouts = true, stored = true, groups = true, gridprobe = true, strobes = true, timecode = true, bumps = true, recipes = true, tempo = true, cuelit = true, colourprobe = true, vdocolour = true, colourlines = true, macros = true, stuntgroups = true, newbumps = true }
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
      elseif tool == "stuntgroups" then toolStuntGroups(apply)
      elseif tool == "newbumps" then toolNewBumps(apply)
      elseif tool == "vdocolour" then selectionOnly("vdocolour", function() toolVdoColour(apply) end)
      elseif tool == "colourlines" then toolColourLines(args[2])
      elseif tool == "colourprobe" then
        if args[2] == "trial" then selectionOnly("colourprobe", toolColourTrial) else selectionOnly("colourprobe", toolColourProbe) end
      elseif tool == "strobes" then
        if args[2] == "probe" then selectionOnly("strobes", probeStrobeColour)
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
    report.tools = { "positions", "positions apply", "layouts", "layouts apply", "layouts dump", "groups", "groups apply", "stored", "gridprobe", "strobes", "strobes apply", "strobes probe", "timecode", "bumps", "bumps apply", "bumps probe", "recipes", "recipes apply", "tempo", "cuelit", "colourprobe", "colourprobe trial", "vdocolour", "vdocolour apply", "colourlines", "colourlines probe", "colourlines apply", "macros", "stuntgroups", "stuntgroups apply", "newbumps", "newbumps apply" }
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
