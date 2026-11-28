local h = ...

local function load()
  return h.load({ "Core/Util.lua", "Core/Theme.lua" })
end

h.test("theme has the three skins, no Gilded", function()
  local Theme = load().Theme
  h.eq(Theme.skins.gilded, nil)
  h.eq(Theme.skinOrder, { "classic", "forge", "slate" })
  for _, id in ipairs({ "classic", "forge", "slate" }) do
    h.eq(type(Theme.skins[id]), "table", id)
    h.eq(Theme.skins[id].id, id)
  end
end)

h.test("every skin picks valid parts", function()
  local Theme = load().Theme
  for id, skin in pairs(Theme.skins) do
    for part, list in pairs(Theme.skinParts) do
      local found = false
      for _, v in ipairs(list) do if v == skin[part] then found = true end end
      h.eq(found, true, id .. "." .. part)
    end
  end
end)

h.test("no Gilded textures or dotted lines", function()
  local Theme = load().Theme
  h.eq(Theme.textures.skinStud, nil)
  h.eq(Theme.textures.skinDotted, nil)
  h.eq(Theme.skinParts.lines, { "gold", "groove", "plain" })
end)

h.test("setStyle accepts known values only", function()
  local Theme = load().Theme
  h.eq(Theme.setStyle("border", "bevel"), true)
  h.eq(Theme.style.border, "bevel")
  h.eq(Theme.setStyle("border", "nope"), false)
  h.eq(Theme.setStyle("unknown", "x"), false)
  h.eq(Theme.style.border, "bevel")
end)

h.test("color helpers round-trip", function()
  local Theme = load().Theme
  local r, g, b = Theme.hexToRGB("#ff8000")
  h.near(r, 1)
  h.near(b, 0)
  h.eq(Theme.colorToHex({ r, g, b }), "ff8000")
  h.eq(Theme.hexToRGB("zz"), nil)
  h.eq(Theme.scaleColor({ 0.5, 0.5, 0.5, 0.3 }, 3)[1], 1)
end)

h.test("body text is readable on the panel", function()
  local Theme = load().Theme
  local c, p = Theme.colors.ink, Theme.colors.panelTint
  h.eq(Theme.contrast(c[1], c[2], c[3], p[1], p[2], p[3]) >= 7, true)
end)

h.test("snap distance lives in Theme.sizes", function()
  local Theme = load().Theme
  h.eq(Theme.sizes.snapDistance, 8)
  h.eq(Theme.sizes.gridSnapDistance, nil)
end)

h.test("every Theme texture file exists", function()
  local Theme = load().Theme
  local paths = {}
  local function walk(t)
    for _, v in pairs(t) do
      if type(v) == "table" then walk(v)
      elseif type(v) == "string" and v:find("Interface\\AddOns\\", 1, true) then paths[#paths + 1] = v end
    end
  end
  walk(Theme)
  h.eq(#paths > 0, true, "addon textures listed")
  for _, path in ipairs(paths) do
    local rel = path:match("^Interface\\AddOns\\AnotherBars\\(.+)$")
    h.eq(rel ~= nil, true, path .. " is under AnotherBars")
    local f = rel and io.open("AnotherBars/" .. rel:gsub("\\", "/") .. ".tga", "rb")
    h.eq(f ~= nil, true, path .. " exists")
    if f then f:close() end
  end
end)

h.test("no unit frame parts left in Theme", function()
  local Theme = load().Theme
  h.eq(Theme.unitColors, nil)
  h.eq(Theme.sizes.unit, nil)
end)
