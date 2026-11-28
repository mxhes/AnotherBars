# Buff Proc Glow Implementation Plan (Plan 7)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The approved gold pulse (APPROVED.md §4) also shows on the spells
a proc buff makes free or instant (Clearcasting, Shadow Trance), while that
buff is up on the player.

**Architecture:** This extends Plan 3b. `Core/Reactive.lua` gets a second
list next to the reactive spells. Each entry is a buff id per class with the
spells worth spending it on (the player's choice, 2026-11-28: a short list
per buff). A pure rule turns an aura lookup into up / down / unknown.
`Skin/Procs.lua` reads `C_UnitAuras.GetPlayerAuraBySpellID` on `UNIT_AURA`
for the player and keeps one state per buff. A button glows when any of the
three sources says so: the game's proc event, the reactive rule, or a buff
of its spell. Spells match by name, as in Plan 3b, so every rank glows.

**Tech Stack:** Lua 5.1, WoW Forever (Interface 16001), plain-Lua tests,
luacheck.

**Spec:** `docs/superpowers/specs/2026-11-26-anotherbars-design.md` (Button
skin: the gold pulse proc glow), the Plan 3b plan
(`docs/superpowers/plans/2026-11-26-reactive-procs.md`) and its BACKLOG line
"Buff procs for the proc glow".

## Global Constraints

- Lua 5.1. The glow art is unchanged (approved), so no mockup.
- Secret values: the aura lookup, spell ids, names and usable values pass
  `Util.isSecret` / `Util.plain` / `Util.plainString` before any branch. A
  secret aura result keeps the buff's last state. No arithmetic or
  comparison on aura fields (duration, expiration, stacks): only "is there
  an aura" is read.
- Event handlers only call `Button.setProc`, which is allowed in combat.
- The list is our own, from game knowledge (no other addon's lists).
- Every unconfirmed API gets `UNVERIFIED (check in client)` and a
  CHECKLIST line. The player confirmed on 2026-11-28 that
  `C_UnitAuras.GetPlayerAuraBySpellID` exists. Whether it returns plain
  values for these buffs is not known yet (no character with these buffs
  ready).
- Commits `feat:` / `docs:`, ending with
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## The list (Claude's proposal, the player did not change it)

Buff ids are the buff's own (the aura on the player), not the talent's.
Spell ids are rank 1.

| Class | Buff (id) | Spells (id) |
| --- | --- | --- |
| DRUID | Clearcasting, Omen of Clarity (16870) | Healing Touch 5185, Regrowth 8936, Starfire 2912, Shred 5221 |
| MAGE | Clearcasting, Arcane Concentration (12536) | Arcane Missiles 5143, Fireball 133, Frostbolt 116, Pyroblast 11366 |
| SHAMAN | Clearcasting, Elemental Focus (16246) | Lightning Bolt 403, Chain Lightning 421 |
| WARLOCK | Shadow Trance, Nightfall (17941) | Shadow Bolt 686 |

## Calls made in this plan (the player may overrule)

- **Glow while the buff is up and the spell is not known to be unusable.**
  `IsUsableAction` false hides it, for example Starfire in Cat Form. An
  unknown (secret) usable value still glows. Cooldowns are ignored: these
  spells have none worth noting.
- **No setting.** As in Plan 3b, the glow is part of the look.
- **One state per buff.** Several buffs could list the same spell. The spell
  then glows while any of them is up.

## Review Focus

1. **A buff spell in a macro:** it glows like the spell (through
   `Procs.spellOf`, as for reactive spells). Test in Task 2.
2. **A secret aura result in combat:** no error, and the buff keeps its
   last state. Tests in Task 1 (the rule returns nil) and Task 2 (the glow
   does not change).
3. **The buff ends while the button glows:** `UNIT_AURA` re-reads it and
   the glow goes, unless a reactive or event proc still holds it. Test in
   Task 2.
4. **A class without buff procs** (Warrior): no buff lookups and no error.
   Its reactive glow is unchanged. Test in Task 2.
5. **`C_UnitAuras` missing:** buffs count as down, with no error. Test in
   Task 2.

---

### Task 1: The buff list and rule (`Core/Reactive.lua`)

**Files:**
- Modify: `AnotherBars/Core/Reactive.lua`
- Test: `tests/test_reactive.lua` (extend)

**Interfaces:**
- Produces:
  - `Reactive.BUFFS[classToken]`: a list of `{ buff = <id>, name =
    <string>, spells = { { id, name }, ... } }`, as in the table above
  - `Reactive.buffsFor(classToken)`: a list of `{ buff = <id>, spells =
    { <id>, ... } }`, `{}` for an unknown or nil class
  - `Reactive.buffUp(aura, isSecret)`: nil when `isSecret` is true (a
    secret result), true when `aura` is a table, false when it is nil

- [ ] **Step 1: Write the failing tests:**
  - `"buffsFor gives the buff and its spell ids"`: `buffsFor("WARLOCK")`
    equals `{ { buff = 17941, spells = { 686 } } }`, and
    `buffsFor("WARRIOR")` equals `{}`, as does `buffsFor(nil)`.
  - `"every buff entry has an id, a name and spells"`: loop over
    `Reactive.BUFFS`. Each entry has a numeric `buff`, a string `name` and
    at least one spell, and each spell has a numeric `id` and a string
    `name`.
  - `"buffUp: a table is up, nil is down, a secret is unknown"`:
    `buffUp({}, false) == true`, `buffUp(nil, false) == false` and
    `buffUp({}, true) == nil`.
- [ ] **Step 2: Run** `lua tests/run.lua </dev/null`. Expected: the new
  tests FAIL.
- [ ] **Step 3: Implement.** Add the list with a short "TO ADD A BUFF"
  comment like the existing one.
- [ ] **Step 4: Run** the suite and `luacheck AnotherBars`. Expected: all
  pass.
- [ ] **Step 5: Commit** `feat: buff proc list and rule`.

### Task 2: Buff procs in the glow (`Skin/Procs.lua`)

**Files:**
- Modify: `AnotherBars/Skin/Procs.lua`, `.luacheckrc` (only if a new
  global is read without `rawget`)
- Test: `tests/test_procs.lua` (extend)

**Interfaces:**
- Consumes: Task 1 `Reactive.buffsFor` and `Reactive.buffUp`
- Produces:
  - `Procs.buffNames`: `[spell name] = { <buff id>, ... }` for the
    player's class, built in `buildNames`
  - internal `buffActive[buffId] = true | false`, read on start,
    `PLAYER_ENTERING_WORLD` and `UNIT_AURA` for `player`
    (`RegisterUnitEvent`)
  - `update(b)`, which now glows on `byEvent or byUse or byBuff`. `byBuff`
    holds when the button's spell name is in `buffNames`, any of its buffs
    is active, and `IsUsableAction` is not plainly false.

Reading a buff:
```lua
-- UNVERIFIED (check in client): C_UnitAuras.GetPlayerAuraBySpellID(id)
-- returns the aura table while the buff is up, nil otherwise.
local api = rawget(_G, "C_UnitAuras")
local aura = api.GetPlayerAuraBySpellID(id)
local up = ns.Reactive.buffUp(aura, ns.Util.isSecret(aura))
if up ~= nil then buffActive[id] = up end
```

- [ ] **Step 1: Write the failing tests** in `tests/test_procs.lua`,
  reusing its fake client (class token, `GetActionInfo`, `C_Spell`,
  `IsUsableAction`). Add a fake
  `C_UnitAuras.GetPlayerAuraBySpellID` that reads a table the test changes.
  - `"a Warlock's Shadow Bolt glows while Shadow Trance is up"`: the buff
    is up, then `UNIT_AURA` fires for `player`, and the glow is on. The
    buff goes, `UNIT_AURA` fires again, and the glow is off.
  - `"a buff spell in a macro glows too"`
  - `"a spell the buff doesn't list stays dark"`: a Warlock's Corruption
    stays dark while Shadow Trance is up.
  - `"unusable hides the buff glow; an unknown usable keeps it"`
  - `"a secret aura result keeps the last state"`: up, then a secret
    result, and the glow stays on.
  - `"a Warrior has no buff lookups; Overpower still glows when usable"`:
    count the calls to `GetPlayerAuraBySpellID` (expect 0).
  - `"no C_UnitAuras: buffs count as down, no error"`
- [ ] **Step 2: Run** the suite. Expected: the new tests FAIL. The existing
  procs tests pass.
- [ ] **Step 3: Implement** in `Skin/Procs.lua`:
  - build `buffNames` next to `names`
  - add `readBuffs()`
  - add `UNIT_AURA` with `RegisterUnitEvent("UNIT_AURA", "player")`
    (through `pcall`, as `UNIT_HEALTH` is registered)
  - make `PLAYER_ENTERING_WORLD` and `start` call `readBuffs()`
  - add the `byBuff` term
  - update the file's header comment to name the third source
- [ ] **Step 4: Run** the suite and luacheck. Expected: all pass.
- [ ] **Step 5: Commit** `feat: buff procs glow their spells`.

### Task 3: Docs

**Files:** `README.md`, `CHANGELOG.md`, `docs/DEVELOPMENT.md`,
`docs/CHECKLIST.md`, `docs/BACKLOG.md`, `CLAUDE.md`

- [ ] **Step 1:** Update each file:
  - **README:** in "The look", add that spells made free or instant by
    Clearcasting or Shadow Trance pulse while the buff is up. Name the four
    classes.
  - **CHANGELOG:** one bullet.
  - **DEVELOPMENT:** in the proc glow paragraph, the third source, and
    "Adding a buff proc" (one entry in `Reactive.BUFFS`).
  - **CHECKLIST:** a "Plan 7 buff procs" section, not run yet:
    - with each class's buff up, its listed spells glow and others don't;
      the glow goes when the buff is used up
    - the same in combat
    - `/dump C_UnitAuras.GetPlayerAuraBySpellID(<buff id>)` prints a table
      while the buff is up (or note "secret")
    - no Lua errors
  - **BACKLOG:** remove the "Buff procs" line.
  - **CLAUDE.md:** the status says Plan 7 is built and waiting for the
    client check.
- [ ] **Step 2: Run** the suite and luacheck. Expected: all pass.
- [ ] **Step 3: Commit** `docs: Plan 7 buff procs`.
