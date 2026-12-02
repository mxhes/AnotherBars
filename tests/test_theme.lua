local h = ...

local function load()
  return h.load({ "Core/Util.lua", "Core/Theme.lua" })
end

h.test("theme has the five skins, Modern first, no Gilded", function()
  local Theme = load().Theme
  h.eq(Theme.skins.gilded, nil)
  h.eq(Theme.skinOrder, { "modern", "classic", "forge", "slate", "blizzard" })
  for _, id in ipairs(Theme.skinOrder) do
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
    local file = rel and rel:gsub("\\", "/")
    if file and not file:find("%.%w+$") then file = file .. ".tga" end
    local f = file and io.open("AnotherBars/" .. file, "rb")
    h.eq(f ~= nil, true, path .. " exists")
    if f then f:close() end
  end
end)

h.test("no unit frame parts left in Theme", function()
  local Theme = load().Theme
  h.eq(Theme.unitColors, nil)
  h.eq(Theme.sizes.unit, nil)
end)

local function hex(T, c) return T.colorToHex(c) end

h.test("Modern: rounded edge, 2 px ring, flat, plain, Polaris, Inter", function()
  local T = load().Theme
  local m = T.skins.modern
  h.eq(m.label, "Modern")
  h.eq(m.border, "rounded")
  h.eq(m.buttons, "flat")
  h.eq(m.lines, "plain")
  h.eq(T.ringShades(m), { 1, 1 })
  h.eq(T.colorsOf(m), T.palettes.polaris)
  h.eq(T.fontOf(m), T.fontFiles.inter)
  h.eq(T.fontOf(m):find("Inter%-Regular%.ttf$") ~= nil, true)
  local spec = T.backdropSpec("rounded")
  h.eq(spec.edgeFile, T.textures.skinRounded)
  h.eq(spec.edgeSize, 8)
  h.eq(spec.insets.left, 1)
end)

h.test("Polaris values", function()
  local T = load().Theme
  local P = T.palettes.polaris
  local want = { panelTint = "1c2234", panelBorder = "3a4566", gold = "e6ba66", goldLine = "5f6f99",
    divider = "2e3650", hint = "9aa8bd", buttonFill = "232a40", buttonEdge = "2e3650",
    buttonEdgeHover = "80d1ff", inputFill = "161b2a", tipTitle = "e6ba66", tipLabel = "ccbd9e",
    glow = "e6ba66", hoverFill = "80d1ff" }
  for k, v in pairs(want) do h.eq(hex(T, P[k]), v, k) end
  h.eq(P.hoverFill[4], 0.16)
  for k in pairs(T.colors) do h.eq(type(P[k]), "table", k) end
end)

h.test("leather keeps the old look; the other skins are leather and the game font", function()
  local T = load().Theme
  local C = T.colors
  h.eq(C.glow, { 1.00, 0.82, 0.20, 1 })
  h.eq(C.hoverFill, { 1, 0.9, 0.59, 0.16 })
  h.eq(C.buttonEdgeHover, C.goldLine)
  for _, id in ipairs({ "classic", "forge", "slate" }) do
    h.eq(T.colorsOf(T.skins[id]), C, id)
    h.eq(T.fontOf(T.skins[id]), T.fontFiles.game, id)
  end
  h.eq(T.colorsOf(nil), C)
  h.eq(T.colorsOf({ palette = "nope" }), C)
  h.eq(T.fontOf(nil), T.fontFiles.game)
  h.eq(T.fonts.file, T.fontFiles.game)
  h.eq(T.ringShades(T.skins.classic), T.ringRoundShades)
  h.eq(T.ringShades(T.skins.slate), { T.skinScales.edgeDark, 1 })
  h.eq(T.ringShades(nil), T.ringRoundShades)
end)

h.test("Polaris is its own table", function()
  local T = load().Theme
  T.setColor("panelTint", "ff0000")
  h.eq(hex(T, T.palettes.polaris.panelTint), "1c2234")
end)

h.test("Polaris texts are readable on its panel", function()
  local T = load().Theme
  local P = T.palettes.polaris
  for _, k in ipairs({ "ink", "gold", "hint", "tipLabel" }) do
    local c = P[k]
    h.eq(T.contrast(c[1], c[2], c[3], P.panelTint[1], P.panelTint[2], P.panelTint[3]) >= T.MIN_TEXT_CONTRAST, true, k)
  end
end)

h.test("the Blizzard skin and palette", function()
  local T = load().Theme
  local s = T.skins.blizzard
  h.eq(s.label, "Blizzard"); h.eq(s.native, true); h.eq(s.palette, "blizzard")
  h.eq(s.font, T.fontFiles.game)
  h.eq(T.skinOrder[#T.skinOrder], "blizzard")
  local C = T.colorsOf(s)
  h.eq(T.colorToHex(C.panelTint), "1a1612"); h.eq(C.panelTint[4], 0.92)
  h.eq(T.colorToHex(C.panelBorder), "8c6b3e"); h.eq(T.colorToHex(C.gold), "e6c35c")
  h.eq(T.colorToHex(C.goldLine), "c9a24a"); h.eq(T.colorToHex(C.glow), "ffd100")
  h.eq(T.colorToHex(C.hint), "9a948a"); h.eq(T.colorToHex(C.buttonFill), "8a2b12")
  h.eq(T.colorToHex(C.inputFill), "0e0c0a"); h.eq(T.colorToHex(C.tipTitle), "ffd100")
  h.eq(T.colorToHex(C.buttonEdgeHover), "ffd100")
  h.eq(C.hoverFill[4], T.colors.hoverFill[4])
  h.eq(T.colorToHex(T.colors.panelTint), "261a0f") -- leather untouched
  h.eq(T.fontFiles.number, "Fonts\\ARIALN.TTF")
  h.eq(T.atlas, { frame = "UI-HUD-ActionBar-IconFrame", mask = "UI-HUD-ActionBar-IconFrame-Mask",
    slot = "UI-HUD-ActionBar-IconFrame-Slot", hover = "UI-HUD-ActionBar-IconFrame-Mouseover",
    down = "UI-HUD-ActionBar-IconFrame-Down", procLoop = "UI-HUD-ActionBar-Proc-Loop-Flipbook" })
  h.eq(T.button.procFlipbook, { rows = 6, columns = 5, frames = 30, duration = 1, scale = 1.4 })
  h.eq(T.ringShades(s), { 0.35, 1, 1 })
end)
