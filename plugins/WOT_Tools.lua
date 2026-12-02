-- WOT_Tools.lua  (grandMA3 onPC 2.5.1.1)  v0.1.2
--
-- One plugin for the WOT show tools. The plugin argument picks the tool, so a new tool
-- only needs a file update and ReloadAllPlugins, not a new import into the plugin pool:
--   Plugin "WOT_Tools"                      help: reports the argument it received
--   Plugin "WOT_Tools" "positions"          dry run: current vs target 3D position per fixture
--   Plugin "WOT_Tools" "positions apply"    sets PosX/Y/Z and RotX/Y/Z under one undo (asks first)
--   Plugin "WOT_Tools" "layouts"            read only: the Layout pool and the Plugin pool
--   Plugin "WOT_Tools" "stored"             read only: fixtures with stored values per cue part
--
-- Rules (CLAUDE.md): dry run by default; changes run under one undo, so one oops reverts
-- the run; every run writes gma3_library/ma3-show-tools/WOT_tools_<tool>_<stamp>.json.
-- "positions" (dry run) sends one no-op Set (a dummy's PosY to its current value) to check
-- the command syntax before any apply.
-- "stored" runs SelFix on each cue part with stored values. That changes the programmer
-- selection; it clears the selection at the end. Run it on a copy.
-- GENERATED blocks come from venues/<venue>/rules.yaml via tools/rig.py. Don't edit them by hand.

local VERSION = "0.1.2"
local OUT_DIR_NAME = "ma3-show-tools"
local YIELD_EVERY = 25

-- BEGIN GENERATED: positions (tools/rig.py lua venues/stavanger/rules.yaml)
local VENUE = "stavanger"
local POSITIONS = {
  { fid = 101, x = -3.15, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 2
  { fid = 102, x = -2.25, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 4
  { fid = 103, x = -1.35, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 6
  { fid = 104, x = -0.45, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 8
  { fid = 105, x = 0.45, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 10
  { fid = 106, x = 1.35, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 12
  { fid = 107, x = 2.25, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 14
  { fid = 108, x = 3.15, y = 0, z = 5.8, rx = 0, ry = 0, rz = 180 },  -- WASH LX col 16
  { fid = 201, x = -1.8, y = 0, z = 1.8, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 5
  { fid = 202, x = 1.8, y = 0, z = 1.8, rx = 180, ry = 0, rz = 180 },  -- SPOT RISER col 13
  { fid = 203, x = -3.6, y = 0, z = 0.8, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 1
  { fid = 204, x = 0, y = 0, z = 0.8, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 9
  { fid = 205, x = 3.6, y = 0, z = 0.8, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 17
  { fid = 206, x = 0.45, y = 0, z = 0.8, rx = 180, ry = 0, rz = 180, dummy = true },  -- SPOT FLOOR col 10
  { fid = 301, x = -3.6, y = 0, z = 1.8, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 1
  { fid = 302, x = 0, y = 0, z = 1.8, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 9
  { fid = 303, x = 3.6, y = 0, z = 1.8, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 17
  { fid = 304, x = -1.8, y = 0, z = 0.8, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 5
  { fid = 305, x = 1.8, y = 0, z = 0.8, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 13
  { fid = 306, x = 0.45, y = 0, z = 1.8, rx = 90, ry = 0, rz = 180, dummy = true },  -- STROBE RISER col 10
  { fid = 401, x = -2.7, y = 0, z = 6.2, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 3
  { fid = 402, x = -0.9, y = 0, z = 6.2, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 7
  { fid = 403, x = 0.9, y = 0, z = 6.2, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 11
  { fid = 404, x = 2.7, y = 0, z = 6.2, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 15
  { fid = 405, x = -2.7, y = 0, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 3
  { fid = 406, x = -0.9, y = 0, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 7
  { fid = 407, x = 0.9, y = 0, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 11
  { fid = 408, x = 2.7, y = 0, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 15
  { fid = 409, x = -2.7, y = 0, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 3
  { fid = 410, x = -0.9, y = 0, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 7
  { fid = 411, x = 0.9, y = 0, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 11
  { fid = 412, x = 2.7, y = 0, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 15
}
-- END GENERATED: positions

-- Command form for fixture properties. The dry run checks it before any apply.
local SET_FMT = 'Set Fixture %d Property "%s" "%s"'
local PROPS = {
  { key = "x",  prop = "PosX", read = "POSX", tol = 0.005, fmt = "%.3f" },
  { key = "y",  prop = "PosY", read = "POSY", tol = 0.005, fmt = "%.3f" },
  { key = "z",  prop = "PosZ", read = "POSZ", tol = 0.005, fmt = "%.3f" },
  { key = "rx", prop = "RotX", read = "ROTX", tol = 0.05,  fmt = "%.2f", angle = true },
  { key = "ry", prop = "RotY", read = "ROTY", tol = 0.05,  fmt = "%.2f", angle = true },
  { key = "rz", prop = "RotZ", read = "ROTZ", tol = 0.05,  fmt = "%.2f", angle = true },
}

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

-- Cmd() treats its first argument as a format string, so escape '%'.
local function run(command, undo)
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
-- tool: positions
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

local function readPos(h)
  local cur = {}
  for _, p in ipairs(PROPS) do cur[p.key] = number(get(h, p.read)) end
  return cur
end

local function toolPositions(apply)
  report.venue = VENUE
  local map = patchMap()
  local rows, changes = {}, 0
  for _, t in ipairs(POSITIONS) do
    local row = { fid = t.fid, dummy = t.dummy or nil,
                  target = { x = t.x, y = t.y, z = t.z, rx = t.rx, ry = t.ry, rz = t.rz } }
    local h = map[t.fid]
    if not h then
      row.error = "fixture not found"
      warn("Fixture %d not found in the patch", t.fid)
    else
      row.name = str(h.name)
      row.before = readPos(h)
      row.change = {}
      for _, p in ipairs(PROPS) do
        if differs(p, row.before[p.key], t[p.key]) then row.change[#row.change + 1] = p.prop end
      end
      if #row.change > 0 then changes = changes + 1 end
    end
    rows[#rows + 1] = row
    breathe()
  end
  report.fixtures = rows
  report.fixturesToChange = changes
  note("%d of %d fixtures differ from the targets", changes, #POSITIONS)

  -- Syntax check: set a dummy's PosY to the value it already has (no change).
  local probe = nil
  for _, t in ipairs(POSITIONS) do if t.dummy and map[t.fid] then probe = t; break end end
  if not probe then for _, t in ipairs(POSITIONS) do if map[t.fid] then probe = t; break end end end
  report.syntaxOk = false
  if probe then
    local h = map[probe.fid]
    local nameBefore, yBefore = str(h.name), get(h, "POSY")
    local command = string.format(SET_FMT, probe.fid, "PosY", string.format("%.3f", number(yBefore) or 0))
    local probeUndo = CreateUndo("WOT positions syntax check")
    local res = run(command, probeUndo)
    pcall(CloseUndo, probeUndo)
    local nameAfter, yAfter = str(h.name), get(h, "POSY")
    report.syntaxCheck = { command = command, result = res, posYBefore = yBefore, posYAfter = yAfter,
                           nameBefore = nameBefore, nameAfter = nameAfter }
    report.syntaxOk = isOk(res) and (nameAfter == nameBefore)
    note("syntax check: %s -> %s", command, res)
  end

  if not apply then
    note("dry run: nothing changed. 'positions apply' sets the targets.")
    return
  end
  if not report.syntaxOk then
    warn("not applying: the syntax check failed")
    return
  end
  if changes == 0 then note("nothing to apply"); return end
  local okC, yes = pcall(Confirm, "WOT_Tools: positions",
    string.format("Set 3D positions and rotations for %d fixtures (venue %s)?\nOne undo: oops reverts all of it.",
      changes, tostring(VENUE)))
  if not (okC and yes == true) then report.cancelled = true; note("cancelled"); return end

  local undo = CreateUndo("WOT positions " .. tostring(VENUE))
  local sent, failed = 0, 0
  for _, row in ipairs(rows) do
    if row.change and #row.change > 0 then
      row.results = {}
      for _, p in ipairs(PROPS) do
        local want = row.target[p.key]
        if differs(p, row.before[p.key], want) then
          local command = string.format(SET_FMT, row.fid, p.prop, string.format(p.fmt, want))
          local res = run(command, undo)
          row.results[p.prop] = res
          sent = sent + 1
          if not isOk(res) then failed = failed + 1 end
          breathe()
        end
      end
    end
  end
  pcall(CloseUndo, undo)

  local mismatches = 0
  for _, row in ipairs(rows) do
    local h = map[row.fid]
    if h then
      row.after = readPos(h)
      for _, p in ipairs(PROPS) do
        if differs(p, row.after[p.key], row.target[p.key]) then
          mismatches = mismatches + 1
          row.mismatch = row.mismatch or {}
          row.mismatch[#row.mismatch + 1] = p.prop
        end
      end
    end
  end
  report.applied = { commands = sent, failed = failed, mismatches = mismatches }
  note("applied: %d commands, %d failed, %d values still differ", sent, failed, mismatches)
end

------------------------------------------------------------------------------
-- tool: layouts (read only)
------------------------------------------------------------------------------
local function toolLayouts()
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

local function toolStored()
  report.parts = {}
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
            report.parts[#report.parts + 1] = rec
            breathe()
          end
        end
      end
    end
  end
  run("ClearSelection")
  note("%d cue parts with stored values", #report.parts)
end

------------------------------------------------------------------------------
-- main
------------------------------------------------------------------------------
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

  if tool == "positions" then toolPositions(apply)
  elseif tool == "layouts" then toolLayouts()
  elseif tool == "stored" then toolStored()
  else
    tool = "help"
    report.tools = { "positions", "positions apply", "layouts", "stored" }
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
