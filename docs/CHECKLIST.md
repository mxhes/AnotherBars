# AnotherBars client checklist

What still has to be confirmed in the client, and the release steps.

## Open checks

### Other addons (pre-release)

One session with all of these on, next to AnotherHUD and AnotherLedger: Polestar, Mastercraft, OpenMap, TradeSkillMaster, Details!, Plater, Spoken, Deadly Boss Mods, BetterBags, Questie. Then each line.

- [ ] Action Bars 1-8, Stance, Pet and totem bars in combat: casts, keybinds, cooldowns, range tints and procs work as with the other addons off.
- [ ] BetterBags opened and closed in combat (bag key and bag bar): no "action blocked" message, bars keep working.
- [ ] Bag bar Hide bar and Opacity with BetterBags: a hidden bag bar stays hidden after opening and closing BetterBags; B and the bag keys still open BetterBags; Opacity 40 still applies.
- [ ] Mastercraft fishing mode: when it hides the UI, the bars hide with it or stay usable; leaving it brings them back as set (fading, padding, skin); no Lua error.
- [ ] A Deadly Boss Mods boss fight with Plater nameplates: bars, radial menu and the proc glow work; DBM's timer bars don't cover the bars at their default spots.
- [ ] After the session: BugSack empty, and no `AnotherBars` lines in `Logs\taint.log` (written on logout / `/reload`).

Results:

### Blizzard skin

Checked in the client 2026-12-03, all but the totem bar (needs a Shaman).
Compare with `docs/mockups/10-blizzard.html` and the stock bars.

- [x] The atlas names exist: `/dump C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame")`, and the same for `-Mask`, `-Slot`, `-Mouseover`, `-Down` and `UI-HUD-ActionBar-Proc-Loop-Flipbook`. Note any that print nil.
- [x] Skin Blizzard, `/reload`: Action Bars 1-8, Stance and Pet bar look like the stock bars: frame, empty slot, hover, pressed, checked (auto attack, stance), cooldown swipe and numbers, out of range / no mana / unusable tints, hotkey / count / macro texts, flyout arrow, as Blizzard draws them.
- [x] Switching Modern -> Blizzard (and back) says "Type /reload to apply", the bars keep their old look until the reload, and look right after it.
- [x] Own padding 0: the buttons touch, no bar frame of ours, clicking on the seam casts the button you see; button 1 stays put.
- [x] A reactive spell (or Clearcasting) plays Blizzard's proc animation, right size (scale 1.4) and speed (6 rows, 5 columns, 30 frames, 1 s); with the atlas missing the yellow pulse shows instead, no Lua error.
- [x] Pet bar: Blizzard's own autocast art, no badge of ours.
- [ ] Totem bar (needs a Shaman): Blizzard frame, empty slot, hover and pressed art on our slots, rounded icon corners, the time under the icon in small white text, no drain bar, right-click still destroys the totem; the Edit Mode frame fits the time line.
- [x] Radial menu: slots in the Blizzard frame with rounded icon corners, the aimed slot shows Blizzard's hover art and the proc animation; cooldowns as on the bars.

Results:

- 2026-12-03: **pass** (all checks but the totem bar, confirmed by the player).

### Modern skin

Checked in the client 2026-11-29.

- [x] Settings > AnotherBars > Skin lists Modern first; picking it repaints every bar at once (out of combat): navy fill, a 1 px rounded edge (`Media/Skins/Rounded.tga` as a backdrop edge on the buttons and the padding-0 bar frame), no square corners poking out, at UI scale 1 and 0.64.
- [x] Inter (`Theme.fontFiles.inter` on `FontString:SetFont` and the `CreateFont` cooldown font) shows on hotkeys, counts, macro names, cooldown times, totem times, ring slots, the ring name and the setup windows.
- [x] Hover lights the edge sky blue with a faint fill; a checked spell (stance, toggled ability) gets the amber edge; a proc and the aimed ring slot glow amber; the aim wedge is amber.
- [x] Pet autocast badge: 2 px ring, amber dot; totem slots and the radial menu's ring lines in the Modern look.
- [x] Back to Classic: the gold pulse and every other part look exactly as before. An existing profile keeps its skin after the update; a new profile starts Modern.
- [x] With the Rings setup (and the picker) open, switching the skin repaints the window at once: Inter, amber title, Polaris hint labels and check mark; back to Classic restores the game font and gold.
- [x] Icon corners on Modern buttons (the icon sits 1 px inside the 4 px round corner): no square icon corner poking past the rounded edge, on single buttons and at the outer corners of a padding-0 bar.

### Micro menu and bag bar

- [x] `Enum.EditModeSystem.MicroMenu` and `.Bags` exist; clicking the micro menu and the bag bar in Edit Mode shows Hide bar and Opacity below Blizzard's settings (`Bars/Blizzard.lua`).
- [x] the frames are `MicroMenuContainer` (or `MicroMenu`) and `BagsBar`; Hide bar hides the whole bar, Opacity 40 makes it see-through.
- [x] A hidden bar stays hidden after opening and closing bags, the character pane, the spellbook, a zone change and a `/reload`; it catches no clicks where it was.
- [x] B, C, P and the other keys still open bags and panels while the bars are hidden.
- [x] In Edit Mode both bars show fully; leaving Edit Mode hides them again or sets the opacity again.
- [x] Turning Hide bar off brings the bar back without a `/reload`.
- [x] No Lua errors; no `AnotherBars` lines in the taint log after opening Edit Mode and a fight.

Results:

- 2026-11-29: **pass** (all checks, confirmed by the player).

### Smooth glow

- [x] The proc glow on an action button and the glow on an aimed ring slot are the rounded gold line with soft light outside and inside, no square corners or steps, in Classic, Forge and Slate, at padding 0 and 2 (`Skin/Glow.lua`, `Media/Glow/Halo.tga`).
- [x] `SetTexCoord` on the nine parts shows the right part of the picture in each corner and edge (no seams, no gap in the middle edges); it fits 32, 36 and 40 px buttons.
- [x] It breathes in brightness (55% to 100%, about 1 s) and does not change size.

Results:

- 2026-11-29: **pass** (all checks, confirmed by the player).

### Radial menu

Slot actions (`Core/RingSlot.lua`); every API below is UNVERIFIED on Forever:

- [x] `C_MountJournal.GetMountInfoByID(id)` returns name, spellID, icon, isActive, isUsable, ..., isCollected (the 11th value). A mount slot first cast the mount's spell, which did nothing in the client (2026-11-29); it now uses a macro line `/run C_MountJournal.SummonByID(id)`: check that it mounts (and, if mounted, what a second use does).
- [x] `C_MountJournal.Pickup(x)` takes the mount ID (it may want the journal index instead).
- [x] `GetCursorInfo()` gives ("item", itemID), ("spell", _, _, spellID) and ("mount", mountID).
- [x] `PlayerHasToy(id)`, `C_ToyBox.IsToyUsable(id)`, `C_ToyBox.GetToyInfo(id)` (itemID, name, icon) and `C_ToyBox.PickupToyBoxItem(id)` exist; a secure button with `type = "toy"`, `toy = id` uses the toy.
- [x] `C_Item.GetItemCount`, `GetItemNameByID`, `GetItemIconByID`, `PickupItem` exist; the count may be secret (item then counts as usable).
- [x] `C_Item.GetItemCooldown` (else `C_Container.GetItemCooldown`) returns start, duration; values may be secret and are passed on.
- [x] `C_Spell.GetSpellInfo` (table with name, iconID), `C_Spell.GetSpellCooldown` (table with startTime, duration), `C_Spell.PickupSpell` exist.
- [x] `C_SpellBook.IsSpellKnown(id)` (or global `IsSpellKnown`) exists.
- [x] `issecretvalue` exists (used through `ns.Util.isSecret`).

Picker lists (`Core/RingCatalog.lua`), UNVERIFIED on Forever:

- [x] `C_MountJournal.GetMountIDs()` lists mount IDs; `GetMountInfoByID` gives shouldHideOnChar (10th) and isCollected (11th).
- [x] `C_ToyBox.GetNumToys()` and `GetToyFromIndex(i)` list the toys; if the toy box only reports what its filters show, the picker lists only those.
- [x] `C_Container.GetContainerNumSlots(bag)` and `GetContainerItemInfo(bag, slot)` (table with itemID) work for bags 0 to 4; `C_Item.GetItemSpell(id)` returns a spell for items with a use.
- [x] `C_SpellBook.GetNumSpellBookSkillLines`, `GetSpellBookSkillLineInfo(line)` (itemIndexOffset, numSpellBookItems) and `GetSpellBookItemInfo(index, Enum.SpellBookSpellBank.Player)` (itemType, spellID, isPassive) exist, with `Enum.SpellBookItemType.Spell`; the lists show every known active spell once.

Ring view (`Skin/RingView.lua`), UNVERIFIED on Forever:

- [x] Our `SecureActionButtonTemplate` slot buttons use their attributes on a click; a `Cooldown` frame with `CooldownFrameTemplate` shows `SetCooldown(start, duration)` (values may be secret), `Cooldown:Clear` exists; a secret item count shows through `SetText`.
- [x] The band, ring lines and wedge textures (`Media/Rings`) load; the ring lines read as about 1 px at 3 to 12 slots (one outline texture scaled per ring size).
- [x] `Texture:SetRotation(-angle)` turns the wedge clockwise onto the aimed slot.
- [x] The holder at DIALOG strata draws above the action bars; the slots' hover edge, warm overlay and gold pulse show on the aimed slot, a greyed slot too.

Rings module (`Bars/Rings.lua`), UNVERIFIED on Forever:

- [x] `SetOverrideBindingClick(launcher, true, key, name, "LeftButton")` on a hidden launcher registered for `AnyDown` and `AnyUp`: the key down fires PreClick with down = true, the key up fires PreClick / the action / PostClick with down = false (a mouse-button key too). Test with "cast on key down" (`ActionButtonUseKeyDown`, Options > Combat, on by default) on and off: the slot must be used on the key up both times. Same check for the tap-mode slot buttons (`RegisterForClicks("AnyUp")`, `Skin/RingView.lua`): a mouse click on a slot must use it with the setting on and off. First run (2026-11-29): neither the key up nor a slot click used anything; the launcher and the slots now set `useOnKeyDown = false` so the secure click acts on the release whatever the setting says. If they still do nothing, the next fallback is the press-and-hold attributes (`pressAndHoldAction` / `typerelease`).
- [x] Hold the key, move toward a slot, let go: the slot is used and the ring closes; let go near the centre: nothing is used, the ring closes.
- [x] A short tap leaves the ring open; a slot click uses it and closes the ring; Escape (our frame's `OnKeyDown`, other keys still pass with `SetPropagateKeyboardInput(true)`) and an empty-handed click outside (`GLOBAL_MOUSE_UP`, `GetCursorInfo()` nil, `IsMouseOver` on the holder) close it. A click that picks up a bag item outside the ring keeps it open (the pickup must land before `GLOBAL_MOUSE_UP` is handled).
- [x] Pick something up (bag item, spell book spell), then open a ring by tap and by hold and drop it on a slot and on "+": it is taken; the press that starts a drag from the bags or spell book does not close a tap ring. Held: after the drop the key up uses nothing and the ring stays open; a slot click while the key is held uses that slot once and closes the ring (the key up uses nothing).
- [x] With something on the cursor, a click (not a drag-drop) on a filled slot of a tap ring: does it swap (`OnReceiveDrag`) or use the slot? Note which.
- [x] The aim matches the cursor at UI scales other than 1 (`GetCursorPosition() / UIParent:GetEffectiveScale()`).
- [x] Entering combat with a ring open closes it; the key in combat prints "Rings don't open in combat." at most every 5 s and nothing pops open after combat. If combat lockdown is already on when `PLAYER_REGEN_DISABLED` arrives, `SetAlpha(0)` on the holder works and the ring is hidden after combat.
- [x] Dropping a spell / item / mount / toy on a slot swaps it (the old one on the cursor), on the "+" slot adds it; `CURSOR_CHANGED` shows / hides the "+" slot while dragging; dragging a slot off picks it up (`RegisterForDrag`, `OnDragStart`).
- [x] Changing or clearing a ring's key moves the binding out of combat; a deleted ring's key does nothing.
- [x] The character name is known at `ADDON_LOADED` (`RingStore.charKey`); if it is nil or "Unknown" then, nothing is saved and the rings show up after `PLAYER_LOGIN`. Forever has no realms (`GetRealmName()` and `GetNormalizedRealmName()` give nothing; "+ New ring" did nothing at first); `UnitFullName("player")` printed "Wren Bashford", the full character name (forename and surname).
- [x] Rings are saved under the full character name ("Wren Bashford"), and the rings made during the first check (saved as "Wren-Bashford" or "Wren") are still there after the update. Rings shown with "Show on-screen button" lose their Edit Mode place once (the id now has the full name).

On-screen ring buttons (`UI/RingButtons.lua`, `Glue.addFrame`), UNVERIFIED on Forever:

- [x] A ring with its button on shows a 36 px button in the skin's button look, the first slot's icon (an empty ring: the empty slot look, panel at 75% with the dark inner shadow), the short key (S-F, M4) top right and the name under it; hover and pressed look right.
- [x] A click opens the ring centred on the button (`GetCenter` / effective scale, also at UI scales other than 1) in tap mode; in combat it only prints the message.
- [x] In Edit Mode the button shows a selection named "Ring: <name>", moves, snaps and keeps its place per layout (saved as `ring:<full character name>:<uid>`: two characters' first rings keep their own places); turning the button off or deleting the ring hides it and its selection in and out of Edit Mode, turning it on again brings it back without a second selection.

Setup window and picker (`UI/RingSetup.lua`, `UI/RingPicker.lua`, `UI/Settings.lua`), UNVERIFIED on Forever:

- [x] `/abars rings`, the "Rings..." button in the AnotherBars settings (`CreateSettingsButtonInitializer`, `layout:AddInitializer`, the layout as the second value of `RegisterVerticalLayoutCategory`) and "Open setup" on an empty ring open the setup window in the skin's panel, above the Settings panel; it moves by dragging and Escape closes it (`UISpecialFrames`), also the picker.
- [x] "+ New ring" adds "Ring <n>"; renaming (Enter or leaving the field) and "Delete ring" (asks first, our `StaticPopupDialogs` entry, `OnAccept` gets the data) work; the ring list scrolls with the mouse wheel past 8 rings, the slot rows past 6 ("... n more").
- [x] The key field: click, press Shift-F: the ring gets `SHIFT-F` and opens on it (`IsShiftKeyDown` etc. while `OnKeyDown` runs). Try Shift-Ctrl-F too: the field builds `CTRL-SHIFT-F` (the game's order `ALT-CTRL-SHIFT-`) and the ring opens on it. Mouse buttons 3-5 pressed over the field are taken; Escape cancels the capture without closing the window (`SetPropagateKeyboardInput(false)`); "Clear" frees the key.
- [x] A key another ring has shows "Already used by <ring>."; a key the game binds (for example Space) asks "<key> is bound to <action>. Use it for this ring?" (`GetBindingAction`, `GetBindingName`) and takes it only on Yes; the game's own binding comes back when the ring's key changes.
- [x] Up / down / remove on the slot rows and "Show on-screen button" change the ring at once (ring, on-screen button and window all follow).
- [x] "+ Add slot" opens the picker next to the setup window; tabs and search (filters as you type) work; Add puts the slot at the end and the picker stays open; at 12 slots every Add and "+ Add slot" grey out. Items whose names were not cached show up after a moment (`GET_ITEM_INFO_RECEIVED`).
- [x] "Copy from character..." lists the other characters with rings (or "No other character has rings yet."); picking one asks "Replace your rings with <name>'s?" and replaces them, keys dropped.
- [x] Entering combat closes both windows; `/abars rings` in combat prints "Rings can't be set up in combat.".
- [x] The "×" and arrow glyphs show in the window font.

Whole feature:

- [x] Hold / aim / release, tap and drag (above) with each kind: a mount, a toy, a bag item with a use and a spell all work from a ring, in and out of the setup.
- [x] Greyed slots: an unusable mount (indoors), an item you no longer carry and a spell you don't know show greyed on the ring and in the setup / picker rows, and still light up when aimed.
- [x] The taint log (`/console taintLog 1`, then `Logs/taint.log`) has no AnotherBars lines after using rings, the setup and the picker, in and out of combat.

Results:

- 2026-11-29, **pass** (run by the player), after four fixes: the game loaded an old copy of AnotherBars (the AddOns folder now links to the repo); "+ New ring" did nothing because `GetRealmName()` and `GetNormalizedRealmName()` gave no realm (rings are now saved under the full character name: Forever has no realms); releasing the key and clicking a slot used nothing with "cast on key down" on (`useOnKeyDown = false`); a mount slot did nothing (summoned through the mount journal now). Everything else worked as listed. The player keeps the ring key reopening a tapped ring at the cursor. Rechecked after the switch to full character names: the earlier rings were still there and the copy list offered the full name, **pass**.

### Plan 7 buff procs

Needs a Druid, Mage, Shaman or Warlock with the talent.

- [ ] With the buff up, the class's listed spells pulse and the others
  don't: Druid Clearcasting (Healing Touch, Regrowth, Starfire, Shred), Mage
  Clearcasting (Arcane Missiles, Fireball, Frostbolt, Pyroblast), Shaman
  Clearcasting (Lightning Bolt, Chain Lightning), Warlock Shadow Trance
  (Shadow Bolt). Also in a macro.
- [ ] The pulse goes when the buff is used up or ends.
- [ ] The same in combat (`UNIT_AURA` for the player).
- [ ] `/dump C_UnitAuras.GetPlayerAuraBySpellID(<buff id>)` prints a table
  while the buff is up (16870 Druid, 12536 Mage, 16246 Shaman, 17941
  Warlock), also in combat; note if it prints a secret.
- [ ] A spell the game marks unusable (Starfire in Cat Form) does not pulse.
- [ ] No Lua errors.

Results:

- (not run yet)


### Plan 6 totem bar

Totems need a Shaman (Forever has them).

- [x] Edit Mode: the totem bar shows with three sample totems and one empty
  slot; it moves, snaps and keeps its place per Edit Mode layout; clicking
  it opens its settings (Look, Text, Fading).
- [x] Button shading, Show time left, Font size, Opacity out of combat and
  Full on mouse-over change it; a skin change in the Settings window too.
- [ ] A totem shows its icon, the time counting down in gold
  (`C_DurationUtil` binding, `C_StringUtil.CreateSecondsFormatter` output
  such as "1:42") and the drain bar running down (`GetTotemDuration` gives
  a duration object for `SetTimerDuration`); it clears when the totem ends.
- [ ] A totem dropped in combat shows at once (`PLAYER_TOTEM_UPDATE`).
- [ ] Right-click destroys the totem, also in combat
  (`SecureActionButtonTemplate`, `type2 = "destroytotem"`, `totem-slot`).
- [ ] Without totems the bar is invisible. Known trade-off (the player's
  choice): its four small squares still catch mouse clicks while invisible;
  note whether that gets in the way where the bar sits.
- [ ] Blizzard's totem frame is gone (`TotemFrame` reparented).
- [x] Turning the Totem bar off in the Settings window asks for `/reload`.
- [ ] No Lua errors; no `AnotherBars` lines in the taint log after a fight
  with totems.

Results:

- 2026-11-28, without a Shaman: Edit Mode (samples, moving, snapping, place
  kept after `/reload`), the settings and a skin change, and turning the bar
  off all work; no Lua errors. The items with real totems wait for a Shaman.


### Plan 5 fading

- [x] Opacity out of combat 40% on a bar: it fades out of combat and is full
  the moment combat starts.
- [x] Mouse-over shows it fully, also when moving across the gaps between
  buttons and at padding 0; with Full on mouse-over off it stays faded.
- [x] Edit Mode open: every faded bar is full; closed: faded again (LibEditMode's
  `enter` / `exit` callbacks fire on Forever).
- [x] Back to 100: the bar is full and stays full.
- [x] Action Bar 1 fades too: `/dump MainActionBar ~= nil` prints `true` and
  `/abars fade` has a `bar1:` line. Its art hiding and padding-0 frame still
  work (they look the frame up the same way).
- [x] Buttons on a faded bar still work (click and key).
- [x] The proc glow, our button art and the padding-0 frame fade with the bar.
- [x] No Lua errors; no `AnotherBars` lines in the taint log after a fight
  with a faded bar.

Results:

- 2026-11-27: Action Bars 2-8 fade. Action Bar 1 did not: `MainMenuBar` is
  nil on Forever (its buttons sit in `MainActionBarButtonContainer1`), so the
  main bar is now looked up as `MainActionBar` first.
- 2026-11-27: after that fix Action Bar 1 fades too. All items pass.


### Plan 4 padding and art

- [x] The art names resolve: `/dump MainMenuBar.EndCaps ~= nil`,
  `/dump MainMenuBar.BorderArt ~= nil`, `/dump MainMenuBar.Background ~= nil`,
  `/dump MainMenuBar.dividerPool ~= nil`. Note any that print `false`.
- [x] Hide Blizzard art on: the main bar's end caps, background and dividers
  are gone; off: they come back. Anything Blizzard still draws around a bar
  (name it, or a screenshot).
- [x] Padding 2 on Action Bars 1-8 and the Pet Bar: the gaps close, button 1
  stays put; survives `/reload` and Blizzard's Icon Size / Padding changes;
  rows and "# of Icons" keep the bar's shape.
- [x] Padding 0 looks like `docs/mockups/6-padding.html` in Classic, Forge and
  Slate: one frame, thin dividers, hover / active / empty / cooldown inside
  the icon, the proc glow around the icon.
- [x] Padding 0: clicking right on the seam between two icons casts the
  button under the icon you see (the button frames overlap).
- [x] Own padding off brings Blizzard's spacing back without `/reload`; the
  bar frame goes away.
- [x] Stance Bar: Own padding is off by default; turned on, its gaps close
  and come back after a fight in which it re-laid out.
- [x] "Always Show Buttons" off: drag a spell, the empty slots that show land
  in our grid (after the drag starts, out of combat).
- [x] "# of Icons" 6 on a bar at padding 0: the frame wraps the six buttons
  only.
- [x] Changing the skin re-packs padding 0 bars with the new edge.
- [x] The Edit Mode selection box may be larger than the closed-up bar
  (expected: the bar frame is never resized).
- [x] No Lua errors; `/console taintLog 1`: no `AnotherBars` lines in
  `_forever_\Logs\taint.log` after a fight with padding 0 on.

Results:

- 2026-11-27: every item passes in the client (art names resolve, art hides
  and returns, padding 2 and 0 in all skins, the seam click casts the icon
  under the cursor, no Lua errors or taint).


### Active edge after a cast

- [x] Whirlwind, Execute, Cleave and Bloodrage lose the gold edge after the
  cast (key and mouse); stances and auto attack keep it while active.

Results:

- 2026-11-26: works in the client.

### Plan 3b proc glow

- [x] Every listed spell's name resolves: `/dump C_Spell.GetSpellName(7384)`
  (Overpower), 6572 (Revenge), 5308 (Execute), 14251 (Riposte), 19306
  (Counterattack), 1495 (Mongoose Bite), 24275 (Hammer of Wrath).
- [x] `/dump C_Spell.GetSpellCooldown(7384)` has `isActive` and `isOnGCD`
  fields, and they are readable in combat (not secret).
- [x] The glow does not blink off during the global cooldown (spam Execute
  below 20%), but does go off while Revenge is on its own cooldown.
- [x] Warrior: Overpower glows after the target dodges and stops on use / while
  on cooldown; Revenge after a block, dodge or parry; Execute below 20%
  target health. Paladin: Hammer of Wrath below 20%. A macro with the spell
  glows too.
- [x] No Lua errors in combat.

Results:

- 2026-11-26: every item passes in the client (spell names resolve,
  `isActive` / `isOnGCD` readable, glows and stops as listed, no Lua errors).


### Plan 3 skin

Copy the addon into the game folder, `/reload`, and compare with the mockup
pages in `docs/mockups/` (served from that folder). Results under
"Results" at the end of this section.

- [x] The names in `Skin/Blizzard.lua` exist: `/dump ActionButton1.HotKey ~= nil`,
  `/dump ActionButtonSpellAlertManager ~= nil` (or `ActionButton_ShowOverlayGlow`),
  `/dump ActionButton_UpdateRangeIndicator ~= nil`,
  `/dump PetActionButton1.AutoCastOverlay ~= nil` (or `AutoCastable`),
  `/dump issecretvalue ~= nil`, `/dump Settings.RegisterProxySetting ~= nil`.
- [x] All skins (Settings window) on Action Bar 1 look like `4-buttons.html`:
  edge, shading, icon crop; Classic's round edge at button size. (Checked
  with Gilded, which is removed since.)
- [x] The back fill draws under the icon (our frame one level below the button),
  and Blizzard's slot art (`SlotBackground`, `SlotArt`) is gone.
- [x] Summoning a pet and changing stance update the pet / stance buttons
  (`PetActionBar:Update`, `StanceBar:UpdateState`): no empty look over a filled slot.
- [x] States as on the mockup: hover, pressed (mouse and keybind), active
  (auto attack, a stance), out of range (icon red, hotkey red), no mana,
  unusable, cooldown swipe and gold time, empty slot while dragging a spell.
- [ ] The proc glow: moved to the next plan (see Results).
- [x] Texts: hotkey, macro name and count on / off and the font size work per
  bar and stay after `/reload`.
- [x] Pet bar: the badge as on `7-pet.html` (on, off, none); right-click on
  an ability switches it.
- [x] Stance Bar: the active stance has the gold edge; switching stance in
  combat moves it.
- [x] No Lua errors in combat (secret values) and no `AnotherBars` lines in the
  taint log after a fight using every bar (`/console taintLog 1`).
- [x] Settings window: `/abars` and the Edit Mode Settings button open it; a
  skin change applies at once; turning a bar off asks for `/reload` and
  Blizzard's look is back after it; turning it on skins it at once.

Results:

- 2026-11-26: everything passes except the proc glow. Our glow draws (shown
  by hand with `/abars glow`), but no proc ever reaches it: on Forever the
  game shows no proc alert at all (Blizzard's glow didn't show either), and
  neither the alert functions nor the proc events fire. Procs here are spells
  that turn usable for a while (Overpower, Revenge, Execute, ...) or buffs
  that make a spell free or instant; the game does not signal them.
- Decision (player, 2026-11-26): our own short list of reactive spells per
  class, glowing while usable and off cooldown, as the next plan; buff procs
  later (BACKLOG). The alert hooks and proc events stay as extra sources.


### Plan 1 spike

Setup first: `docs/DEVELOPMENT.md` ("Spike check"). Results go under
"Results" below (date, pass / fail, what was seen). The spike build adds one
"Spike: padding 0" checkbox to each Blizzard bar's Edit Mode panel and a chat
line each time Blizzard lays out a bar.

- [x] Library loaded: `/dump LibStub and LibStub("LibEditMode", true) ~= nil` prints `true`.
- [x] `/dump Enum.EditModeActionBarSystemIndices` has the keys `Core/Bars.lua`
  uses (MainBar, Bar2, Bar3, RightBar1, RightBar2, ExtraBar1-3, StanceBar,
  PetActionBar); each bar frame exists (`/dump MultiBar5 ~= nil`, `StanceBar`,
  `PetActionBar`, ...); `/dump MainMenuBar.UpdateGridLayout ~= nil` prints `true`.
- [x] `/abars` prints the version (`C_AddOns.GetAddOnMetadata`).
- [x] "Spike: padding 0" shows in each of the ten Blizzard bar panels. Turning
  it on closes the gaps on that bar; button 1 does not move; Rows 2 and 3 and
  "# of Icons" 6 keep the bar's shape.
- [x] After leaving Edit Mode, `/reload`, and changing Icon Size and Padding in
  Blizzard's panel, our padding comes back after each change, and the gaps are
  right at Icon Size 50% and 200% (buttons share one scale).
- [x] **Main bar after /reload:** padding 0 on for Action Bar 1, `/reload`
  twice: the bar stays in order (buttons 1-12 left to right, as Blizzard has
  them) and closed up. Blizzard moves the main bar's button containers after
  addon load, so the spike repacks only once the Edit Mode layout is in and
  keeps each button on its own container anchor.
- [x] **Re-layout in combat:** with the chat log on, fight a target dummy as a
  Warrior (stance changes) and a Druid (form changes), as a pet class (summon /
  dismiss the pet) and in a vehicle if one is at hand. Write down every
  "laid out (in combat: yes)" line and its bar.
- [x] **Taint:** `/console taintLog 1`, `/reload`; padding 0 on all bars;
  fight a dummy casting from every bar, change stance / form, open the
  spellbook and talents in combat. No "Interface action failed" / blocked
  message, and `_forever_\Logs\taint.log` has no `AnotherBars` lines.
- [x] **Fading:** `/abars spike alpha` in combat: the chat says "ok", Action
  Bar 2 goes to half opacity and its buttons still work; again sets it back.
  "ok" alone does not prove it: a blocked action is reported, not raised, so
  this also needs no "Interface action failed" / blocked message and no
  `AnotherBars` lines in the taint log for this step.
- [x] **Empty slots:** with "Always Show Buttons" off and padding 0 on, a bar
  with an empty slot in the middle keeps the buttons after it in their
  columns. Then drag a spell (the empty slots show): note whether the empty
  slots appear at Blizzard's spacing and overlap ours (the spike re-anchors
  shown buttons only; Plan 4 decides how hidden ones are placed).

What the results decide (spec, Layout fallback): a bar that re-lays out in
nearly every fight gets "Own padding" off by default in Plan 4; AnotherBars
lines in the taint log from re-anchoring drop padding from release 1.

Results:

- 2026-11-26, all checks pass. Library loads, the ten panels show the
  checkbox, padding 0 closes the gaps with button 1 fixed and survives
  /reload and Blizzard's Icon Size / Padding changes. No taint (no blocked
  actions, no AnotherBars lines in the taint log); SetAlpha in combat works;
  empty slots keep the columns.
- Action Bar 1 came out jumbled after /reload (its buttons sit in containers
  Blizzard moves after addon load); fixed by repacking on each button's own
  anchor after the Edit Mode layout lands (PR #4), then confirmed.
- Re-layout in combat: only the Stance Bar printed "laid out", both in and
  out of combat. Decision for Plan 4: the Stance Bar gets "Own padding" off
  by default; all other bars on. Padding stays in release 1.

## Release steps

1. `main` is green: `lua tests/run.lua` passes locally and the `test` jobs
   (Lua 5.1 and 5.4) and the `lint` job pass in GitHub Actions.
2. The open checks above are done in the client, or knowingly left for a
   later release.
3. `## Interface:` in `AnotherBars/AnotherBars.toc` matches the client
   (`/dump select(4, GetBuildInfo())`, 16001 today).
4. Run the CI workflow by hand on `main` (Actions > CI > Run workflow): the `package-dry-run` job's log lists one
   `AnotherBars/` folder with the `.toc`, the code and `Libs/` (LibStub,
   CallbackHandler-1.0, LibEditMode), and no `docs/`,
   `tests/` or `CLAUDE.md`.
5. Add the version's entry on top of `CHANGELOG.md` (merged into `main`):
   the packager sends it to CurseForge as the release notes. Keep it short
   and precise: one bullet per player-visible change, one or two lines
   each, about ten bullets at most, small fixes together in one "Fixes:"
   bullet; no internals (refactors, tests, caches), no option details or
   reasons (those go in `README.md`).
6. Tag `main` with the version as a maintainer (`git tag -a v0.1.0 -m ...`,
   then `git push origin v0.1.0`). The tag's workflow run gets the repository secret `CF_API_KEY` (the CurseForge API token, set under Settings > Secrets and variables > Actions). The `package` job builds
   the zip (the `.toc` version comes from the tag), uploads it to CurseForge
   (`## X-Curse-Project-ID` in the `.toc`, once the project exists) and keeps it as the run's artifact for 30 days.
7. Check the `package` job log: `CurseForge ID: <project id> [token set]` near the
   top and `Uploading ... Success!` before `Packaging complete.`; then the file
   on CurseForge shows the changelog and the game version (the packager maps
   `## Interface: 16001` to `1.60.1`). Without `[token set]` the upload is
   skipped silently. After adding a missing secret, re-run the tag's workflow run (Actions, the run, Re-run all jobs).
