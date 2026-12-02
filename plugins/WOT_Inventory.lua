-- WOT_Inventory.lua  (grandMA3 onPC 2.5.1.1)  v0.1
--
-- Reads:   every data pool: groups, sequences/cues/parts/recipe lines, presets
--          (incl. preset recipes), MAtricks pool; the patch via the selection.
-- Changes: no show data. With GROUP_FIXTURES = true it selects each group in
--          the current data pool to read its fixtures and grid positions, which
--          CLEARS THE PROGRAMMER SELECTION (it asks first). Run it on a copy.
-- Writes:  gma3_library/ma3-show-tools/WOT_inventory_<timestamp>.json
--
-- Property names are verified in CLAUDE.md ("Verified object model"). Everything
-- else is captured generically (PropertyCount/PropertyName), so unknown objects
-- (groups, cues, parts, subfixtures) still get all their properties and a
-- per-class schema, which is what we need to write later plugins.

local GROUP_FIXTURES = true   -- select each group to read fixtures + grid x/y/z
local PRESET_DATA    = true   -- summarise GetPresetData() per preset (coverage)
local PRESET_SAMPLES = 3      -- presets whose GetPresetData() is written in full
local TRACE_PATTERN  = "RND"  -- print lines whose values match, to place the
                              -- "Could not resolve object address for RND ..." warnings
local YIELD_EVERY    = 50     -- objects between yields to keep the UI responsive
local OUT_DIR_NAME   = "ma3-show-tools"

------------------------------------------------------------------------------
-- helpers
------------------------------------------------------------------------------
local ROLE = nil
pcall(function() ROLE = Enums.Roles.Display end)   -- Get(h, prop, role) -> string

local warnings, counter = {}, 0
local function warn(fmt, ...)
  local msg = string.format(fmt, ...)
  warnings[#warnings + 1] = msg
  ErrPrintf("WOT_Inventory: %s", msg)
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

local function index(h)
  local ok, i = pcall(function() return h:Index() end)
  return ok and i or nil
end

local function addr(h)
  local ok, a = pcall(ToAddr, h, true)
  return ok and a or nil
end

-- Properties that are the same on every object or only say where it lives.
local NOISE = {
  IGNORENETWORK = true, STRUCTURELOCKED = true, SYSTEMLOCKED = true, LOCK = true,
  COUNT = true, USEREXPANDED = true, FADERENABLED = true, OWNED = true,
  DEPENDENCYEXPORT = true, MEMORYFOOTPRINT = true, GUID = true, PREVIEWCOPY = true,
  INITIALNAME = true, INITIALMATRICKS = true, MEMORYTYPE = true,
}

-- Defaults of a StandardRecipe line, from the verified dump
-- (venues/next/reports/recipe-property-dump.md). Lines only store what differs.
local LINE_DEFAULT = {
  HIDDEN = "No", NOTE = "", TAGS = "", ACTIVE = "No", HASANYMATRICKSDATA = "No",
  SHUFFLEMODE = "Auto", INVERTSTYLE = "Pan", PHASERTRANSFORM = "None",
  RELATIVEFADE = "Yes", RELATIVEDELAY = "Yes", RELATIVEPHASE = "Yes",
  RELATIVESPEED = "No", RELATIVE = "Yes", SPEEDMASTEROVERRIDE = "", DOSHUFFLE = "in:(s;)",
  MOVEGRIDCURSOR = "Append X", PRESERVEGRIDPOSITIONS = "No", SELECTIONDATA = "",
  TYPE = "Preset", USER = "", FEATUREGROUP = "", TRIGGER = "", PRESETMODE = "Selective",
  STOREDDATA = "", PRESETDATA = "", DIRECTPROGRAMMERCOOKING = "No",
  OWNNONCOOKEDDATAPRESENT = "No", MODE = "0", RECIPETEMPLATE = "No", PHASERSYNC = "",
  DEPENDENCIES = "", REFERENCES = "", MAXDEPTH = "0", CANCONVERTTOPHASERRECIPE = "",
  ACTION = "Pool Default", SELECTIONMODE = "Normal", FILTER = "", GENERATOR = "",
  SELECTIONFROMVALUE = "No",
}
for _, ax in ipairs({ "X", "Y", "Z" }) do
  for _, p in ipairs({ "", "BLOCK", "GROUP", "WINGS", "WIDTH", "SHUFFLE", "SHIFT" }) do
    LINE_DEFAULT[(p == "" and ax or ax .. p)] = "None"
  end
  for _, p in ipairs({ "INV", "INVB", "INVG", "INVW" }) do LINE_DEFAULT[ax .. p] = "No" end
  LINE_DEFAULT["INVERT" .. ax] = "No"
  LINE_DEFAULT["ALIGNRANGE" .. ax] = "No"
  for _, p in ipairs({ "FADE", "DELAY", "SPEED", "PHASE" }) do
    LINE_DEFAULT[p .. "FROM" .. ax] = "None"
    LINE_DEFAULT[p .. "TO" .. ax] = "None"
  end
  LINE_DEFAULT["SPEED" .. ax] = "60.00 BPM"
  LINE_DEFAULT["PHASE" .. ax] = " 0.00°"
  LINE_DEFAULT["FADE" .. ax]  = "0.00"
  LINE_DEFAULT["DELAY" .. ax] = "0.00"
end
-- Always written for a line, even when default (the rules engine reads them).
local LINE_ALWAYS = {
  SELECTION = true, PRESET = true, MATRICKS = true, VALUES = true, ENABLED = true,
  EMPTYLASTCOOKING = true, FAILEDCOOKEDPART = true, OWNDATAPRESENT = true,
  XGROUP = true, XWINGS = true, XBLOCK = true, XWIDTH = true,
  SPEEDX = true, PHASEX = true, FADEX = true, DELAYX = true,
}

-- Per-class schema: property names, types and read-only flags, once per class.
local schema = {}
local function recordSchema(h, cls)
  if schema[cls] then return end
  local list = {}
  local okN, n = pcall(function() return h:PropertyCount() end)
  if not okN or not n then schema[cls] = { error = "PropertyCount failed" }; return end
  for i = 0, n do                                   -- index base not documented
    local okName, name = pcall(function() return h:PropertyName(i) end)
    if okName and name and name ~= "" then
      local _, ptype = pcall(function() return h:PropertyType(i) end)
      local _, info  = pcall(function() return h:PropertyInfo(i) end)
      local ro = nil
      if type(info) == "table" then ro = info.ReadOnly end
      list[#list + 1] = { name = name, type = str(ptype), readOnly = ro }
    end
  end
  schema[cls] = { example = addr(h), propertyCount = n, properties = list }
end

-- All properties of h as strings. mode: "line" drops LINE_DEFAULT values,
-- "generic" drops empty and "None" values. NOISE is always dropped.
local function props(h, mode)
  local cls = class(h)
  recordSchema(h, cls)
  local out = {}
  local okN, n = pcall(function() return h:PropertyCount() end)
  if not okN or not n then return out end
  for i = 0, n do
    local okName, name = pcall(function() return h:PropertyName(i) end)
    if okName and name and name ~= "" and not NOISE[name] then
      local v = get(h, name)
      if v ~= nil then
        local keep
        if mode == "line" then
          keep = LINE_ALWAYS[name] or LINE_DEFAULT[name] == nil or LINE_DEFAULT[name] ~= v
        else
          keep = v ~= "" and v ~= "None"
        end
        if keep then out[name] = v end
      end
    end
  end
  return out
end

------------------------------------------------------------------------------
-- JSON (own encoder: stable key order, UTF-8 and NBSP kept as is)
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
    if next(v) == nil then buf[#buf + 1] = isArray(v) and "[]" or "{}"; return end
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

-- Depth-limited copy of an unknown Lua table (for GetPresetData samples).
local function sample(v, depth, maxItems)
  if type(v) ~= "table" then
    if type(v) == "userdata" then return str(v) end
    return v
  end
  if depth <= 0 then return "<table>" end
  local out, n = {}, 0
  for k, x in pairs(v) do
    n = n + 1
    if n > maxItems then out["…"] = "truncated"; break end
    out[tostring(k)] = sample(x, depth - 1, maxItems)
  end
  return out
end

------------------------------------------------------------------------------
-- sections
------------------------------------------------------------------------------
local inv = { lines = {}, sequences = {}, groups = {}, presetPools = {},
              matricks = {}, subfixtures = {}, presetDataSamples = {} }

local function addLine(h, owner)
  local id = #inv.lines + 1
  local p = props(h, "line")
  local line = { id = id, class = class(h), name = str(h.name), index = index(h),
                 owner = owner, props = p }
  inv.lines[id] = line
  if TRACE_PATTERN then
    for k, v in pairs(p) do
      if tostring(v):find(TRACE_PATTERN, 1, true) then
        Printf("WOT_Inventory trace line %d %s: %s = %s", id, owner, k, v)
        break
      end
    end
  end
  breathe()
  return id
end

local function isRecipe(h) return class(h):find("Recipe", 1, true) ~= nil end

local function scanSequences(dp, dpName)
  for _, seq in ipairs(children(dp.Sequences)) do
    local s = { dataPool = dpName, no = get(seq, "No"), name = str(seq.name),
                props = props(seq, "generic"), cues = {} }
    for _, cue in ipairs(children(seq)) do
      local c = { no = get(cue, "No"), name = str(cue.name), index = index(cue),
                  class = class(cue), props = props(cue, "generic"), parts = {} }
      for _, part in ipairs(children(cue)) do
        local pt = { index = index(part), name = str(part.name), class = class(part),
                     props = props(part, "generic"), lines = {}, otherChildren = {} }
        local owner = string.format("%s/Seq %s '%s'/Cue %s/Part %s", dpName,
          tostring(s.no), tostring(s.name), tostring(c.no), tostring(pt.index))
        for _, ch in ipairs(children(part)) do
          if isRecipe(ch) then
            pt.lines[#pt.lines + 1] = addLine(ch, owner)
          else
            local k = class(ch)
            pt.otherChildren[k] = (pt.otherChildren[k] or 0) + 1
          end
        end
        c.parts[#c.parts + 1] = pt
        breathe()
      end
      s.cues[#s.cues + 1] = c
    end
    inv.sequences[#inv.sequences + 1] = s
  end
end

local presetDataCount = 0
local function presetCoverage(preset)
  local ok, data = pcall(GetPresetData, preset, false, true)
  if not ok then return { error = tostring(data) } end
  if type(data) ~= "table" then return { type = type(data) } end
  local keys, n = {}, 0
  for k in pairs(data) do
    n = n + 1
    if n <= 200 then keys[#keys + 1] = tostring(k) end
  end
  table.sort(keys)
  if n > 0 and presetDataCount < PRESET_SAMPLES then
    presetDataCount = presetDataCount + 1
    inv.presetDataSamples[#inv.presetDataSamples + 1] =
      { preset = addr(preset), data = sample(data, 5, 40) }
  end
  return { topLevelCount = n, topLevelKeys = keys }
end

local function scanPresets(dp, dpName)
  for _, pool in ipairs(children(dp.PresetPools)) do
    local pl = { dataPool = dpName, name = str(pool.name), index = index(pool), presets = {} }
    for _, preset in ipairs(children(pool)) do
      local pr = { no = get(preset, "No"), name = str(preset.name), class = class(preset),
                   props = props(preset, "generic"), lines = {} }
      local owner = string.format("%s/Preset %s.%s '%s'", dpName, tostring(pl.name),
        tostring(pr.no), tostring(pr.name))
      for _, ch in ipairs(children(preset)) do
        if isRecipe(ch) then pr.lines[#pr.lines + 1] = addLine(ch, owner) end
      end
      if PRESET_DATA then pr.coverage = presetCoverage(preset) end
      pl.presets[#pl.presets + 1] = pr
      breathe()
    end
    inv.presetPools[#inv.presetPools + 1] = pl
  end
end

local function scanMAtricks(dp, dpName)
  for _, m in ipairs(children(dp.MAtricks)) do
    inv.matricks[#inv.matricks + 1] = { dataPool = dpName, no = get(m, "No"),
      name = str(m.name), class = class(m), props = props(m, "line") }
    breathe()
  end
end

local function readSelection()
  local list = {}
  local okF, idx, x, y, z = pcall(SelectionFirst)
  if not okF then return nil, tostring(idx) end
  local guard = 0
  while idx and guard < 5000 do
    list[#list + 1] = { subfixture = idx, x = x, y = y, z = z }
    if not inv.subfixtures[tostring(idx)] then
      local okS, sf = pcall(GetSubfixture, idx)
      if okS and sf then
        inv.subfixtures[tostring(idx)] = { name = str(sf.name), address = addr(sf),
          class = class(sf), props = props(sf, "generic") }
      end
    end
    local okN, nidx, nx, ny, nz = pcall(SelectionNext, idx)
    if not okN then break end
    idx, x, y, z = nidx, nx, ny, nz
    guard = guard + 1
  end
  return list
end

local function scanGroups(dp, dpName, select)
  for _, g in ipairs(children(dp.Groups)) do
    local gr = { dataPool = dpName, no = get(g, "No"), name = str(g.name),
                 class = class(g), props = props(g, "generic") }
    if select then
      Cmd("ClearSelection")
      -- Cmd() treats its first argument as a format string, so escape '%'.
      local cmd = string.format('Group "%s"', tostring(g.name)):gsub("%%", "%%%%")
      local res = Cmd(cmd)
      gr.selectResult = res
      local list, err = readSelection()
      gr.fixtures = list
      if err then warn("selection read failed for group '%s': %s", tostring(g.name), err) end
    end
    inv.groups[#inv.groups + 1] = gr
    breathe()
  end
  if select then Cmd("ClearSelection") end
end

------------------------------------------------------------------------------
-- main
------------------------------------------------------------------------------
local function outPath()
  local okP, base = pcall(GetPath, Enums.PathType.Library)
  if not okP or not base then base = "" end
  local dir = base .. "/" .. OUT_DIR_NAME
  pcall(CreateDirectoryRecursive, dir)
  local okT, stamp = pcall(os.date, "%Y%m%d_%H%M%S")
  return dir .. "/WOT_inventory_" .. ((okT and stamp) or "run") .. ".json"
end

local function main()
  local current = DataPool()
  local currentName = str(current.name)
  Printf("WOT_Inventory v0.1: current data pool '%s'", tostring(currentName))

  local select = GROUP_FIXTURES
  if select then
    local okC, yes = pcall(Confirm, "WOT_Inventory",
      "Read group fixtures and grid positions?\nThis selects each group and clears the programmer selection.\nNo = skip fixture lists.")
    select = okC and yes == true
  end

  local prog = nil
  pcall(function() prog = StartProgress("WOT_Inventory") end)
  local function step(text)
    Printf("WOT_Inventory: %s", text)
    if prog then pcall(SetProgressText, prog, text) end
  end

  local pools = {}
  local okD, dps = pcall(function() return children(ShowData().DataPools) end)
  if okD and #dps > 0 then pools = dps else pools = { current } end

  for _, dp in ipairs(pools) do
    local name = str(dp.name)
    local isCurrent = (name == currentName)
    step("data pool '" .. tostring(name) .. "': groups");    scanGroups(dp, name, select and isCurrent)
    step("data pool '" .. tostring(name) .. "': MAtricks");  scanMAtricks(dp, name)
    step("data pool '" .. tostring(name) .. "': sequences"); scanSequences(dp, name)
    step("data pool '" .. tostring(name) .. "': presets");   scanPresets(dp, name)
  end
  if select and #pools > 1 then
    warn("group fixture lists were read for the current data pool '%s' only", tostring(currentName))
  end

  local okV, ver = pcall(Version)
  local okT, now = pcall(os.date, "%Y-%m-%d %H:%M:%S")
  local report = {
    plugin = "WOT_Inventory", pluginVersion = "0.1",
    software = okV and ver or nil, created = okT and now or nil,
    currentDataPool = currentName, groupFixturesRead = select,
    counts = { groups = #inv.groups, sequences = #inv.sequences, lines = #inv.lines,
               presetPools = #inv.presetPools, matricks = #inv.matricks },
    warnings = warnings, schema = schema,
    groups = inv.groups, subfixtures = inv.subfixtures, matricks = inv.matricks,
    sequences = inv.sequences, presetPools = inv.presetPools, lines = inv.lines,
    presetDataSamples = inv.presetDataSamples,
  }

  step("writing JSON")
  local buf = {}
  encode(report, buf, 0)
  local file = outPath()
  local f = io.open(file, "w")
  if f then
    f:write(table.concat(buf))
    f:close()
    Printf("WOT_Inventory: JSON written: %s", file)
  else
    ErrPrintf("WOT_Inventory: could not write %s", file)
  end
  if prog then pcall(StopProgress, prog) end
  Printf("WOT_Inventory done: %d groups, %d sequences, %d recipe lines, %d MAtricks, %d warnings.",
    #inv.groups, #inv.sequences, #inv.lines, #inv.matricks, #warnings)
end

return main
