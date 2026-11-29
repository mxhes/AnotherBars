local ADDON, ns = ...

-- Saved radial menu rings, per character:
--   ns.db.rings[charKey] = { list = { ring, ... } }
--   ring = { uid, name, key, button = false, slots = {} }
-- `uid` is stable within one character's list. Reads ns.db (set by Boot);
-- client calls (UnitName, GetRealmName) only inside functions.
local RingStore = {}

local callbacks = {}

local function fire()
  for _, fn in ipairs(callbacks) do fn() end
end

function RingStore.charKey()
  return UnitName("player") .. "-" .. GetRealmName()
end

-- This character's saved table; created on first use.
function RingStore.mine()
  local all = ns.db.rings
  local key = RingStore.charKey()
  if type(all[key]) ~= "table" then all[key] = { list = {} } end
  if type(all[key].list) ~= "table" then all[key].list = {} end
  return all[key]
end

function RingStore.get(uid)
  for _, ring in ipairs(RingStore.mine().list) do
    if ring.uid == uid then return ring end
  end
  return nil
end

function RingStore.new(name)
  local list = RingStore.mine().list
  local uid = 0
  for _, ring in ipairs(list) do
    if ring.uid > uid then uid = ring.uid end
  end
  local ring = { uid = uid + 1, name = name, key = nil, button = false, slots = {} }
  list[#list + 1] = ring
  fire()
  return ring
end

function RingStore.delete(uid)
  local list = RingStore.mine().list
  for i, ring in ipairs(list) do
    if ring.uid == uid then
      table.remove(list, i)
      break
    end
  end
  fire()
end

function RingStore.rename(uid, name)
  local ring = RingStore.get(uid)
  if ring then ring.name = name end
  fire()
end

-- Binds `key` to a ring (nil clears it). Returns true, or false and the ring
-- of this character that already has the key.
function RingStore.setKey(uid, key)
  local ring = RingStore.get(uid)
  if not ring then return false end
  local other = RingStore.takenBy(key, uid)
  if other then return false, other end
  ring.key = key
  fire()
  return true
end

-- The ring of this character other than `uid` that has `key`, or nil.
function RingStore.takenBy(key, uid)
  if key == nil then return nil end
  for _, other in ipairs(RingStore.mine().list) do
    if other.uid ~= uid and other.key == key then return other end
  end
  return nil
end

-- The other characters that have rings, sorted.
function RingStore.others()
  local me = RingStore.charKey()
  local out = {}
  for key, saved in pairs(ns.db.rings) do
    if key ~= me and type(saved) == "table" and type(saved.list) == "table" and #saved.list > 0 then
      out[#out + 1] = key
    end
  end
  table.sort(out)
  return out
end

-- Replaces this character's rings with a deep copy of another's. The keys
-- are dropped: the binding belongs to the character.
function RingStore.copyFrom(charKey)
  local source = ns.db.rings[charKey]
  local list = {}
  if type(source) == "table" and type(source.list) == "table" then
    list = ns.Util.copy(source.list)
    for _, ring in ipairs(list) do ring.key = nil end
  end
  RingStore.mine().list = list
  fire()
end

-- For edits made on a ring's own tables (slots, the button flag): tells
-- every onChange listener that ring `uid` changed.
function RingStore.changed(uid)
  fire()
end

-- fn() runs after every change.
function RingStore.onChange(fn)
  callbacks[#callbacks + 1] = fn
end

ns.RingStore = RingStore
