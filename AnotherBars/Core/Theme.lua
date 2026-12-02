local ADDON, ns = ...

-- All look-and-feel values live here so the art can be swapped in one place.
-- Ported from AnotherLedger; the ledger-only parts (coins, rows, tabs, window
-- sizes, color presets) are left out.
local Theme = {}

Theme.textures = {
  -- No certain retail leather path; a flat tile tinted with colors.panelTint.
  parchment = "Interface\\Buttons\\WHITE8X8",
  -- Rounded window edge (tinted with colors.panelBorder); the fill sits inside
  -- its curve (sizes.backdropInset), so the corners read round.
  frameBorder = "Interface\\Tooltips\\UI-Tooltip-Border",
  resizeGrip = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up",
  -- Bronze buttons: a thin 1 px edge (tinted per state) and the icon glyphs.
  buttonEdge = "Interface\\Buttons\\WHITE8X8",
  iconGear = "Interface\\Icons\\Trade_Engineering",
  iconClose = "Interface\\Buttons\\UI-StopButton",
  buttonHighlight = "Interface\\Buttons\\ButtonHilight-Square",
  -- A plain white triangle pointing right (turned by the widgets, tinted).
  arrow = "Interface\\ChatFrame\\ChatFrameExpandArrow",
  -- A plain white tile for 1 px lines (edges and dividers).
  line = "Interface\\Buttons\\WHITE8X8",
  -- A white disc (the pet autocast badge's ring lines and fill).
  disc = "Interface\\AddOns\\AnotherBars\\Media\\Shapes\\Disc",
  -- The placeholder icon of Edit Mode samples.
  sampleIcon = "Interface\\Icons\\INV_Misc_QuestionMark",
  -- Radial menu slots whose thing is unknown or whose API is missing (INV_Misc_QuestionMark).
  unknownIcon = 134400,
  -- Radial menu (tools/render_rings.py): the soft band under the ring line
  -- (tinted panelTint) and a thin white circle outline (the ring lines).
  ringBand = "Interface\\AddOns\\AnotherBars\\Media\\Rings\\Band",
  ringLine = "Interface\\AddOns\\AnotherBars\\Media\\Rings\\Line",
  -- The proc glow (tools/render_glow.py), tinted colors.glow, in nine parts.
  glow = "Interface\\AddOns\\AnotherBars\\Media\\Glow\\Halo",
  -- Backdrop edge strip of the Rounded border (Modern, copied from
  -- AnotherLedger / AnotherHUD): one 1 unit line with 4 unit round corners.
  skinRounded = "Interface\\AddOns\\AnotherBars\\Media\\Skins\\Rounded",
}

-- The radial menu's aim wedge for n slots (360/n degrees pointing up,
-- tools/render_rings.py), tinted colors.glow and turned with SetRotation.
function Theme.ringWedge(n)
  n = math.floor(tonumber(n) or 1)
  if n < 1 then n = 1 end
  if n > 12 then n = 12 end
  return "Interface\\AddOns\\AnotherBars\\Media\\Rings\\Wedge" .. n
end

-- Font files: the game font (Classic, Forge, Slate) and Inter (Modern,
-- copied from AnotherLedger with its license). Read a skin's with Theme.fontOf.
Theme.fontFiles = {
  game = "Fonts\\FRIZQT__.TTF",
  inter = "Interface\\AddOns\\AnotherBars\\Media\\Fonts\\Inter-Regular.ttf",
  interSemiBold = "Interface\\AddOns\\AnotherBars\\Media\\Fonts\\Inter-SemiBold.ttf",
  -- Blizzard's number font (Arial Narrow).
  number = "Fonts\\ARIALN.TTF",
}

-- Blizzard's action button art (APPROVED.md §10): the Blizzard skin draws
-- our own slots (totem bar, radial menu) and the proc glow with these.
-- UNVERIFIED (check in client): every name on Forever.
Theme.atlas = {
  frame = "UI-HUD-ActionBar-IconFrame",
  mask = "UI-HUD-ActionBar-IconFrame-Mask",
  slot = "UI-HUD-ActionBar-IconFrame-Slot",
  hover = "UI-HUD-ActionBar-IconFrame-Mouseover",
  down = "UI-HUD-ActionBar-IconFrame-Down",
  procLoop = "UI-HUD-ActionBar-Proc-Loop-Flipbook",
}

Theme.fonts = {
  title = "GameFontNormal",
  body = "GameFontHighlight",
  number = "GameFontHighlight",
  small = "GameFontHighlightSmall",
  button = "GameFontHighlightSmall", -- white; the disabled state stays gray
  buttonHighlight = "GameFontHighlightSmall",
  buttonDisabled = "GameFontDisableSmall",
  file = Theme.fontFiles.game,
}

-- Dark leather look: a dark warm brown panel with light text and bronze
-- buttons. tests/test_theme.lua pins the contrast.
Theme.colors = {
  ink = { 1, 1, 1, 1 },
  gold = { 1.00, 0.82, 0.00, 1 },
  -- Bright gold for lines (divider, edge); not for text.
  goldLine = { 1.00, 0.82, 0.20, 1 },
  divider = { 1.00, 0.82, 0.20, 0.85 },
  -- Dark warm leather brown, fully opaque (an opacity option scales the alpha).
  panelTint = { 0.15, 0.10, 0.06, 1 },
  -- A shade lighter and warmer than the panel so the frame reads.
  panelBorder = { 0.55, 0.42, 0.24, 1 },
  hint = { 0.68, 0.63, 0.55, 1 },
  -- Bronze dark buttons and input boxes.
  buttonFill = { 0.10, 0.07, 0.04, 0.95 },
  buttonEdge = { 0.55, 0.42, 0.24, 1 },
  buttonEdgeHover = { 1.00, 0.82, 0.20, 1 },
  buttonText = { 1, 1, 1, 1 },
  buttonTextDisabled = { 0.50, 0.46, 0.38, 1 },
  buttonWarnEdge = { 0.62, 0.24, 0.17, 1 },
  buttonWarnEdgeHover = { 0.90, 0.36, 0.26, 1 },
  buttonWarnText = { 1.00, 0.70, 0.62, 1 },
  inputFill = { 0.06, 0.04, 0.02, 0.95 },
  -- Tooltips: gold title, tan labels, white values, quiet notes, red
  -- warnings and green click hints, like the game's own tooltips.
  tipTitle = { 1.00, 0.82, 0.00, 1 },
  tipLabel = { 0.80, 0.74, 0.62, 1 },
  tipValue = { 1, 1, 1, 1 },
  tipNote = { 0.68, 0.63, 0.55, 1 },
  tipWarn = { 0.95, 0.38, 0.32, 1 },
  tipHint = { 0.25, 0.90, 0.25, 1 },
  -- Buttons: the proc glow and radial aim wedge, and the hovered button's fill.
  glow = { 1.00, 0.82, 0.20, 1 },
  hoverFill = { 1, 0.9, 0.59, 0.16 },
}


Theme.sizes = {
  padding = 8,
  -- Bronze buttons: edge thickness, fill inset, glyph padding of icon buttons.
  buttonEdge = 1,
  buttonInset = 1,
  iconButtonPad = 3,
  buttonHeight = 20,
  gripSize = 16,
  gripInset = 4,
  -- Window edge: the game tooltip's proportions (16 px edge, fill inset 5 px),
  -- so the square fill stays hidden behind the rounded corners.
  backdropTile = 16,
  backdropEdge = 16,
  backdropInset = 5,
  -- Skins: how far a sunken list box reaches past its list.
  listBoxPad = 3,
  -- How close (px) an edge or the center of a dragged AnotherBars frame has
  -- to be to a screen line or another AnotherBars frame to snap onto it.
  snapDistance = 8,
  -- Rounded border (Modern): edge size of the strip (4 unit corner radius)
  -- and the fill inset; the line is 1 px wide.
  roundedEdge = 8,
  roundedInset = 1,
}

-- The approved action button (docs/mockups/APPROVED.md §4, §7): overlays,
-- the proc glow and the pet autocast badge. Sizes in px.
Theme.button = {
  swipeAlpha = 0.72,
  pressed = { 0, 0, 0, 0.3 },
  emptyAlpha = 0.75,
  emptyShadow = { 0, 0, 0, 0.8 },
  emptyShadowSize = 6,
  macroColor = { 0.93, 0.87, 0.72, 1 },
  activeEdge = 2,
  activeGlow = 6,
  activeGlowAlpha = 0.6,
  roundEdgeSize = 8,
  -- the padding-0 bar frame's round edge: 5 px corners (APPROVED.md §6)
  barRoundEdgeSize = 10,
  iconCrop = 0.08,
  -- the proc glow (APPROVED.md §9): its frame is the button plus out + outer
  -- px per side; the picture's corners (texMargin of it) are `slice` px
  glow = { out = 5, outer = 10, slice = 24, texMargin = 0.375,
    alphaLow = 0.55, alphaHigh = 1, period = 1.1 },
  badge = { size = 11, dot = 4, alphaLow = 0.7, alphaHigh = 1, period = 1.4 },
  -- Blizzard skin: Blizzard's proc loop flipbook, its frame grid, one cycle
  -- in s, and its size as a factor of the button (centered on it).
  -- UNVERIFIED (check in client): rows / columns / frames and the scale.
  procFlipbook = { rows = 6, columns = 5, frames = 30, duration = 1, scale = 1.4 },
}

-- The ring line shades (outside in) of the round border (AnotherHUD).
Theme.ringRoundShades = { 0.35, 1, 1, 0.45 }

-- Pure. A color with r, g, b multiplied by `k` (clamped to 0..1); alpha kept.
function Theme.scaleColor(c, k)
  if type(k) ~= "number" or k ~= k then k = 1 end
  local function ch(v) return math.min(1, math.max(0, (v or 0) * k)) end
  return { ch(c[1]), ch(c[2]), ch(c[3]), c[4] or 1 }
end

-- Pure. "rrggbb" (a leading "#" allowed, any case) -> r, g, b in 0..1; nil
-- for anything else.
function Theme.hexToRGB(hex)
  if type(hex) ~= "string" then return nil end
  local r, g, b = hex:match("^#?(%x%x)(%x%x)(%x%x)$")
  if not r then return nil end
  return tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
end

-- Pure. A color {r, g, b[, a]} -> "rrggbb" (lower case; alpha left out).
function Theme.colorToHex(c)
  local function byte(v) return math.min(255, math.max(0, math.floor((v or 0) * 255 + 0.5))) end
  return string.format("%02x%02x%02x", byte(c[1]), byte(c[2]), byte(c[3]))
end

-- Sets the r, g, b of Theme.colors[key] from "rrggbb", in place (every UI part
-- holding the table sees the new color; alpha kept). Returns the table, or
-- nil for an unknown key or bad hex.
function Theme.setColor(key, hex)
  local c = Theme.colors[key]
  local r, g, b = Theme.hexToRGB(hex)
  if type(c) ~= "table" or not r then return nil end
  c[1], c[2], c[3] = r, g, b
  return c
end

-- ---------------------------------------------------------------------------
-- Skins: the shape of the window border, the buttons and the lines, the
-- sunken list box, and the skin's palette and font (Theme.colorsOf /
-- Theme.fontOf): Modern brings AnotherLedger's Polaris colors and Inter, the
-- others keep the leather colors and the game font.

-- The choices of each part, in option order.
Theme.skinParts = {
  border = { "rounded", "round", "bevel", "thin", "native" },
  buttons = { "bronze", "raised", "flat" },
  lines = { "gold", "groove", "plain" },
}

-- The palettes: leather is Theme.colors itself (Theme.setColor changes it);
-- Polaris is AnotherLedger's preset of the same name (its own table: leather
-- plus these overrides; hoverFill keeps leather's alpha).
local POLARIS = {
  panelTint = "1c2234", panelBorder = "3a4566", gold = "e6ba66", goldLine = "5f6f99",
  divider = "2e3650", hint = "9aa8bd", buttonFill = "232a40", buttonEdge = "2e3650",
  buttonEdgeHover = "80d1ff", inputFill = "161b2a", tipTitle = "e6ba66", tipLabel = "ccbd9e",
  glow = "e6ba66", hoverFill = "80d1ff",
}
-- The Blizzard palette (APPROVED.md §10, shared with AnotherHUD and
-- AnotherLedger): dark charcoal panel, bronze edge, gold trim and titles,
-- Blizzard yellow for hover and the proc glow.
local BLIZZARD = {
  panelTint = "1a1612", panelBorder = "8c6b3e", goldLine = "c9a24a", divider = "c9a24a", gold = "e6c35c",
  tipTitle = "ffd100", buttonEdgeHover = "ffd100", glow = "ffd100", hint = "9a948a", buttonFill = "8a2b12",
  buttonEdge = "8c6b3e", inputFill = "0e0c0a", hoverFill = "ffd100",
}
-- Leather plus the overrides of `hexes` (alpha kept, except `alphas`).
local function derive(hexes, alphas)
  local out = {}
  for k, c in pairs(Theme.colors) do
    local copy = { c[1], c[2], c[3], c[4] }
    local hex = hexes[k]
    if hex then copy[1], copy[2], copy[3] = Theme.hexToRGB(hex) end
    if alphas and alphas[k] then copy[4] = alphas[k] end
    out[k] = copy
  end
  return out
end
Theme.palettes = { leather = Theme.colors, polaris = derive(POLARIS),
  blizzard = derive(BLIZZARD, { panelTint = 0.92 }) }

-- Skins by id; Theme.skinOrder is the order of the choice list. Modern is
-- the default of new profiles, Classic the fallback for unknown saved ids.
-- ringShades: the ring line shades (outside in) when they differ from the
-- border's (Modern: a 2 px ring).
Theme.skins = {
  modern = { id = "modern", label = "Modern", border = "rounded", ringShades = { 1, 1 }, buttons = "flat",
    lines = "plain", listBox = false, palette = "polaris", font = Theme.fontFiles.inter },
  classic = { id = "classic", label = "Classic", border = "round", buttons = "bronze",
    lines = "gold", listBox = false, palette = "leather", font = Theme.fontFiles.game },
  forge = { id = "forge", label = "Forge", border = "bevel", buttons = "raised",
    lines = "groove", listBox = true, palette = "leather", font = Theme.fontFiles.game },
  slate = { id = "slate", label = "Slate", border = "thin", buttons = "flat",
    lines = "plain", listBox = false, palette = "leather", font = Theme.fontFiles.game },
  -- Blizzard (APPROVED.md §10): native = Blizzard's own button art stays as
  -- it is (Look.native); our own slots borrow it (Theme.atlas).
  blizzard = { id = "blizzard", label = "Blizzard", native = true, border = "native", ringShades = { 0.35, 1, 1 },
    buttons = "flat", lines = "plain", listBox = false, palette = "blizzard", font = Theme.fontFiles.game },
}
Theme.skinOrder = { "modern", "classic", "forge", "slate", "blizzard" }

-- The palette of a skin (a Theme.skins entry); leather for nil or unknown.
function Theme.colorsOf(skin)
  return (skin and Theme.palettes[skin.palette]) or Theme.colors
end

-- The font file of a skin; the game font for nil or none.
function Theme.fontOf(skin)
  return (skin and skin.font) or Theme.fontFiles.game
end

-- How the styles shade the theme colors: the dark edge lines, the groove's
-- dark / light line, the raised buttons' light / dark edge, how far Plain
-- moves a line color toward grey and the panel, the sunken list fill.
Theme.skinScales = {
  edgeDark = 0.2, edgeLight = 1.7, grooveDark = 0.3, grooveLight = 2.0, grooveLightAlpha = 0.55,
  raisedLight = 3.5, raisedDark = 0.3, plainMix = 0.5, listBox = 0.5,
}

-- The active picks; the options write them with Theme.setStyle.
Theme.style = { border = "round", buttons = "bronze", lines = "gold", listBox = false }

function Theme.skin(id)
  return Theme.skins[id]
end

-- Stores one pick; false (nothing stored) for an unknown part or value.
function Theme.setStyle(part, value)
  if part == "listBox" then
    if type(value) ~= "boolean" then return false end
    Theme.style.listBox = value
    return true
  end
  local list = Theme.skinParts[part]
  if not list then return false end
  for _, v in ipairs(list) do
    if v == value then
      Theme.style[part] = value
      return true
    end
  end
  return false
end

-- The SetBackdrop table of a window: Round keeps the tooltip edge; the
-- other borders are drawn as lines (Theme.edgeRects), so the fill reaches
-- the frame's edge.
function Theme.backdropSpec(border)
  local S = Theme.sizes
  local bg, tileSize = Theme.textures.parchment, S.backdropTile
  if border == "round" then
    local inset = S.backdropInset
    return { bgFile = bg, edgeFile = Theme.textures.frameBorder, tile = true, tileSize = tileSize,
      edgeSize = S.backdropEdge, insets = { left = inset, right = inset, top = inset, bottom = inset } }
  end
  if border == "rounded" then
    local inset = S.roundedInset
    return { bgFile = bg, edgeFile = Theme.textures.skinRounded, tile = true, tileSize = tileSize,
      edgeSize = S.roundedEdge, insets = { left = inset, right = inset, top = inset, bottom = inset } }
  end
  return { bgFile = bg, tile = true, tileSize = tileSize,
    insets = { left = 0, right = 0, top = 0, bottom = 0 } }
end

-- The line rectangles of a border: inset (px from the frame edge) and shade
-- (a factor on the border color). Round and Rounded have none (the backdrop
-- edge).
function Theme.edgeRects(border)
  local d, l = Theme.skinScales.edgeDark, Theme.skinScales.edgeLight
  if border == "thin" then return { { inset = 0, shade = d }, { inset = 1, shade = 1 } } end
  if border == "bevel" then
    return { { inset = 0, shade = d }, { inset = 1, shade = l }, { inset = 2, shade = 1 },
      { inset = 3, shade = 1 }, { inset = 4, shade = d } }
  end
  return {}
end

-- The ring line shades (outside in) of a skin: its own ringShades, the soft
-- round edge for Round, else the shades of its border lines. Classic for nil.
function Theme.ringShades(skin)
  skin = skin or Theme.skins.classic
  if skin.ringShades then return skin.ringShades end
  if skin.border == "round" then return Theme.ringRoundShades end
  local list = {}
  for i, r in ipairs(Theme.edgeRects(skin.border)) do list[i] = r.shade end
  return list
end

-- Pure. `a` moved toward `b` by t (0..1); alpha of `a`.
function Theme.mix(a, b, t)
  local function m(i) return a[i] + (b[i] - a[i]) * t end
  return { m(1), m(2), m(3), a[4] or 1 }
end

-- The colors of a styled line in `lines` style: the main line and, for
-- Groove, the light line under it. Plain takes the line color halfway to grey
-- (losing the gold) and then halfway to the panel. Alpha kept.
local GREY = { 0.5, 0.5, 0.5 }
function Theme.lineColors(lines, color, panel)
  local k = Theme.skinScales
  if lines == "groove" then
    return Theme.scaleColor(color, k.grooveDark), Theme.scaleColor(color, k.grooveLight)
  elseif lines == "plain" then
    return Theme.mix(Theme.mix(color, GREY, k.plainMix), panel, k.plainMix), nil
  end
  return color, nil
end

-- WCAG 2 contrast ratio (1..21) between two sRGB colors (components 0..1).
local function linear(c)
  if c <= 0.03928 then return c / 12.92 end
  return ((c + 0.055) / 1.055) ^ 2.4
end
local function luminance(r, g, b)
  return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
end
function Theme.contrast(r1, g1, b1, r2, g2, b2)
  local x, y = luminance(r1, g1, b1), luminance(r2, g2, b2)
  if x < y then x, y = y, x end
  return (x + 0.05) / (y + 0.05)
end

-- Text on a colored fill: `color` when it stands out enough
-- (Theme.MIN_TEXT_CONTRAST), else a near-black or white text, whichever
-- reads better on `fill`. `dim`: the dimmed variant (a disabled button).
Theme.MIN_TEXT_CONTRAST = 3
local DARK, LIGHT = { 0.08, 0.06, 0.04, 1 }, { 1, 1, 1, 1 }
local DARK_DIM, LIGHT_DIM = { 0.08, 0.06, 0.04, 0.55 }, { 1, 1, 1, 0.55 }
function Theme.readableOn(color, fill, dim)
  local r, g, b = fill[1], fill[2], fill[3]
  if Theme.contrast(color[1], color[2], color[3], r, g, b) >= Theme.MIN_TEXT_CONTRAST then return color end
  local dark = Theme.contrast(DARK[1], DARK[2], DARK[3], r, g, b) >= Theme.contrast(1, 1, 1, r, g, b)
  if dim then return dark and DARK_DIM or LIGHT_DIM end
  return dark and DARK or LIGHT
end

-- The radial menu (docs/mockups/APPROVED.md §8). Sizes in px, tapTime in s.
Theme.rings = {
  slot = 32, gap = 20, minRadius = 66, hub = 34, deadZone = 20, tapTime = 0.25,
  maxSlots = 12, buttonSize = 36, hubFont = 8, nameFont = 10, buttonFont = 9,
  -- Where the ring line sits in the band texture (a share of its radius,
  -- tools/render_rings.py BAND_LINE).
  bandLine = 0.78,
}

ns.Theme = Theme
