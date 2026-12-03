local ADDON, ns = ...

-- Pure rules of the approved button look (docs/mockups/APPROVED.md §4, §7):
-- which skin, edge lines, shading, icon tints and text sizes. No WoW globals;
-- Skin/Button.lua turns the answers into textures.
local Look = {}

-- The round (Classic) edge as three lines, outside in (mockup buttons.js).
local ROUND_SHADES = { 0.35, 1, 1 }

local SHADING = { Bronze = "bronze", Raised = "raised", Flat = "flat" }

-- The skin of the active profile; Classic when missing or unknown.
-- The skin the bars stay drawn in until a /reload (a switch into or out of
-- a native skin: UI/Settings.lua); nil = the profile's.
local pinned

function Look.skin()
  local T = ns.Theme
  if pinned and T.skins[pinned] then return T.skins[pinned] end
  local profile = ns.DB and ns.db and ns.DB.profile()
  local id = profile and profile.skin
  return (type(id) == "string" and T.skins[id]) or T.skins.classic
end

-- Keeps Look.skin() on skin `id` for this session (nil: follow the profile).
function Look.pin(id)
  pinned = id
end

-- Whether the active skin keeps Blizzard's own button art (Blizzard).
function Look.native()
  return Look.skin().native == true
end

-- The palette and font file of the active skin (Theme.colorsOf / fontOf).
function Look.colors()
  return ns.Theme.colorsOf(Look.skin())
end

function Look.font()
  return ns.Theme.fontOf(Look.skin())
end

-- Whether a bar uses the padding-0 look (one bar frame, APPROVED.md §6).
-- Never in a native skin: its buttons touch, each in Blizzard's own frame.
function Look.framed(ownPadding, padding)
  return ownPadding == true and padding == 0 and not Look.native()
end

-- The edge lines of a button: { inset, color } outside in, on the active
-- palette's panelBorder, or on buttonEdgeHover while hovered. Rounded has
-- none (the backdrop edge draws it).
function Look.edges(border, hover)
  local T = ns.Theme
  local C = Look.colors()
  local base = hover and C.buttonEdgeHover or C.panelBorder
  local out = {}
  if border == "round" then
    for i, k in ipairs(ROUND_SHADES) do out[i] = { inset = i - 1, color = T.scaleColor(base, k) } end
    return out
  end
  for i, r in ipairs(T.edgeRects(border)) do
    out[i] = { inset = r.inset, color = T.scaleColor(base, r.shade) }
  end
  return out
end

-- How far the icon sits inside the button edge.
function Look.edgeWidth(border)
  if border == "round" then return #ROUND_SHADES end
  if border == "rounded" then return 1 end
  return #ns.Theme.edgeRects(border)
end

-- A bar's shading pick ("Skin", "Bronze", "Raised", "Flat") as the skin's
-- Buttons part name.
function Look.shading(pick, skin)
  return SHADING[pick] or (skin and skin.buttons) or "bronze"
end

-- The icon's color from plain range / usable / mana flags; nil when a flag
-- it needs is unknown (a secret value): the caller then leaves Blizzard's
-- own tint.
function Look.iconTint(inRange, usable, noMana)
  if inRange == nil then return nil end
  if inRange == false then return { 0.8, 0.1, 0.1 } end
  if usable == nil then return nil end
  if usable then return { 1, 1, 1 } end
  if noMana == nil then return nil end
  if noMana then return { 0.5, 0.5, 1 } end
  return { 0.55, 0.55, 0.55, desaturate = true }
end

-- Text sizes from the hotkey size (approved at 40 px: hotkey 10, count 12,
-- macro name 9, cooldown time 15).
function Look.fontSizes(size)
  if not ns.Util.isNumber(size) then size = 10 end
  local function r(v) return math.floor(v + 0.5) end
  return { hotkey = size, count = r(size * 1.2), macro = r(size * 0.9), cooldown = r(size * 1.5) }
end

ns.Look = Look
