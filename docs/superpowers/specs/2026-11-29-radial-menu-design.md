# Radial menu (design)

Talked through with the player on 2026-11-29. It started as an AnotherHUD
backlog item; the player moved it to AnotherBars (it holds things you use,
like action buttons).

## Intent

Quick access to the things a player uses between fights (mounts, toys,
usable bag items, spells) without giving them action bar slots. A key held
down opens a ring of slots around the cursor; moving the mouse toward a slot
picks it; letting go of the key uses it.

It is **not for combat**. In combat the rings don't open.

## Goals

- **Several rings.** Each ring has a name (e.g. "Mounts", "Toys"). Rings can
  be added, renamed and deleted in the setup menu.
- **Rings grow** with what is put in them: from 1 slot up to **12 slots**
  (builder's limit, the player's "grow" request; past 12 picking by direction
  gets unreliable). Slots are spread evenly around the circle, first slot at
  the top, clockwise.
- **What a slot can hold:** a mount, a toy, a usable bag item, a spell (spell
  book, including talent spells). Transmog is out (the player scrapped it).
- **Opening a ring:**
  - **A key per ring**, set in the setup menu.
    - Key held: the ring opens centred on the cursor. The slot in the
      direction of the mouse is highlighted. Letting go uses it and closes
      the ring. Letting go with the mouse still near the centre (a dead zone)
      uses nothing and closes the ring.
    - A short tap (key let go before the mouse moved out of the dead zone)
      leaves the ring open; a click on a slot uses it, a click elsewhere or
      Escape closes it. (Builder's call: tap and hold share one key.)
  - **An optional on-screen button per ring**, off by default, turned on per
    ring in the setup menu. Clicking it opens the ring around the button
    (tap behaviour: click a slot). The button is moved in Edit Mode, like the
    totem bar.
- **Filling slots:**
  - **Drag** a spell, item, mount or toy (from the spell book, bags, mount
    journal, toy box or an action button) onto a ring slot while the ring is
    open, or onto a ring's "+" slot to add one. Dragging a slot off the ring
    removes it (as on action bars); with a thing on the cursor, dropping on a
    filled slot swaps (builder's call: action bar habits).
  - **Setup menu**: a window of ours with the list of rings on the left and
    the chosen ring on the right (its slots in order, its key, its button
    toggle). "Add slot" opens a picker with tabs **Mounts, Toys, Items,
    Spells**, each a scrolling list with icon and name, and a **search box**.
    Only things this character can use are listed: owned and usable mounts,
    owned toys, usable items in the bags, known spells (passive spells left
    out). Slots can be reordered and removed in the setup menu.
  - Opened with `/abars rings` and from a button in the AnotherBars Settings
    window.
- **Per character.** Each character has its own rings. The setup menu can
  **copy the rings of another character** (a list of the player's other
  characters that have rings; copying replaces this character's rings after a
  confirm).
- **Slots show** the icon, the cooldown, the item count (items), and are
  greyed out when unusable right now (item not in the bags, mount not usable
  here, spell not known). An empty ring shows only its "+" slot.
- **Look:** the ring and the setup menu use the approved AnotherBars button
  look and Theme. **Mockups first**: the ring (closed / open / a highlighted
  slot / greyed slot / "+" slot), the on-screen button and the setup menu
  with the picker are shown to the player and built only after approval.

## Builder's calls (from the builder check)

- **Keys:** any key, a modifier combination (Shift-F) or a mouse button,
  caught with a "press a key" field in the setup menu. When the key is
  already bound to something, the field names it and asks before taking it
  over. The same key on two rings is refused.
- **What a slot stores:** mount = mount ID, toy = item ID, bag item = item ID
  (any copy in the bags counts), spell = spell ID as in the spell book (the
  client's current override is used when casting). Copying from another
  character keeps every slot; slots the character can't use show greyed out.
- **The "+" slot:** it is shown only while something is on the cursor
  (dragging) and the ring has fewer than 12 slots; it takes the next angle
  and is not used on key release. An empty ring opened by key or button shows
  a hint "Drag something here or open the setup menu" with a button to the
  setup menu.
- **Screen edges:** the ring is kept on screen. The pick uses the mouse
  offset from the ring's centre, wherever the centre ended up.
- **Setup menu order:** slots are reordered with up / down buttons (no drag
  inside our window).
- **Few slots:** the dead zone is the same for any number of slots; with 1
  slot any direction out of the dead zone picks it.

## Non-goals

- Working in combat (backlog: "Radial menu in combat").
- Transmog sets.
- Macros, equipment sets, emotes (not asked for).
- Sharing rings between characters (only copying).
- Nested rings (a slot that opens another ring).

## Anti-goals

- Anything that taints Blizzard's action bars or makes the player's spells
  or items fail in combat.
- A ring that stays on screen into combat, or a key that does something else
  in combat without telling the player.

## Constraints

- Using an item, toy or spell needs a secure button and a hardware event (a
  key or mouse click). Mounts are summoned through a secure button as well
  (one way for everything; builder's call).
- Secure frames are shown, moved and changed only out of combat
  (`ns.Combat.after`); entering combat closes an open ring
  (`PLAYER_REGEN_DISABLED`) and keys pressed in combat only show the
  message (see "Decided by the player").
- Key bindings set by us are override bindings (`SetOverrideBindingClick`),
  set out of combat, saved by us per character.
- Per-character rings that another character can copy must live in the
  account-wide saved variable (`AnotherBarsDB`), keyed by character
  (name-realm); a character's own `AnotherBarsCharDB` cannot be read by
  others.
- Lua 5.1, plain-Lua tests for the pure parts (`Core/`), luacheck clean;
  texts through `ns.L` with German; unverified client APIs marked
  `UNVERIFIED (check in client)` and listed in `docs/CHECKLIST.md`.
- Docs in the same change: README (player guide), DEVELOPMENT (layout table,
  internals), CHECKLIST (client checks), CHANGELOG.

## Approaches

- **A. A hidden launcher button per ring (chosen).** The ring's key is bound
  to a hidden secure action button of ours, registered for key down and up.
  Down: the ring opens at the cursor; nothing is used. While the mouse moves
  (out of combat), the launcher's attributes are set to the slot under the
  mouse direction. Up: the launcher uses that slot. The ring's slots are
  secure action buttons too, so tap-then-click and drag work.
  Trade-off: out of combat only, which is what the player wants.
- **B. Ring buttons only, no launcher.** The key only opens the ring and a
  slot is always clicked. Simpler, but loses hold, aim and release. Dropped.
- **C. Restricted secure snippets (`SecureHandlerWrapScript`, secure state
  in combat).** Would let the ring work in combat. Much more complex and hard
  to test, for something not meant for combat. Dropped for now; kept in the
  backlog.

## Decided by the player

- It lives in AnotherBars, built now.
- Out of combat only; mounts, toys, usable items, spells; no transmog.
- Filling by drag and by a setup menu that lists what can be added.
- Several rings that grow.
- A key per ring plus an optional on-screen button.
- Per character, with copy from another character.
- Approach A; C goes to the backlog.
- **The key in combat stays the ring's** (the override binding is kept):
  pressing it in combat does nothing except a short message "Rings don't
  open in combat." (at most once every few seconds; builder's call). The
  key's normal action does not come back in combat.

## Left to the builder

- The dead-zone size, tap threshold, ring radius and slot size (in
  `Core/Theme.lua`), subject to the mockups.
- How a mount is put on the secure button (spell of the mount, or a
  `macrotext` with `/run C_MountJournal.SummonByID(id)`), checked in the
  client.
- How the picker gets its lists (mount journal, toy box, bag scan, spell
  book), with `UNVERIFIED` marks where Forever's API is not confirmed.
- File split (a pure `Core/` rule file for slot angles, the picked slot from
  a mouse offset, ring growth and copy; client files for the ring, launcher,
  setup menu, picker), plans and their order (mockups first).
