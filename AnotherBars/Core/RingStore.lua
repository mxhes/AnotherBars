local ADDON, ns = ...

-- Saved radial menu rings, per character:
--   ns.db.rings[charKey] = { list = { ring, ... } }
--   ring = { uid, name, key, button = false, slots = {} }
-- `uid` is stable within one character's list. Reads ns.db (set by Boot);
-- client calls (UnitName, GetRealmName) only inside functions.
local RingStore = {}

local callbacks = {}

local function report(err)
  if geterrorhandler then geterrorhandler()(err) end
end

-- Every listener runs, even when one before it throws (its error goes to
-- the error handler).
local function fire()
  for _, fn in ipairs(callbacks) do
    local ok, err = pcall(fn)
    if not ok then report(err) end
  end
end

local function known(s)
  return type(s) == "string" and s ~= "" and s ~= "Unknown" and s ~= rawget(_G, "UNKNOWNOBJECT")
end

-- The realm name, or nil. Forever's GetRealmName() gave nothing in the
-- client (2026-11-29), so the other realm calls are tried after it.
-- UNVERIFIED (check in client): GetNormalizedRealmName / UnitFullName on
-- Forever.
local function realmName()
  local getRealm = rawget(_G, "GetRealmName")
  local realm = getRealm and getRealm()
  if known(realm) then return realm end
  local getNormalized = rawget(_G, "GetNormalizedRealmName")
  realm = getNormalized and getNormalized()
  if known(realm) then return realm end
  local fullName = rawget(_G, "UnitFullName")
  if fullName then
    local _, r = fullName("player")
    if known(r) then return r end
  end
  return nil
end

-- "Name-Realm"; just "Name" when no realm call gives a realm; nil while the
-- client doesn't know the name yet.
-- UNVERIFIED (check in client): UnitName("player") gives the real name at
-- ADDON_LOADED (else nil or "Unknown" until PLAYER_LOGIN; Bars/Rings.lua
-- reads the store again then).
function RingStore.charKey()
  local name = UnitName("player")
  if not known(name) then return nil end
  local realm = realmName()
  if not realm then return name end
  return name .. "-" .. realm
end

-- This character's saved table; created on first use. Without a name yet:
-- an empty table that is not saved (nothing lands under a wrong key).
function RingStore.mine()
  local all = ns.db.rings
  local key = RingStore.charKey()
  if not key then return { list = {} } end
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
