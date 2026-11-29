local ADDON, ns = ...

-- Saved state. Account (AnotherBarsDB):
--   profiles[name] = { skin = "modern", modules = { [moduleId] = { ...settings } } }
--     (new profiles start Modern; a saved profile without a skin is from
--     before Modern and keeps the old default, Classic)
--   positions[layoutName][moduleId] = { point, x, y }   (Edit Mode layouts)
--   rings["Wren Bashford"] = { list = { ring, ... } }   (radial menu, RingStore)
--   lastLayout = layoutName   (last Edit Mode layout seen; positions are
--                              taken from it when LibEditMode is missing)
-- Character (AnotherBarsCharDB):
--   profile = "Default"                                  (active profile name)
-- DB.init works on the tables it is given and touches no globals; Boot
-- passes the saved variables and stores the result in ns.db / ns.chardb.
local DB = {}

DB.DEFAULT_PROFILE = "Default"

DB.defaults = {
  version = 1,
  profiles = {},
  positions = {},
  rings = {},   -- radial menu rings per character (Core/RingStore.lua)
}

DB.charDefaults = {
  profile = DB.DEFAULT_PROFILE,
}

local function newProfile()
  return { modules = {}, skin = "modern" }
end

-- Fills the saved tables with defaults (keeping what is there) and makes sure
-- the active profile exists. `saved` / `charSaved` may be nil (first run).
-- Returns db, chardb.
function DB.init(saved, charSaved)
  local db = ns.Util.merge(type(saved) == "table" and saved or {}, DB.defaults)
  local chardb = ns.Util.merge(type(charSaved) == "table" and charSaved or {}, DB.charDefaults)
  if type(chardb.profile) ~= "string" or chardb.profile == "" then
    chardb.profile = DB.DEFAULT_PROFILE
  end
  if type(db.rings) ~= "table" then db.rings = {} end
  if type(db.profiles[DB.DEFAULT_PROFILE]) ~= "table" then
    db.profiles[DB.DEFAULT_PROFILE] = newProfile()
  end
  if type(db.profiles[chardb.profile]) ~= "table" then
    db.profiles[chardb.profile] = newProfile()
  end
  for _, profile in pairs(db.profiles) do
    if type(profile.modules) ~= "table" then profile.modules = {} end
    if type(profile.skin) ~= "string" then profile.skin = "classic" end
  end
  return db, chardb
end

-- The active profile table (ns.db / ns.chardb, set by Boot after DB.init).
function DB.profile()
  return ns.db.profiles[ns.chardb.profile]
end

ns.DB = DB
