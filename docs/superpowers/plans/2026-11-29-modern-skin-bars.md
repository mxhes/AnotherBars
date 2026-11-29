# Modern skin (AnotherBars) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** AnotherBars gets AnotherLedger's Modern skin (Polaris colors, Inter, Rounded edge, 2 px rings) as a choice of its addon-wide Skin, the default for new profiles.

**Architecture:** As in AnotherHUD: each skin names a palette and a font (`Theme.colorsOf(skin)`, `Theme.fontOf(skin)`, `Theme.ringShades(skin)`). AnotherBars has one skin per profile, so `Look.colors()` / `Look.font()` return the active skin's palette and font, and every part that read `Theme.colors` or `Theme.fonts.file` reads those instead.

**Tech Stack:** Lua 5.1, plain-Lua tests (`lua tests/run.lua`), luacheck.

**Spec:** `D:\GitRepos\AnotherHUD\docs\superpowers\specs\2026-11-29-modern-skin-design.md` (section "AnotherBars"); look approved in AnotherHUD `docs/mockups/APPROVED.md` §8 ("for AnotherHUD and AnotherBars").

## Global Constraints

- Polaris: panelTint `1c2234`, panelBorder `3a4566`, gold `e6ba66`, goldLine `5f6f99`, divider `2e3650`, hint `9aa8bd`, buttonFill `232a40`, buttonEdge `2e3650`, buttonEdgeHover `80d1ff`, inputFill `161b2a`, tipTitle `e6ba66`, tipLabel `ccbd9e` (same table as AnotherHUD).
- Modern: border "rounded" (`Media/Skins/Rounded.tga`, backdrop edge 8, inset 1, edge width 1), ring shades `{1, 1}`, buttons "flat", lines "plain", font Inter (`Media/Fonts/Inter-Regular.ttf`).
- Buttons: hover edge in `buttonEdgeHover` plus a faint fill of the same color; active edge, cooldown time and proc glow in the palette's amber (`gold`). Classic, Forge and Slate look exactly as before.
- New profiles start Modern; existing profiles keep their stored skin.
- Lua 5.1, texts through `ns.L` with deDE, no client calls at file load.

## Review Focus

- Switching the skin live (Settings page) repaints everything already built: buttons, glow, cooldown font, autocast badge, totem slots, ring view, ring buttons, setup windows.
- Leather skins unchanged: hover edge `buttonEdgeHover` and `glow` equal the old `goldLine`; hover fill equals the old `Theme.button.hover`.
- Padding 0 (framed bar) on Modern: the bar frame gets the rounded backdrop, edge width 1.
- An unknown / missing saved skin still reads as Classic (old data), never errors.
- The Polaris palette is its own table: changing `Theme.colors` (setColor) does not change Modern.

---

### Task 1: Theme and Look

**Files:** `AnotherBars/Core/Theme.lua`, `AnotherBars/Core/Look.lua`, copy `Media/Skins/Rounded.tga`, `Media/Fonts/Inter-Regular.ttf`, `Inter-SemiBold.ttf`, `Inter-LICENSE.txt` from AnotherHUD; tests `tests/test_theme.lua`, `tests/test_look.lua`.

**Produces:** `Theme.fontFiles = { game, inter }`; `Theme.colors.glow` / `hoverFill` (leather: old goldLine / old `button.hover`); `Theme.palettes = { leather = Theme.colors, polaris }` (polaris hoverFill `80d1ff` at 0.16, glow `e6ba66`); `Theme.skins.modern`; `Theme.skinOrder = { "modern", "classic", "forge", "slate" }`; `Theme.colorsOf(skin)`, `Theme.fontOf(skin)`, `Theme.ringShades(skin)`; `backdropSpec("rounded")`; `Look.colors()`, `Look.font()`; `Look.edges(border, hover)` with the active palette and `buttonEdgeHover` on hover, `{}` for "rounded"; `Look.edgeWidth("rounded") = 1`.

- [ ] Tests first: Polaris values, fallbacks (nil / unknown skin -> leather, game font), polaris is a separate table, leather `glow` / `hoverFill` / `buttonEdgeHover` equal the old values, Polaris text contrast, Look on a Modern profile. Watch them fail, implement, green.
- [ ] Commit `feat: Modern skin theme (Polaris palette, Inter, rounded edge)`.

### Task 2: Skinned parts paint from the skin

**Files:** `Skin/Base.lua`, `Skin/BarFrame.lua`, `Skin/Button.lua`, `Skin/Draw.lua` (cooldown font per font file + color), `Skin/Glow.lua` (`Glow.paint(glow)` tints with `glow`, called from layout), `Skin/Autocast.lua`, `Skin/TotemSlot.lua`, `Skin/RingView.lua`, `UI/RingButtons.lua`, `UI/RingSetup.lua`, `UI/RingPicker.lua`; tests in the matching `tests/test_*.lua`.

- Rounded on a button and the bar frame: the backdrop from `Theme.backdropSpec("rounded")`, border color `panelBorder` (hover `buttonEdgeHover`).
- Ring lines (autocast badge, ring view hub / line): `Theme.ringShades(skin)`.
- Every `Theme.colors.X` -> `Look.colors().X`, `fonts.file` -> `Look.font()`; hover edges `buttonEdgeHover`; hover fills `hoverFill`; the glow and the aim wedge `glow`.

- [ ] Tests first (Modern profile): button backdrop is the Rounded strip, hover edge `80d1ff`, active edge `e6ba66`, glow tinted `e6ba66` and re-tinted after a skin switch, texts in Inter, autocast badge 2 lines, ring wedge `e6ba66`, setup window texts Polaris hint. Then implement, green.
- [ ] Commit `feat: bars, glow and rings paint with the skin's colors and font`.

### Task 3: Choice, default, docs

**Files:** `Core/DB.lua` (new profiles `skin = "modern"`; missing / invalid stays "classic"), `UI/Settings.lua` (proxy default "modern"), `Locales/deDE.lua` (`["Modern"] = "Modern"` with the same-word exception if a test demands it), mockup kit (AnotherHUD's `kit.js` / `kit.css` / `fonts/` copied), `docs/mockups/APPROVED.md` (points to AnotherHUD §8), README, DEVELOPMENT (palettes, `Look.colors`), CHECKLIST (Modern in the client), CHANGELOG, CLAUDE.md status.

- [ ] Tests first: a new profile is Modern, an old profile keeps "classic", a stored unknown skin reads Classic, Settings lists Modern first. Then implement, green, lint.
- [ ] Commit `feat: Modern skin choice, default for new profiles` and `docs: Modern skin`.
