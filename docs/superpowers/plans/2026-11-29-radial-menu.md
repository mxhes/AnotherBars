# Radial Menu Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rings of mounts, toys, bag items and spells that open around the cursor on a key (or an optional on-screen button), out of combat, filled by drag or a setup menu, per character with copy.

**Architecture:**

- **Pure rules (tested with `h.load`):**
  - `Core/Rings.lua`: geometry, aim and the ring list edits.
  - `Core/RingStore.lua`: saved rings per character, and copying them.
  - `Core/RingSlot.lua`: slot to secure attributes, cursor to slot, slot info.
  - `Core/RingCatalog.lua`: the picker lists and search.
- **Client code:**
  - `Skin/RingView.lua` draws one ring in the approved look (APPROVED.md §8).
  - `Bars/Rings.lua` is the module. Per ring it has one hidden secure launcher bound to the ring's key (approach A), plus the drag and drop and the combat rules.
  - `UI/RingButtons.lua`: the optional on-screen buttons in Edit Mode.
  - `UI/RingSetup.lua` and `UI/RingPicker.lua`: the setup windows.

**Tech Stack:** Lua 5.1, plain-Lua tests (`tests/run.lua`, `tests/fakes.lua`), luacheck, Python 3 + Pillow for the new textures.

**Spec:** `docs/superpowers/specs/2026-11-29-radial-menu-design.md`. The look is in `docs/mockups/APPROVED.md` §8 (mockup `docs/mockups/8-radial.html`).

## Global Constraints

**Code**
- Lua 5.1; `lua tests/run.lua` passes and `luacheck AnotherBars` is clean after every task.
- New WoW globals go in `.luacheckrc` `read_globals`.
- Client calls happen only inside functions, never at file load.
- Every new file goes into the `.toc` (after `Core/DB.lua` for Core files, before `EditMode/` for Bars/Skin/UI files) and into the layout table in `docs/DEVELOPMENT.md`.
- Every unconfirmed API gets `UNVERIFIED (check in client)` and a line under a new `docs/CHECKLIST.md` section "Radial menu".
- Texts go through `ns.L`, with German in `Locales/deDE.lua`.

**Behaviour**
- Out of combat only. Anything that touches a secure frame (create, show / hide, anchor, size, attributes, override bindings) runs through `ns.Combat.after(key, fn)`. Entering combat (`PLAYER_REGEN_DISABLED`) closes an open ring.
- A ring key pressed in combat shows "Rings don't open in combat." at most once every 5 s; nothing else happens. The override binding stays.
- At most 12 slots per ring. A slot is `{ kind = "mount"|"toy"|"item"|"spell", id = <number> }`: mount = mount ID, toy = item ID, item = item ID, spell = spell ID.
- Saved data lives in the account-wide `AnotherBarsDB.rings[charKey]`, where `charKey` = `"Name-Realm"`. Each value is `{ list = { ring, ... } }`, and a ring is `{ uid = <number>, name = <string>, key = <string|nil>, button = false, slots = { slot, ... } }`.

**Look (APPROVED.md §8)**
- Slots are 32 px in the approved button look. The first slot is at the top, then clockwise.
- The radius is at least 66 px, otherwise `(32 + 20) * n / (2 * pi)`, rounded.
- Hub: a 34 px disc with the ring name in `gold` 8 pt. The aimed slot's name sits under it in white 10 pt.
- The on-screen button is 36 px.
- The dead zone is 20 px (builder's call, in `Theme.rings`). A key let go within 0.25 s with the mouse still in the dead zone counts as a tap.

**Docs**
- Each task updates the docs for its own part: README (player guide), DEVELOPMENT, CHECKLIST, and one CHANGELOG bullet in the last task.

## Review Focus

1. **A ring key pressed while a ring is open, or two ring keys at once.** Only one ring is ever open; opening another closes the first, and nothing is used. (Test in Task 5.)
2. **Combat starts while the key is held.** The ring closes. Letting go in combat uses nothing and does not error. (Test in Task 5.)
3. **A saved slot whose thing is gone** (a toy no longer owned, an item not in the bags, a mount or spell not known): the slot shows greyed out, using it does nothing, and nothing errors. (Test in Task 3.)
4. **Deleting a ring that has a key and a button:** its binding, launcher and Edit Mode frame go away, and no binding is left behind. (Test in Task 6.)
5. **A key taken from another ring:** it is refused, and the older ring keeps its key. (Test in Task 2.)

---

### Task 1: Ring rules and theme values

**Files:**
- Create `AnotherBars/Core/Rings.lua`.
- Modify `AnotherBars/Core/Theme.lua`: add `Theme.rings = { slot = 32, gap = 20, minRadius = 66, hub = 34, deadZone = 20, tapTime = 0.25, maxSlots = 12, buttonSize = 36, hubFont = 8, nameFont = 10, buttonFont = 9 }`.
- Test: `tests/test_rings.lua`.

**Interfaces:**
- Produces, in `ns.Rings`:
  - `radius(n) -> number`;
  - `slotPos(n, k, r) -> x, y`: offsets from the centre, with y up as in WoW. Slot 1 is at (0, r), then clockwise;
  - `aim(n, dx, dy) -> k|nil`: nil inside the dead zone or when n == 0;
  - `wedgeAngle(n, k) -> radians`: the clockwise angle from the top to slot k;
  - `clampCentre(x, y, r, screenW, screenH) -> x, y`;
  - `addSlot(ring, slot, at) -> ok`, `removeSlot(ring, k)`, `moveSlot(ring, k, dir)` (dir is -1 or 1), `swapSlot(ring, k, slot) -> old`.

- [ ] **Step 1: Write the failing tests** in `tests/test_rings.lua` (load `Core/Util.lua`, `Core/Theme.lua`, `Core/Rings.lua`):
  - `"radius grows with the slot count"`: `radius(3) == 66`, `radius(8) == 66`, `radius(12) == 99`;
  - `"slot 1 is at the top, then clockwise"`: `slotPos(4, 1, 66)` is about (0, 66) and `slotPos(4, 2, 66)` is about (66, 0), within 0.01;
  - `"aim picks the nearest direction"`: `aim(8, 0, 50) == 1`, `aim(8, 40, 40) == 2`, `aim(8, -40, 40) == 8`, `aim(8, 5, 5) == nil` (dead zone), `aim(1, -30, -30) == 1`, `aim(0, 30, 0) == nil`;
  - `"the ring stays on screen"`: `clampCentre(10, 10, 66, 1000, 800)` returns `66 + 16 + 4` for both x and y (radius + half a slot + 4 px margin); a centre that is already inside the screen is returned unchanged;
  - `"slots: add up to 12, remove, move, swap"`:
    - `addSlot` on a full ring returns false;
    - `moveSlot(ring, 1, -1)` does nothing;
    - `swapSlot` returns the old slot.
- [ ] **Step 2: Run** `lua tests/run.lua`. Expected: the new tests FAIL (module missing).
- [ ] **Step 3: Implement** `Core/Rings.lua` and the `Theme.rings` table. Add `Core/Rings.lua` to the `.toc` after `Core/Totems.lua`.
- [ ] **Step 4: Run** `lua tests/run.lua` and `luacheck AnotherBars`. Expected: all pass, no warnings.
- [ ] **Step 5: Commit** `feat: radial menu ring rules`.

### Task 2: Saved rings per character and copy

**Files:**
- Create `AnotherBars/Core/RingStore.lua`.
- Modify `AnotherBars/Core/DB.lua`: add `rings = {}` to `DB.defaults`, and make sure it is a table in `init`.
- Test: `tests/test_ringstore.lua`.

**Interfaces:**
- Consumes `ns.Rings.addSlot` and the related list edits.
- Produces, in `ns.RingStore`:
  - `charKey() -> "Name-Realm"`, from `UnitName("player")` and `GetRealmName()`;
  - `mine() -> list` (creates `{ list = {} }` on first use);
  - `get(uid) -> ring|nil`;
  - `new(name) -> ring`: a new `uid` = the highest uid in this character's list + 1, then `button = false, slots = {}`;
  - `delete(uid)`, `rename(uid, name)`;
  - `setKey(uid, key) -> ok, takenBy`: refuses a key another ring of this character has; `nil` clears it;
  - `others() -> { charKey, ... }`: the characters other than this one that have rings, sorted;
  - `copyFrom(charKey)`: deep copy of the whole list. The keys are dropped (the binding is per character). It replaces this character's list.
  - `onChange(fn)`: the callbacks run after every change.

- [ ] **Step 1: Write the failing tests:**
  - `"rings are kept per character"`: with two fake character keys, each sees only its own list;
  - `"a key on two rings is refused"`: `setKey(b, "SHIFT-F")` after `setKey(a, "SHIFT-F")` returns `false, a`, and ring a keeps the key;
  - `"copy replaces this character's rings and drops the keys"`;
  - `"others lists only characters with rings, sorted, without me"`;
  - `"delete fires onChange"`.
- [ ] **Step 2: Run** the tests. Expected: FAIL.
- [ ] **Step 3: Implement.** Add the file to the `.toc` after `Core/DB.lua`. Add `UnitName` and `GetRealmName` to `read_globals` if they are missing.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu rings saved per character`.

### Task 3: Slot actions, cursor and info

**Files:**
- Create `AnotherBars/Core/RingSlot.lua`.
- Test: `tests/test_ringslot.lua`, with fakes for the APIs below.

**Interfaces:**
- Produces, in `ns.RingSlot`:
  - `attributes(slot) -> table`: the secure button attributes;
    - spell: `{ type = "spell", spell = id }`;
    - item: `{ type = "item", item = "item:" .. id }`;
    - toy: `{ type = "toy", toy = id }`;
    - mount: `{ type = "spell", spell = <the mount's spell ID from C_MountJournal.GetMountInfoByID(id)> }`;
    - anything unknown: `{}`, which uses nothing;
  - `fromCursor() -> slot|nil`, from `GetCursorInfo()`:
    - `"item", itemID`: toy when `PlayerHasToy(itemID)`, else item;
    - `"spell", _, _, spellID`: spell;
    - `"mount", mountID`: mount;
    - anything else: nil;
  - `pickup(slot)`: puts the thing on the cursor (`C_Spell.PickupSpell` / `PickupItem` / `C_MountJournal.Pickup` / `C_ToyBox.PickupToyBoxItem`);
  - `info(slot) -> { icon, name, usable, count, cdStart, cdDuration }`, where usable is a plain boolean.
- Every API above is `UNVERIFIED (check in client)` on Forever, with a CHECKLIST line each. Missing APIs give `usable = false` and the question mark icon. Cooldown and count values may be secret: pass them on, never do arithmetic on them.

- [ ] **Step 1: Write the failing tests:**
  - `"each kind maps to its secure attributes"`;
  - `"cursor item that is a toy becomes a toy slot"`;
  - `"an unknown cursor type gives nil"`;
  - `"a toy not owned, an item not in the bags, an unknown mount or spell are unusable, without errors"` (Review Focus 3);
  - `"a missing API leaves the slot unusable with the question mark icon"`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Add the file to the `.toc` after `Core/RingStore.lua`, and the APIs to `read_globals`.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu slot actions`.

### Task 4: Ring textures and the ring view

**Files:**
- Create `tools/render_rings.py` (adapted from AnotherHUD's `tools/render_units.py`; Pillow, 32-bit TGA), which writes:
  - `AnotherBars/Media/Rings/Band.tga`: 256 x 256, a soft white ring band, alpha 0 at the inside, 0.7 at the line and 0 at the outside, tinted `panelTint` in game;
  - `AnotherBars/Media/Rings/Wedge<n>.tga` for n = 1..12: 128 x 128, a white sector of 360/n degrees pointing up, alpha 0.5 at the centre side fading to 0.12 at the edge, with a 19/66 radius hole in the middle. It is tinted `goldLine` and turned with `SetRotation`.
- Create `AnotherBars/Skin/RingView.lua`.
- Modify `AnotherBars/Core/Theme.lua`: `textures.ringBand`, and `ringWedge(n)` for the wedge path.
- Test: `tests/test_ringview.lua`.

**Interfaces:**
- Consumes `ns.Rings.*`, `ns.RingSlot.info`, `Skin/Base` and `Skin/Button`-style skinning (the approved button look on our own buttons, as `Skin/TotemSlot.lua` does), `Skin/Glow` (gold pulse), and the disc stack ring lines as in `Skin/Autocast.lua`.
- Produces, in `ns.Skin.RingView`:
  - `create(parent) -> view`: a holder frame at DIALOG strata, 12 slot buttons created once (named `AnotherBarsRingSlot<i>`, `SecureActionButtonTemplate`), the hub, the name text, the band, the ring lines, the wedge, and the "+" slot;
  - `layout(view, ring, opts)` with `opts.plus` (boolean): places the slots, sets their attributes from `RingSlot.attributes`, and sets their art from `RingSlot.info`. Out of combat only;
  - `showAt(view, x, y)`: clamped with `Rings.clampCentre`;
  - `hide(view)`;
  - `setAim(view, k|nil)`: hover look, gold pulse, wedge rotation and the name text. A greyed slot still lights up;
  - `slotAt(view, k) -> button`.
- Empty ring: the hub plus the hint panel "Drag something here or" with an "Open setup" button, which calls `ns.UI.RingSetup.open(uid)`.

- [ ] **Step 1: Write the failing tests** with the frame fakes:
  - `"layout places n slots on the radius and hides the rest"`;
  - `"setAim shows the name and the wedge only when aimed"`;
  - `"plus takes the next place"`;
  - `"an empty ring shows the hint"`;
  - `"layout in combat is queued"`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Run `python tools/render_rings.py` and commit the TGAs. Add the files to the `.toc` after `Skin/TotemSlot.lua`.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu ring view`.

### Task 5: The rings module: launcher, keys, aim, combat, drag

**Files:**
- Create `AnotherBars/Bars/Rings.lua`.
- Test: `tests/test_ringmodule.lua`.

**Interfaces:**
- Consumes `ns.RingStore`, `ns.RingSlot`, `ns.Skin.RingView`, `ns.Rings.aim`.
- Produces:
  - `ns.Modules.define{ id = "rings", label = "Rings", kind = "misc", ... }`;
  - `ns.RingsModule.open(uid, mode)`, with mode `"hold"` or `"tap"`;
  - `ns.RingsModule.close()`, `ns.RingsModule.refresh()`, `ns.RingsModule.openUid() -> uid|nil`.
- **Launcher:** one hidden `SecureActionButtonTemplate` per ring, named `AnotherBarsRingLauncher<uid>`.
  - It is registered for `"AnyDown", "AnyUp"` and bound with `SetOverrideBindingClick(launcher, false, ring.key, launcher:GetName())`, out of combat.
  - Its `PreClick(self, button, down)`:
    - **down:** open the ring ("hold") at the cursor and clear the `type` attribute;
    - **up:**
      - if a tap was detected (released within `tapTime` while still in the dead zone), switch to "tap" mode and clear `type`;
      - else copy `RingSlot.attributes` of the aimed slot onto the launcher, or clear `type` when nothing is aimed;
    - after the click, the `PostClick` of an up press closes a "hold" ring.
- **Aim:** an `OnUpdate` on the view while it is open runs `Rings.aim` on the cursor offset from the ring centre (scaled by `UIParent:GetEffectiveScale()`) and calls `RingView.setAim`.
- **Tap mode:** a click on a slot uses it, because the slot buttons carry their own attributes. Escape (`UISpecialFrames`-style or an `OnKeyDown` on the view) or a click outside the ring closes it.
- **Combat:**
  - `PLAYER_REGEN_DISABLED` closes the ring.
  - In combat the launcher's `PreClick` only prints the message, at most once every 5 s.
  - Nothing is touched; the launcher's `type` is cleared when the ring closes, before combat.
- **Drag:**
  - Each slot's `OnReceiveDrag` swaps or adds via `RingSlot.fromCursor`.
  - `CURSOR_CHANGED` re-lays the open ring with `opts.plus` while the cursor holds something it can take and the ring has fewer than 12 slots.
  - Dragging a slot (`RegisterForDrag("LeftButton")`, OnDragStart) calls `RingSlot.pickup`, then removes the slot.
- Store changes (`RingStore.onChange`) rebuild the launchers and bindings out of combat.

- [ ] **Step 1: Write the failing tests:**
  - `"a key down opens the ring, an up uses the aimed slot"` (the launcher's attrs equal the slot's);
  - `"letting go in the dead zone uses nothing and closes"`;
  - `"a tap leaves the ring open"`;
  - `"opening a second ring closes the first"` (Review Focus 1);
  - `"combat closes the ring and a key in combat only shows the message, once per 5 s"` (Review Focus 2);
  - `"a drop on a slot swaps, a drop on plus adds"`;
  - `"bindings follow store changes out of combat"`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Add the file to the `.toc` after `Bars/Totem.lua`.
  - Add the APIs to `read_globals`: `SetOverrideBindingClick`, `ClearOverrideBindings`, `GetCursorPosition`, `CursorHasItem`, and any others used.
  - Mark the key down / up `PreClick` behaviour UNVERIFIED, with a CHECKLIST line.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu rings open on their key`.

### Task 6: On-screen ring buttons in Edit Mode

**Files:**
- Create `AnotherBars/UI/RingButtons.lua`.
- Modify `AnotherBars/EditMode/Glue.lua`: add `Glue.addFrame(id, frame, label, defaultPosition)` and `Glue.removeFrame(id)`. These are for frames that are not modules; positions are saved per Edit Mode layout under the id `"ring:<uid>"`.
- Test: `tests/test_ringbuttons.lua`, plus a Glue test.

**Interfaces:**
- Consumes `RingStore` (`ring.button`), `RingsModule.open(uid, "tap")`, `Glue.addFrame` / `removeFrame`.
- Produces `ns.UI.RingButtons.refresh()`. It creates one 36 px button per ring with `button == true`, in the approved button look:
  - icon: the first slot's icon, or the ring texture when the ring is empty;
  - the key in the hotkey corner (short form, e.g. `S-F`);
  - the ring name under it in 9 pt.
- A click opens the ring around the button in "tap" mode. Buttons of rings that were turned off or deleted are hidden and removed from Edit Mode (Review Focus 4).
- Default position: `{ point = "CENTER", x = -200 + 50 * (index - 1), y = -150 }` (builder's call).

- [ ] **Step 1: Write the failing tests:**
  - `"a ring with button on gets a button in Edit Mode"`;
  - `"deleting the ring removes its button, launcher and binding"` (Review Focus 4);
  - `"a click opens the ring in tap mode"`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Add the file to the `.toc` after `Bars/Rings.lua`.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu on-screen buttons`.

### Task 7: Picker lists

**Files:**
- Create `AnotherBars/Core/RingCatalog.lua`.
- Test: `tests/test_ringcatalog.lua`.

**Interfaces:**
- Produces, in `ns.RingCatalog`:
  - `list(tab) -> { { slot, name, icon, usable }, ... }` for tab `"mounts"`, `"toys"`, `"items"` or `"spells"`, sorted by name;
    - mounts: collected ones, from `C_MountJournal.GetMountIDs` / `GetMountInfoByID`; mounts not usable here are greyed;
    - toys: owned ones (`C_ToyBox`, or `PlayerHasToy` over the toy box list);
    - items: bag items with a use (`C_Container.GetContainerItemInfo`, `C_Item.GetItemSpell`), one per item ID;
    - spells: known, not passive (`C_SpellBook`), one per spell ID;
  - `filter(list, text) -> list`: case-insensitive substring on the name; empty text returns the list.
- Every API is UNVERIFIED on Forever (CHECKLIST lines). A missing API gives an empty list.

- [ ] **Step 1: Write the failing tests:**
  - `"filter is case-insensitive and keeps order"`;
  - `"items: one row per item ID, only items with a use"`;
  - `"spells: passive spells left out"`;
  - `"a missing API gives an empty list"`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Add the file to the `.toc` after `Core/RingSlot.lua`.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu picker lists`.

### Task 8: Setup menu, picker window, copy, slash and Settings entry

**Files:**
- Create `AnotherBars/UI/RingSetup.lua` and `AnotherBars/UI/RingPicker.lua`.
- Modify `AnotherBars/Core/Core.lua` (add `Core.commands.rings`), `AnotherBars/UI/Settings.lua` (add a "Rings..." button that opens the setup), and the docs.
- Test: `tests/test_ringsetup.lua`.

**Interfaces:**
- Consumes `RingStore`, `RingCatalog`, `RingsModule.refresh`, `RingButtons.refresh`.
- Produces `ns.UI.RingSetup.open(uid|nil)` and `ns.UI.RingPicker.open(uid)`.
- **The setup window** follows the mockup layout (APPROVED.md §8), in the skin's panel, at DIALOG strata, movable, closed by Escape.
  - Left side: the ring list, "+ New ring" (name "Ring <n>"), "Copy from character..." and the note "Rings are this character's."
  - Right side:
    - Name field;
    - Key field with "Clear": a press-a-key field that builds the key with modifiers (`SHIFT-`, `CTRL-`, `ALT-` in that order) and takes mouse buttons 3-5. When `GetBindingAction(key)` is set, it asks "<key> is bound to <action>. Use it for this ring?" before taking it. A key taken by another ring shows "Already used by <ring>.";
    - "Show on-screen button (move it in Edit Mode)";
    - the slot rows with up / down / remove;
    - "Slots (n of 12)";
    - "+ Add slot", greyed at 12;
    - "Delete ring", with a confirm.
- **Copy:** a small list of `RingStore.others()`. Picking one asks "Replace your rings with <name>'s?" and then calls `copyFrom`. With no other characters it shows "No other character has rings yet."
- **The picker window:** tabs Mounts / Toys / Items / Spells, a search box (filters as you type), and rows with an Add button. Add puts the slot at the end and keeps the picker open. At 12 slots the Add buttons grey out.
- Nothing in these windows is secure. Store changes reach the secure frames through `RingsModule.refresh` (out of combat). The windows close when combat starts.
- **Docs:**
  - README: a "Rings" section (opening, aiming, tap, filling, setup, copy, combat note);
  - DEVELOPMENT: layout rows and a "Radial menu" paragraph;
  - CHECKLIST: the "Radial menu" client checks (hold / aim / release; tap; drag; each kind used; greyed slots; keys and Escape; combat message; on-screen button in Edit Mode; copy; taint log clean);
  - CHANGELOG: one bullet;
  - CLAUDE.md status line.
- Every new text goes in `Locales/deDE.lua`.

- [ ] **Step 1: Write the failing tests:**
  - `"new ring, rename, delete through the setup"`;
  - `"key capture builds SHIFT-F and refuses a taken key"`;
  - `"copy asks first, then replaces"`;
  - `"picker add stops at 12"`;
  - `"/abars rings opens the setup"`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Add the files to the `.toc` after `UI/Settings.lua`.
- [ ] **Step 4: Run** the tests and luacheck. Expected: pass.
- [ ] **Step 5: Commit** `feat: radial menu setup and picker`.
