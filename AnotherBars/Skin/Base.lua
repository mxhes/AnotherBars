local ADDON, ns = ...

-- The base of the approved button look (docs/mockups/APPROVED.md §4), shared
-- by the action buttons (Skin/Button.lua) and the totem slots
-- (Skin/TotemSlot.lua): the panel fill (Classic: the round tooltip edge,
-- Modern: the Rounded strip),
-- the skin's edge lines and the shading pick. Only ever called on frames we
-- created.
ns.Skin = ns.Skin or {}
local Base = {}

local function T() return ns.Theme end
local function D() return ns.Skin.Draw end

-- Adds the base regions to `st` (back: a BackdropTemplate frame, front: the
-- frame above the icon) and returns it.
function Base.build(st, back, front)
  st.back, st.front, st.rects = back, front, st.rects or {}
  st.fill = D().tile(back, "BACKGROUND")
  st.shade = D().rect(front, "ARTWORK")
  st.topLight = D().tile(front, "ARTWORK", 1)
  return st
end

-- The edge colors for st.hover (st.framed: none, the bar frame draws them).
function Base.paintEdges(st)
  local border = st.border
  if st.framed then return end
  local edges = ns.Look.edges(border, st.hover)
  if border == "round" or border == "rounded" then
    local C = ns.Look.colors()
    local c = st.hover and C.buttonEdgeHover or C.panelBorder
    st.back:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    return
  end
  for i, e in ipairs(edges) do D().tintAll(st.rects[i], e.color) end
end

-- Places and tints the base for the current skin. opts = { shading, framed }.
-- Returns the edge width (how far the icon sits inside).
function Base.layout(st, opts)
  local Th, Dr = T(), D()
  local B = Th.button
  local skin = ns.Look.skin()
  local border = skin.border
  local e = ns.Look.edgeWidth(border)
  local framed = opts.framed == true
  st.border, st.framed = border, framed

  -- back: the fill, and for Classic the round tooltip edge
  local panel = ns.Look.colors().panelTint
  if framed then
    st.back:SetBackdrop(nil)
    st.fill:Hide()
  elseif border == "round" then
    local inset = 2
    st.back:SetBackdrop({ bgFile = Th.textures.parchment, edgeFile = Th.textures.frameBorder, tile = true,
      tileSize = Th.sizes.backdropTile, edgeSize = B.roundEdgeSize,
      insets = { left = inset, right = inset, top = inset, bottom = inset } })
    st.back:SetBackdropColor(panel[1], panel[2], panel[3], 1)
    st.fill:Hide()
  elseif border == "rounded" then
    -- Modern: the Rounded strip (1 px line, 4 px round corners)
    st.back:SetBackdrop(Th.backdropSpec("rounded"))
    st.back:SetBackdropColor(panel[1], panel[2], panel[3], 1)
    st.fill:Hide()
  else
    st.back:SetBackdrop(nil)
    Dr.inset(st.fill, st.back, 0)
    Dr.tint(st.fill, panel)
    st.fill:Show()
  end

  -- edge lines (not for round)
  local rects = (border == "round" or border == "rounded" or framed) and {} or Th.edgeRects(border)
  for i, r in ipairs(rects) do
    if not st.rects[i] then st.rects[i] = Dr.rect(st.front, "BORDER") end
    Dr.placeRect(st.rects[i], st.front, r.inset, 1)
    Dr.showAll(st.rects[i], true)
  end
  for i = #rects + 1, #st.rects do Dr.showAll(st.rects[i], false) end
  Base.paintEdges(st)

  -- shading inside the edge (Buttons pick)
  local shading = ns.Look.shading(opts.shading, skin)
  local pb = ns.Look.colors().panelBorder
  Dr.placeRect(st.shade, st.front, e, 1)
  st.topLight:Hide()
  if shading == "bronze" then
    Dr.tintAll(st.shade, Th.scaleColor(pb, 0.3), 0.85)
    Dr.showAll(st.shade, true)
    st.topLight:ClearAllPoints()
    st.topLight:SetPoint("TOPLEFT", st.front, "TOPLEFT", e + 1, -(e + 1))
    st.topLight:SetPoint("TOPRIGHT", st.front, "TOPRIGHT", -(e + 1), -(e + 1))
    st.topLight:SetHeight(8)
    Dr.tint(st.topLight, { 1, 0.86, 0.63 }, 0.18)
    st.topLight:Show()
  elseif shading == "raised" then
    local light, dark = Th.scaleColor(pb, 1.9), Th.scaleColor(pb, 0.25)
    Dr.tint(st.shade[1], light, 0.8); Dr.tint(st.shade[3], light, 0.8)
    Dr.tint(st.shade[2], dark, 0.9); Dr.tint(st.shade[4], dark, 0.9)
    Dr.showAll(st.shade, true)
  else
    Dr.showAll(st.shade, false)
  end
  return e
end

ns.Skin.Base = Base
