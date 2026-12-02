-- WOT_RecipeReport.lua  (grandMA3 2.5, read-only)
-- Lists every recipe line in sequences and presets of the current data pool,
-- with group, preset, MAtricks and Group/Wings/Block values, and writes a CSV.
-- Changes nothing in the show. Run it in onPC on a copy.
--
-- Install: Plugins pool -> new plugin -> edit -> Lua component -> paste this code.
-- Run: tap the plugin. Output: System Monitor + WOT_recipe_report.csv in the library folder.

local PROPS = {           -- candidate property names; the ones that exist get reported
  "Selection", "Values", "MAtricks", "Filter",
  "XBlock", "XGroup", "XWings", "XWidth",
  "YBlock", "YGroup", "YWings", "YWidth",
  "Fade", "Delay", "Speed", "Phase",
}

local function get(h, prop)
  local ok, v = pcall(function() return h:Get(prop) end)
  if not ok or v == nil then return "" end
  if type(v) == "userdata" then            -- object reference (group, preset, MAtricks)
    local ok2, n = pcall(function() return v.name end)
    return ok2 and tostring(n) or tostring(v)
  end
  return tostring(v)
end

local function children(h)
  local ok, c = pcall(function() return h:Children() end)
  return (ok and c) or {}
end

local function class(h)
  local ok, c = pcall(function() return h:GetClass() end)
  return ok and tostring(c) or "?"
end

local function csvq(s)
  s = tostring(s or "")
  if s:find('[,"]') then s = '"' .. s:gsub('"', '""') .. '"' end
  return s
end

local rows, dumped, count = {}, false, { seq = 0, line = 0, preset = 0 }

local function addLine(where, h)
  local r = { csvq(where), csvq(class(h)), csvq(h.name) }
  for _, p in ipairs(PROPS) do r[#r + 1] = csvq(get(h, p)) end
  rows[#rows + 1] = table.concat(r, ",")
  count.line = count.line + 1
  if not dumped then                        -- print every property of one recipe line once
    dumped = true
    Printf("=== Property dump of first recipe line (%s) ===", where)
    pcall(function() h:Dump() end)
  end
end

local function isRecipe(h)
  return class(h):find("Recipe") ~= nil
end

local function main()
  local dp = DataPool()
  Printf("WOT recipe report: data pool '%s'", tostring(dp.name))

  -- 1. Sequences -> cues -> parts -> recipe lines
  for _, seq in ipairs(children(dp.Sequences)) do
    count.seq = count.seq + 1
    for _, cue in ipairs(children(seq)) do
      for _, part in ipairs(children(cue)) do
        for _, line in ipairs(children(part)) do
          if isRecipe(line) then
            addLine(string.format("Seq %s '%s' / Cue %s / Part %s",
              get(seq, "No"), tostring(seq.name), get(cue, "No"), get(part, "No")), line)
          end
        end
      end
    end
  end

  -- 2. Preset recipes (e.g. the 'Sine XGroup 3' phaser presets)
  for _, pool in ipairs(children(dp.PresetPools)) do
    for _, preset in ipairs(children(pool)) do
      for _, line in ipairs(children(preset)) do
        if isRecipe(line) then
          count.preset = count.preset + 1
          addLine(string.format("Preset %s '%s' / '%s'",
            tostring(pool.name), get(preset, "No"), tostring(preset.name)), line)
        end
      end
    end
  end

  -- 3. MAtricks pool objects
  Printf("=== MAtricks pool ===")
  local firstM = true
  for _, m in ipairs(children(dp.MAtricks)) do
    Printf("MAtricks '%s': XBlock=%s XGroup=%s XWings=%s XWidth=%s",
      tostring(m.name), get(m, "XBlock"), get(m, "XGroup"), get(m, "XWings"), get(m, "XWidth"))
    if firstM then firstM = false; pcall(function() m:Dump() end) end
  end

  -- 4. Write CSV
  local header = { "Where", "Class", "Name" }
  for _, p in ipairs(PROPS) do header[#header + 1] = p end
  local okPath, path = pcall(function() return GetPath(Enums.PathType.Library) end)
  if not okPath or not path then path = "" end
  local file = path .. "/WOT_recipe_report.csv"
  local f = io.open(file, "w")
  if f then
    f:write(table.concat(header, ","), "\n", table.concat(rows, "\n"), "\n")
    f:close()
    Printf("CSV written: %s", file)
  else
    ErrPrintf("Could not write %s - copy the System Monitor output instead", file)
    for _, r in ipairs(rows) do Printf(r) end
  end

  Printf("Done: %d sequences, %d recipe lines (%d in presets).", count.seq, count.line, count.preset)
end

return main
