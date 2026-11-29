# Micro Menu and Bag Bar Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Hide checkbox and an Opacity slider on Blizzard's Micro Menu and Bag Bar Edit Mode panels.

**Architecture:** `EditMode/System.lua` learns `spec.system = { name = "<Enum.EditModeSystem key>" }` (no index) next to the action bar form. A new `Bars/Blizzard.lua` defines two `misc` modules that hide / set the alpha of Blizzard's frames, show them fully in Edit Mode and keep a hidden one hidden (hooked `Show`).

**Tech Stack:** Lua 5.1, WoW Forever, LibEditMode; tests `lua tests/run.lua`, lint `luacheck AnotherBars`.

**Spec:** `docs/superpowers/specs/2026-11-29-micro-bags-design.md`

## Global Constraints

- Opacity slider 10-100, step 5, default 100; Hide default off.
- Labels at most 24 characters, a tooltip each, German in `Locales/deDE.lua`.
- Protected frames are changed out of combat only (`ns.Combat.after`).
- Unverified client APIs: `UNVERIFIED (check in client)` and a CHECKLIST line.

## Review Focus

- A hidden bar re-shown by Blizzard (bag / micro button updates) stays hidden outside Edit Mode: test "Blizzard showing a hidden bar hides it again".
- Edit Mode open: a hidden bar shows at full opacity; closing hides it again: test "Edit Mode shows the bar fully, closing restores".
- The client lacks the frame or the enum key: no error, nothing attached: tests "missing frame" and "skips a system the client lacks".

---

### Task 1: System panels by name

**Files:** Modify `AnotherBars/EditMode/System.lua`, `AnotherBars/Core/Modules.lua` (comment); Test `tests/test_system.lua`.

- [ ] Test "a named system gets its settings without an index": a module with `system = { name = "MicroMenu" }` and `ENUM.EditModeSystem.MicroMenu = 4` gives a call with `system == 4`, `index == nil`.
- [ ] Test "skips a system the client lacks": `system = { name = "Nope" }` adds no call.
- [ ] Implement in `System.attachAll`: for `spec.system.name` use `Enum.EditModeSystem[name]` with no index; the action bar form unchanged.

### Task 2: The two modules

**Files:** Create `AnotherBars/Bars/Blizzard.lua` (+ `.toc` after `Bars/Totem.lua`); Test `tests/test_blizzardbars.lua`.

- Modules `micromenu` (label "Micro menu", frames `MicroMenuContainer` else `MicroMenu`, system `MicroMenu`) and `bagbar` (label "Bag bar", frame `BagsBar`, system `Bags`), kind `misc`, defaults `{ hide = false, alpha = 100 }`, one section "Look": `hide` checkbox "Hide bar", `alpha` slider "Opacity".
- Tests: "Hide hides the bar and keeps it hidden" (frame `_shown == false` after create with hide on); "Blizzard showing a hidden bar hides it again" (`frame:Show()` → hidden again); "Opacity sets the alpha" (alpha 40 → `_alpha == 0.4`); "Edit Mode shows the bar fully, closing restores" (onEditMode true → shown, alpha 1; false → hidden again); "turning Hide off shows the bar" (apply after set false → shown); "missing frame" (no global frame: create / apply / onEditMode don't error).

### Task 3: Docs

README (Edit Mode section), DEVELOPMENT (layout table, `system.name`), CHECKLIST (frame names, enum keys, hiding holds, keys still open bags / panels), CHANGELOG bullet, deDE strings.
