-- WOT_Tools.lua  (grandMA3 onPC 2.5.1.1)  v0.2.1
--
-- One plugin for the WOT show tools. The plugin argument picks the tool, so a new tool
-- only needs a file update and ReloadAllPlugins, not a new import into the plugin pool:
--   Plugin "WOT_Tools"                      help: reports the argument it received
--   Plugin "WOT_Tools" "positions"          dry run: current vs target 3D position per fixture and
--                                           per scene object (stage deck, truss: no FID, by name)
--   Plugin "WOT_Tools" "positions apply"    sets PosX/Y/Z, RotX/Y/Z (and ScaleX/Y/Z for objects)
--                                           under one undo (asks first)
--   Plugin "WOT_Tools" "layouts"            read only: the Layout pool and the Plugin pool
--   Plugin "WOT_Tools" "stored"             read only: fixtures with stored values per cue part
--
-- Rules (CLAUDE.md): dry run by default; changes run under one undo, so one oops reverts
-- the run; every run writes gma3_library/ma3-show-tools/WOT_tools_<tool>_<stamp>.json.
-- "positions" (dry run) sends no-op Sets to check the command syntax before any apply: PosY
-- to its current value on one fixture, and for scene objects one Set per address form (a
-- value only that object has, set to itself) until a form passes. A form that hits another
-- object is set back at once. The apply compares every fixture and object before and after,
-- and warns about anything that changed without being a target.
-- "stored" runs SelFix on each cue part with stored values. That changes the programmer
-- selection; it clears the selection at the end. Run it on a copy.
-- GENERATED blocks come from venues/<venue>/rules.yaml via tools/rig.py. Don't edit them by hand.

local VERSION = "0.2.1"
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
  { fid = 203, x = -4.706, y = -3, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 1
  { fid = 204, x = 0, y = -3, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 9
  { fid = 205, x = 4.706, y = -3, z = 0.85, rx = 180, ry = 0, rz = 180 },  -- SPOT FLOOR col 17
  { fid = 206, x = 0.588, y = -3, z = 0.85, rx = 180, ry = 0, rz = 180, dummy = true },  -- SPOT FLOOR col 10
  { fid = 301, x = -4.706, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 1
  { fid = 302, x = 0, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 9
  { fid = 303, x = 4.706, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180 },  -- STROBE RISER col 17
  { fid = 304, x = -2.353, y = -3, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 5
  { fid = 305, x = 2.353, y = -3, z = 0.9, rx = 90, ry = 0, rz = 180 },  -- STROBE FLOOR col 13
  { fid = 306, x = 0.588, y = -1, z = 1.9, rx = 90, ry = 0, rz = 180, dummy = true },  -- STROBE RISER col 10
  { fid = 401, x = -3.529, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 3
  { fid = 402, x = -1.176, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 7
  { fid = 403, x = 1.176, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 11
  { fid = 404, x = 3.529, y = 0, z = 6.1, rx = -90, ry = 0, rz = 0 },  -- BLINDER LX col 15
  { fid = 405, x = -3.529, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 3
  { fid = 406, x = -1.176, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 7
  { fid = 407, x = 1.176, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 11
  { fid = 408, x = 3.529, y = -1, z = 2.75, rx = -90, ry = 0, rz = 0 },  -- BLINDER RISER col 15
  { fid = 409, x = -3.529, y = -3, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 3
  { fid = 410, x = -1.176, y = -3, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 7
  { fid = 411, x = 1.176, y = -3, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 11
  { fid = 412, x = 3.529, y = -3, z = 1.5, rx = -90, ry = 0, rz = 0 },  -- BLINDER FLOOR col 15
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

-- The property whose current value on h no other patch fixture or object shares.
local function uniqueProp(h, snap)
  local mine = nil
  for _, s in pairs(snap) do if s.h == h then mine = s; break end end
  if not mine then return nil end
  for _, p in ipairs(ALL_PROPS) do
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

-- Syntax check for one object address: Set the property whose value only h has to the
-- value it already has, under its own undo. If the address resolves to h, nothing changes.
-- If it resolves to another object, that object changes; it is set back at once through
-- the same address, and the check fails.
local function probeObject(h, form, address)
  local c = { form = form, address = address }
  local okF, r = pcall(FromAddr, address)
  if okF and r then c.fromAddr, c.fromAddrIsTarget = str(r.name), (r == h)
  else c.fromAddr = okF and "nil" or ("error: " .. tostring(r)) end
  local before = snapshot()
  local p, value = uniqueProp(h, before)
  if not p then c.skipped = "no property value unique to the object"; return c end
  c.command = string.format('Set %s Property "%s" "%s"', address, p.prop, string.format(p.fmt, value))
  local u = CreateUndo("WOT positions syntax check")
  c.result = run(c.command, u)
  c.ok = isOk(c.result)
  local others = {}
  for _, ch in ipairs(changedSince(before, snapshot())) do
    if ch.h ~= h then
      others[#others + 1] = ch.name
      local old = number(ch.before[p.read])
      if old and ch.before[p.read] ~= ch.after[p.read] then
        run(string.format('Set %s Property "%s" "%s"', address, p.prop, string.format(p.fmt, old)), u)
      end
    end
  end
  if #others > 0 then
    c.others = others
    c.restored = true
    for _, ch in ipairs(changedSince(before, snapshot())) do
      if ch.h ~= h then c.restored = false end
    end
  end
  pcall(CloseUndo, u)
  c.pass = c.ok and #others == 0
  return c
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
  local okC, yes = pcall(Confirm, "WOT_Tools: positions",
    string.format("Set 3D positions for %d fixtures and %d scene objects (venue %s)?\nOne undo: oops reverts all of it.",
      fixChanges, nObj, tostring(VENUE)))
  if not (okC and yes == true) then report.cancelled = true; note("cancelled"); return end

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
