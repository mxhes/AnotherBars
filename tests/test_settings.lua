local h = ...
local fakes = dofile("tests/fakes.lua")

local FILES = { "Core/Util.lua", "Core/Theme.lua", "Core/DB.lua", "Core/Modules.lua", "Core/Combat.lua",
  "Core/Options.lua", "Core/Bars.lua", "Core/Look.lua", "Skin/Blizzard.lua", "Skin/Draw.lua",
  "Skin/Glow.lua", "Skin/Base.lua", "Skin/Button.lua", "Skin/Autocast.lua",
  "Bars/Common.lua", "Bars/ActionBar.lua", "Bars/Stance.lua", "Bars/Pet.lua",
  "EditMode/Panel.lua", "EditMode/System.lua", "UI/Settings.lua", "Core/Core.lua" }

local function load()
  local ns = h.load(FILES)
  ns.db, ns.chardb = ns.DB.init(nil, nil)
  return ns
end

h.test("skin choices follow the skin order", function()
  local ns = load()
  h.eq(ns.UI.Settings.skinChoices(), {
    { value = "modern", label = "Modern" }, { value = "classic", label = "Classic" }, { value = "forge", label = "Forge" },
    { value = "slate", label = "Slate" }, { value = "blizzard", label = "Blizzard" } })
end)

h.test("a new profile uses Modern", function()
  local ns = load()
  h.eq(ns.DB.profile().skin, "modern")
end)

h.test("picking a skin stores it and relayouts", function()
  local ns = load()
  local n = 0
  ns.Skin.Button.relayoutAll = function() n = n + 1 end
  ns.Skin.Autocast.relayoutAll = function() n = n + 10 end
  ns.UI.Settings.setSkin("slate")
  h.eq(ns.DB.profile().skin, "slate")
  h.eq(n, 11)
  h.eq(ns.UI.Settings.setSkin("nope"), false)
  h.eq(ns.DB.profile().skin, "slate")
end)

h.test("turning a skinned bar off needs a reload", function()
  local ns = load()
  local spec = ns.Modules.get("bar3")
  spec.frame = true
  h.eq(ns.UI.Settings.toggle("bar3", false), true)
  h.eq(ns.DB.profile().modules.bar3.enabled, false)
end)

h.test("turning a bar on creates it now", function()
  local ns = load()
  ns.Modules.setEnabled("bar3", false)
  local created = 0
  ns.Modules.get("bar3").create = function() created = created + 1 end
  h.eq(ns.UI.Settings.toggle("bar3", true), false)
  h.eq(created, 1)
  h.eq(ns.Modules.isEnabled("bar3"), true)
end)

h.test("/abars opens the window, /abars version prints", function()
  local ns = load()
  local opened, said = 0, {}
  ns.UI.Settings.open = function() opened = opened + 1 end
  ns.Util.say = function(m) said[#said + 1] = m end
  ns.Core.slash("")
  h.eq(opened, 1)
  ns.Core.slash("version")
  h.eq(said, { "version dev" })
end)

h.test("each bar panel gets a Settings button", function()
  local ns = load()
  local calls = {}
  local lem = { SettingType = { Dropdown = 0, Checkbox = 1, Slider = 2, Divider = "d" } }
  function lem:AddSystemSettings() end
  function lem:AddSystemSettingsButtons(system, buttons, index)
    calls[#calls + 1] = { system, buttons[1].text, index, type(buttons[1].click) }
  end
  fakes.withGlobals({
    LibStub = { GetLibrary = function(_, name) if name == "LibEditMode" then return lem end end },
    Enum = { EditModeSystem = { ActionBar = 0 }, EditModeActionBarSystemIndices = { MainBar = 1, Bar2 = 2 } },
  }, function() ns.EditMode.System.attachAll() end)
  h.eq(calls, { { 0, "Settings", 1, "function" }, { 0, "Settings", 2, "function" } })
end)

h.test("a skin change re-runs the bars' layout", function()
  local ns = load()
  local n = 0
  ns.BarModules.Common.layoutAll = function() n = n + 1 end
  ns.UI.Settings.setSkin("slate")
  h.eq(n, 1)
end)

h.test("crossing into or out of Blizzard asks for a reload", function()
  local ns = load()
  local n = 0
  ns.Skin.Button.relayoutAll = function() n = n + 1 end
  ns.Skin.Autocast.relayoutAll = function() end
  local ok, reload = ns.UI.Settings.setSkin("slate")
  h.eq(ok, true); h.eq(reload, false); h.eq(n, 1)
  ok, reload = ns.UI.Settings.setSkin("blizzard")
  h.eq(ok, true); h.eq(reload, true); h.eq(n, 1)
  h.eq(ns.DB.profile().skin, "blizzard")
  -- until the reload the bars keep the look they were drawn in
  h.eq(ns.Look.skin().id, "slate"); h.eq(ns.Look.native(), false)
  ok, reload = ns.UI.Settings.setSkin("modern")
  h.eq(ok, true); h.eq(reload, false)
  h.eq(ns.DB.profile().skin, "modern"); h.eq(ns.Look.skin().id, "modern")
end)

h.test("final: the Skin dropdown shows the saved pick while the old one is pinned", function()
  local ns = load()
  ns.Skin.Button.relayoutAll = function() end
  ns.Skin.Autocast.relayoutAll = function() end
  ns.UI.Settings.setSkin("blizzard")
  h.eq(ns.Look.skin().id, "modern")
  h.eq(ns.UI.Settings.chosenSkin(), "blizzard")
end)
