# Blizzard Skin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A fifth skin, **Blizzard**, that leaves Blizzard's own action / stance / pet button art as it is, lets padding-0 buttons touch, plays Blizzard's proc animation, and draws our totem and radial slots in the same Blizzard button atlases.

**Architecture:** The skin is a `Theme.skins` entry with `native = true` and its own palette. `Look.native()` is the one switch: `Skin/Button.lua` then builds only the proc glow (no overlays, no hiding, no fonts, no tints), the pet bar keeps Blizzard's autocast, `Common.layout` packs padding 0 edge to edge without a bar frame, and `Skin/Base.lua` draws our own slots (totem, radial) with Blizzard atlases. Switching into or out of Blizzard needs a `/reload` (Blizzard's regions can't be given back live).

**Tech Stack:** Lua 5.1 (WoW Forever, Interface 16001), plain-Lua tests (`lua tests/run.lua`), luacheck.

**Spec:** `docs/mockups/APPROVED.md` §10 and `docs/mockups/10-blizzard.html` (asset table at its end).

## Global Constraints

- Skin id `blizzard`, label `Blizzard`, after Slate in `Theme.skinOrder`. New profiles stay Modern.
- Palette `blizzard` (hex): panelTint `1a1612` (alpha 0.92), panelBorder `8c6b3e`, goldLine `c9a24a`, gold `e6c35c`, tipTitle `ffd100`, buttonEdgeHover `ffd100`, glow `ffd100`, ink `ffffff`, hint `9a948a`, buttonFill `8a2b12`, buttonEdge `8c6b3e`, inputFill `0e0c0a`, divider `c9a24a`, hoverFill `ffd100` (keeps leather's alpha). Keys not named keep leather's values.
- Fonts: `Fonts\FRIZQT__.TTF` (`Theme.fontFiles.game`) for the skin; `Fonts\ARIALN.TTF` as `Theme.fontFiles.number` (only our totem / ring numbers use it).
- Atlases, in `Theme.atlas` (all `UNVERIFIED (check in client)`): `frame = "UI-HUD-ActionBar-IconFrame"`, `mask = "UI-HUD-ActionBar-IconFrame-Mask"`, `slot = "UI-HUD-ActionBar-IconFrame-Slot"`, `hover = "UI-HUD-ActionBar-IconFrame-Mouseover"`, `down = "UI-HUD-ActionBar-IconFrame-Down"`, `procLoop = "UI-HUD-ActionBar-Proc-Loop-Flipbook"`.
- Proc flipbook (`Theme.button.procFlipbook`, UNVERIFIED): `rows = 6, columns = 5, frames = 30, duration = 1, scale = 1.4` (texture size = button size x scale, centered).
- Secret values, combat lockdown and taint rules of `CLAUDE.md` hold; nothing writes to Blizzard tables.
- Every new text through `ns.L` with the German text in `Locales/deDE.lua` (`"Blizzard"` stays `"Blizzard"`).

## Review Focus

1. **Switching skins live** into or out of Blizzard: the player expects a clear "Type /reload to apply", not a half-skinned bar. Test in Task 2.
2. **A saved profile with `skin = "blizzard"`** loaded on a client where the proc atlas is missing: the yellow pulse shows, no Lua error. Test in Task 4.
3. **Padding 0 with "Own padding" on** in Blizzard: buttons touch (spacing 0), no bar frame, button 1 stays put. Test in Task 3.
4. **The pet bar** in Blizzard: no badge of ours on top of Blizzard's autocast, and `Autocast.set` on a button without a badge does nothing. Test in Task 5.
5. **Classic / Forge / Slate / Modern unchanged**: every existing test passes untouched (except the skin-choice list in `test_settings.lua`, which gains one entry).

---

### Task 1: Theme: the Blizzard skin, palette, fonts and atlases

**Files:**
- Modify: `AnotherBars/Core/Theme.lua` (palettes, `skins`, `skinOrder`, `fontFiles`, new `Theme.atlas`, `Theme.button.procFlipbook`)
- Modify: `AnotherBars/Locales/deDE.lua`
- Modify: `tests/fakes.lua` (record `SetAtlas` → `self._atlas`, `SetFontObject` → `self._fontObject`, `AddMaskTexture` → appended to `self._masks`)
- Test: `tests/test_theme.lua`, `tests/test_settings.lua`

**Interfaces:**
- Produces: `Theme.skins.blizzard = { id = "blizzard", label = "Blizzard", native = true, border = "native", buttons = "flat", lines = "plain", listBox = false, palette = "blizzard", font = Theme.fontFiles.game, ringShades = { 0.35, 1, 1 } }`; `Theme.palettes.blizzard`; `Theme.fontFiles.number`; `Theme.atlas`; `Theme.button.procFlipbook`.

- [ ] **Step 1: Write the failing tests**

```lua
h.test("the Blizzard skin and palette", function()
  local T = load().Theme
  local s = T.skins.blizzard
  h.eq(s.label, "Blizzard"); h.eq(s.native, true); h.eq(s.palette, "blizzard")
  h.eq(T.skinOrder[#T.skinOrder], "blizzard")
  local C = T.colorsOf(s)
  h.eq(T.colorToHex(C.panelTint), "1a1612"); h.eq(C.panelTint[4], 0.92)
  h.eq(T.colorToHex(C.panelBorder), "8c6b3e"); h.eq(T.colorToHex(C.gold), "e6c35c")
  h.eq(T.colorToHex(C.glow), "ffd100"); h.eq(T.colorToHex(C.hint), "9a948a")
  h.eq(T.colorToHex(T.colors.panelTint), "261a0f") -- leather untouched
  h.eq(T.fontFiles.number, "Fonts\\ARIALN.TTF")
  h.eq(T.atlas.frame, "UI-HUD-ActionBar-IconFrame")
  h.eq(T.ringShades(s), { 0.35, 1, 1 })
end)
```
In `test_settings.lua` the skin-choice list gains `{ value = "blizzard", label = "Blizzard" }` last.

- [ ] **Step 2: Run `lua tests/run.lua`** — Expected: FAIL in the two tests above.
- [ ] **Step 3: Implement** the skin, a `blizzard()` palette builder like `polaris()` (overrides from the Global Constraints, panelTint alpha 0.92), `fontFiles.number`, `Theme.atlas`, `Theme.button.procFlipbook`; the fakes recorders; `L["Blizzard"]` in deDE.
- [ ] **Step 4: Run `lua tests/run.lua` and `luacheck AnotherBars`** — Expected: all pass, no warnings.
- [ ] **Step 5: Commit** `feat: Blizzard skin entry and palette`

### Task 2: Look switch and the reload on a native crossing

**Files:**
- Modify: `AnotherBars/Core/Look.lua`, `AnotherBars/UI/Settings.lua`
- Test: `tests/test_look.lua`, `tests/test_settings.lua`

**Interfaces:**
- Consumes: `Theme.skins.blizzard.native` (Task 1).
- Produces: `Look.native() -> boolean`; `Look.edgeWidth("native") -> 0`; `Look.framed(own, padding) -> false` whenever `Look.native()`; `Settings.setSkin(id) -> ok, needsReload` (`needsReload` true when `native` of the old and new skin differ).

- [ ] **Step 1: Write the failing tests**

```lua
h.test("native skin: no frame, no edge", function()
  local ns = load(); ns.DB.profile().skin = "blizzard"
  h.eq(ns.Look.native(), true)
  h.eq(ns.Look.edgeWidth("native"), 0)
  h.eq(ns.Look.framed(true, 0), false)
  ns.DB.profile().skin = "classic"
  h.eq(ns.Look.native(), false); h.eq(ns.Look.framed(true, 0), true)
end)

h.test("crossing into or out of Blizzard asks for a reload", function()
  local ns = load()
  ns.Skin.Button.relayoutAll = function() end; ns.Skin.Autocast.relayoutAll = function() end
  local ok, reload = ns.UI.Settings.setSkin("slate");    h.eq(ok, true); h.eq(reload, false)
  ok, reload = ns.UI.Settings.setSkin("blizzard");       h.eq(ok, true); h.eq(reload, true)
  ok, reload = ns.UI.Settings.setSkin("modern");         h.eq(reload, true)
  h.eq(ns.DB.profile().skin, "modern")
end)
```

- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Implement.** `setSkin` still stores the skin and queues the relayout only when `needsReload` is false; the dropdown setter in `Settings.register` says `L["Type /reload to apply"]` when it is true (existing text).
- [ ] **Step 4: Run tests + luacheck** — Expected: PASS.
- [ ] **Step 5: Commit** `feat: Look.native and reload on a Blizzard skin switch`

### Task 3: Padding 0 edge to edge

**Files:**
- Modify: `AnotherBars/Bars/Common.lua` (`Common.layout`)
- Test: `tests/test_barmodules.lua` (or `test_layout.lua`, wherever `Common.layout` is covered)

**Interfaces:**
- Consumes: `Look.native()`, `Look.framed` (Task 2).
- Produces: in native, `Layout.repack(id, padding)` with the bar's own padding (0 = touch) instead of `Grid.spacing(padding, edge)`; `BarFrame.apply(id, false)`.

- [ ] **Step 1: Write the failing test** `"Blizzard padding 0 packs edge to edge without a bar frame"`: profile skin `blizzard`, bar options `ownPadding = true, padding = 0`; stub `Layout.repack` and `BarFrame.apply` to record; assert `repack` got `0` and `BarFrame.apply` got `false`. Same setup with `padding = 3` → `repack` got `3`.
- [ ] **Step 2: Run** — FAIL (today it passes `1 - 2 * 0 = 1`).
- [ ] **Step 3: Implement** the native branch in `Common.layout`.
- [ ] **Step 4: Run tests + luacheck** — PASS.
- [ ] **Step 5: Commit** `feat: Blizzard skin packs padding 0 edge to edge`

### Task 4: Blizzard's proc animation and the native action button

**Files:**
- Create: `AnotherBars/Skin/ProcFlipbook.lua` (add to `AnotherBars.toc` after `Skin/Glow.lua`, and to the layout table in `docs/DEVELOPMENT.md`)
- Modify: `AnotherBars/Skin/Glow.lua` (`Glow.attachFor`; `Glow.paint` / `Glow.place` return early for a flipbook), `AnotherBars/Skin/Button.lua`, `AnotherBars/Skin/RingView.lua` (uses `Glow.attachFor`), `.luacheckrc` (`C_Texture` if not listed)
- Test: `tests/test_buttons.lua`, new `tests/test_procflipbook.lua`

**Interfaces:**
- Consumes: `Theme.atlas.procLoop`, `Theme.button.procFlipbook` (Task 1), `Look.native()` (Task 2).
- Produces: `ProcFlipbook.available() -> boolean` (`C_Texture.GetAtlasInfo(Theme.atlas.procLoop) ~= nil`, false when `C_Texture` is missing); `ProcFlipbook.attach(button, level) -> glow` with `glow.frame`, `glow.kind = "flipbook"`, `glow:show()`, `glow:hide()`; `Glow.attachFor(button, level) -> glow` (flipbook when native and available, else `Glow.attach`); `Button.state(b).native == true` for buttons skinned in Blizzard.

The flipbook: our frame on the button, one texture `SetAtlas(procLoop)` sized button x `scale`, centered; an animation group looping `"REPEAT"` with one `FlipBook` animation (`SetFlipBookRows/Columns/Frames`, `SetDuration`). UNVERIFIED (check in client): `C_Texture.GetAtlasInfo`, the `FlipBook` animation type and the numbers. `show` does **not** set Blizzard's spell alert to alpha 0 (in Blizzard it is Blizzard's own art).

Native `Button.skin(b, opts)`: once per button, out of combat, state `{ native = true, glow = Glow.attachFor(b, level + 4), opts = opts }`, registered in `skinned`, `wire` only `onAlert` (no range / hover / pressed / checked / update hooks). It touches none of Blizzard's regions, fonts, cooldown or icon. `Button.refresh` and `Button.relayoutAll` do nothing to a native state.

- [ ] **Step 1: Write the failing tests**

```lua
h.test("native button leaves Blizzard's art alone", function()
  local ns, client, cleanup = setup(); ns.DB.profile().skin = "blizzard"
  local b = button("ActionButton1"); ns.Skin.Button.skin(b, OPTS)
  h.eq(ns.Skin.Button.state(b).native, true)
  for _, k in ipairs({ "Normal", "Highlight", "Pushed", "Checked" }) do
    for _, c in ipairs(b._tex[k].calls) do h.ok(c[1] ~= "SetAlpha", k) end
  end
  for _, c in ipairs(b.HotKey.calls) do h.ok(c[1] ~= "SetParent") end
  cleanup()
end)

h.test("proc in Blizzard: the flipbook when the atlas exists, else the yellow pulse", function()
  -- C_Texture.GetAtlasInfo answers a table: glow.kind == "flipbook", its texture _atlas == procLoop
  -- C_Texture missing: glow.kind ~= "flipbook" and Button.setProc(b, true) raises no error
end)
```
Write the second test out with `fakes.withGlobals({ C_Texture = ... })`.

- [ ] **Step 2: Run** — FAIL.
- [ ] **Step 3: Implement** `Skin/ProcFlipbook.lua`, `Glow.attachFor`, the native branch in `Button.skin`; `RingView` slot build uses `Glow.attachFor`.
- [ ] **Step 4: Run tests + luacheck** — PASS (all old button tests too).
- [ ] **Step 5: Commit** `feat: Blizzard skin keeps Blizzard's button art and proc animation`

### Task 5: Pet bar keeps Blizzard's autocast

**Files:**
- Modify: `AnotherBars/Bars/Pet.lua`, `AnotherBars/Skin/Autocast.lua` (`relayoutAll` skips when native)
- Test: `tests/test_autocast.lua`

**Interfaces:**
- Consumes: `Look.native()`.
- Produces: in native, no `Autocast.attach` call; `Autocast.set` on a button without a badge already returns early (keep it so).

- [ ] **Step 1: Write the failing test** `"Blizzard: no badge, Blizzard's autocast art keeps its alpha"`: skin `blizzard`, create the pet module with a fake `PetActionButton1` that has `AutoCastOverlay`; assert `Autocast` made no badge (`AutoCastOverlay.calls` has no `SetAlpha`), and `onPetUpdate`'s callback runs without error.
- [ ] **Step 2: Run** — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run tests + luacheck** — PASS.
- [ ] **Step 5: Commit** `feat: pet bar keeps Blizzard's autocast in the Blizzard skin`

### Task 6: Our slots in Blizzard's button art (totem bar, radial menu)

**Files:**
- Modify: `AnotherBars/Skin/Base.lua`, `AnotherBars/Skin/TotemSlot.lua`, `AnotherBars/Core/Totems.lua`, `AnotherBars/Skin/RingView.lua`
- Test: `tests/test_totemslot.lua`, `tests/test_totems.lua`, `tests/test_ringview.lua`

**Interfaces:**
- Consumes: `Theme.atlas`, `Look.native()`.
- Produces: `Base.build` also makes `st.frameArt` (texture on `front`, `"OVERLAY"`, hidden); `Base.layout` in native: no backdrop, fill / edge lines / shading hidden, `st.frameArt:SetAtlas(atlas.frame)` over the whole button and shown, returns `0`. `Base.nativeIcon(st, icon)`: icon over the whole button, tex coords `0, 1, 0, 1`, one mask texture (made once, `SetAtlas(atlas.mask)`) added with `AddMaskTexture`. `Totems.holderSize(native)`: height `SIZE + TIME_GAP + TIME_HEIGHT` with `Totems.TIME_GAP = 1`, `Totems.TIME_HEIGHT = 12` in native, unchanged otherwise.

Totem slot in native: `Base.nativeIcon`; empty look = `emptyFill:SetAtlas(atlas.slot)` at full alpha, `emptyEdge` hidden; the button gets `SetHighlightAtlas(atlas.hover)` and `SetPushedAtlas(atlas.down)`; time `SetFontObject("GameFontHighlightSmall")`, white, anchored `TOP` to the button's `BOTTOM` at `-TIME_GAP`; `st.drain` and `st.track` hidden. Bars/Totem.lua sizes the holder with `Totems.holderSize(ns.Look.native())`.

Radial slot in native: `Base.nativeIcon`; `hoverFill:SetAtlas(atlas.hover)` with vertex color white; cooldown keeps Blizzard's defaults (no swipe color, edge or countdown font calls); count `SetFontObject("NumberFontNormal")`. Ring lines, band, wedge and badge keep their code (they already read `ringShades` and the palette).

- [ ] **Step 1: Write the failing tests**: `"Blizzard totem slot: icon frame atlas, no drain bar, time under the icon"` (frameArt `_atlas == atlas.frame`, `drain` hidden, `time._fontObject == "GameFontHighlightSmall"`, empty fill `_atlas == atlas.slot`); `"holder height in Blizzard"` (`select(2, Totems.holderSize(true)) == 45`, `select(2, Totems.holderSize(false)) == 37`); `"Blizzard ring slot: hover atlas and Blizzard cooldown"` (`hoverFill._atlas == atlas.hover`, no `SetCountdownFont` call on the cooldown).
- [ ] **Step 2: Run** — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run tests + luacheck** — PASS.
- [ ] **Step 5: Commit** `feat: totem and ring slots in Blizzard's button art`

### Task 7: Docs

**Files:**
- Modify: `README.md` (the Blizzard skin in the skin list: Blizzard's own buttons, padding 0 buttons touch, needs `/reload` to switch in or out), `CHANGELOG.md` (one bullet), `docs/DEVELOPMENT.md` (`native` skins, `Look.native`, `ProcFlipbook`, the reload rule, layout table row), `docs/CHECKLIST.md` (new section "Blizzard skin", below), `CLAUDE.md` (status line).

- [ ] **Step 1: Write the CHECKLIST section** with these client checks: `/dump C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame")` and each other `Theme.atlas` name is not nil; action / stance / pet bars look like the stock bars (screenshot 4) after `/reload`, with hover, pressed, checked, cooldown, range / mana / usable tints, hotkey / count / macro texts as Blizzard draws them; switching Modern → Blizzard → Modern says "Type /reload to apply" and both look right after the reload; padding 0 with Own padding: buttons touch, no bar frame, clicks on the seam hit the button you see; a reactive spell shows Blizzard's proc animation at the right size and speed (rows / columns / frames, scale 1.4), and the yellow pulse if the atlas is missing; pet autocast shows Blizzard's own marching gold; totem slots: frame, empty slot, hover, pressed, time under the icon, no drain bar, right-click still destroys (needs a Shaman); radial ring: slots in the Blizzard frame, aimed slot lit, flipbook on the aimed slot.
- [ ] **Step 2: Run `lua tests/run.lua` and `luacheck AnotherBars`** — PASS.
- [ ] **Step 3: Commit** `docs: Blizzard skin`

---

Not in this plan: the ring setup and picker windows in Blizzard templates (`ButtonFrameTemplate`, `UIPanelButtonTemplate`, ...) get their own mockup first (APPROVED.md §10); until then they draw in the leather widgets with the Blizzard palette.
