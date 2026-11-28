local ADDON, ns = ...

-- Pure. The totem bar's rules (Bars/Totem.lua, approved look APPROVED.md §5):
-- four 32 px slots 4 px apart in a row, a 3 px drain bar 2 px under each.
local Totems = {}

Totems.SLOTS = 4
Totems.SIZE = 32
Totems.GAP = 4
Totems.DRAIN = 3
Totems.DRAIN_GAP = 2

-- Slot i's left edge from the holder's left.
function Totems.offset(i)
  return (i - 1) * (Totems.SIZE + Totems.GAP)
end

-- The holder's width and height: the slots and the drain bars under them.
function Totems.holderSize()
  local n = Totems.SLOTS
  return n * Totems.SIZE + (n - 1) * Totems.GAP, Totems.SIZE + Totems.DRAIN_GAP + Totems.DRAIN
end

-- Whether a slot holds a totem. A secret flag counts as up: it can't be
-- compared, and showing an empty slot is the safer mistake.
function Totems.isUp(haveTotem)
  if ns.Util.isSecret(haveTotem) then return true end
  return haveTotem == true
end

-- Whether the bar shows: in Edit Mode, or while any slot is up.
function Totems.visible(ups, editMode)
  if editMode then return true end
  for _, up in ipairs(ups) do
    if up then return true end
  end
  return false
end

-- Edit Mode samples (the mockup's values); the fourth slot is empty.
local ICONS = "Interface\\Icons\\"
Totems.SAMPLES = {
  { icon = ICONS .. "Spell_Nature_StoneSkinTotem", text = "1:42", fill = 0.85 },
  { icon = ICONS .. "Spell_Fire_SearingTotem", text = "24", fill = 0.4 },
  { icon = ICONS .. "Spell_Nature_ManaRegenTotem", text = "8", fill = 0.13 },
  { icon = nil, text = "", fill = 0 },
}

ns.Totems = Totems
