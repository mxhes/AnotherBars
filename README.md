# AnotherBars

**Retired 2026-12-04.** AnotherBars is now part of AnotherHUD (https://github.com/mxhes/AnotherHUD). Install AnotherHUD instead; it copies your AnotherBars settings once.

Blizzard's action bars in the look of the "Another" UI suite (AnotherLedger,
AnotherHUD) for WoW Forever: Action Bars 1-8, the Stance bar and the Pet bar,
with tighter spacing, Blizzard's bar artwork hidden and settings in
Blizzard's Edit Mode, plus a totem bar of its own.

- **The look.** Every button on Action Bars 1-8, the Stance bar and the Pet
  bar wears the suite's frame: the skin's border around the icon, the
  button shading, and the suite's hover, pressed, active and empty-slot
  looks. Out of range, out of mana and unusable spells are tinted, the
  cooldown time shows in gold. Reactive spells (such as Overpower,
  Revenge, Execute, Riposte or Hammer of Wrath) pulse in gold while you can
  use them. While Clearcasting (Druid, Mage, Shaman) or Shadow Trance
  (Warlock) is up, the spells worth spending it on pulse too, for example
  Regrowth, Arcane Missiles, Lightning Bolt or Shadow Bolt. Pet abilities that can cast on their own show a small round
  badge: a gold dot while autocast is on, empty while it is off.
- **Edit Mode.** Open Edit Mode and click a bar. Below Blizzard's own
  settings you find:
  - **Look**: Button shading (Skin, Bronze, Raised or Flat; Skin follows
    the chosen skin). Hide Blizzard art (the bar's end caps, background and
    dividers). Own padding and Padding (0-10): the buttons close up toward
    the first one, which stays where Blizzard put it. At 0 the whole bar
    becomes one frame with thin dividers between the icons. Turning Own
    padding off brings Blizzard's spacing back. The Stance Bar starts with
    Own padding off: it rearranges itself in combat, so its spacing would
    only come back after the fight.
  - **Text**: show or hide the hotkey, the macro name and the count, and
    the font size.
  - **Fading**: Opacity out of combat (100 never fades) and Full on
    mouse-over. A bar always shows fully in combat and while Edit Mode is
    open, and fades back smoothly afterwards.
  - **Settings**: opens the AnotherBars settings.
- **Totem bar.** Four slots in the same look, one per totem: the totem's
  icon, the time left in gold and a thin bar under it that drains. Right-click
  a slot to destroy that totem, also in combat. Without a totem the bar is
  invisible (it still sits in its place), so a totem shows the moment you
  drop it. Blizzard's own totem frame is hidden. In Edit Mode the bar shows
  sample totems: drag it where you want it (its place is kept per Edit Mode
  layout) and click it for its settings: Button shading; Show time left and
  Font size; Opacity out of combat and Full on mouse-over.
- **Micro menu and bag bar.** Blizzard's own micro menu and bag bar keep
  their look. Open Edit Mode and click one: below Blizzard's settings you
  find Hide bar (the bar is gone and can't be clicked; the keys for bags,
  character, spellbook and so on still work) and Opacity (10-100). In Edit
  Mode both always show fully, so a hidden bar can be found and turned back
  on.
- **Rings.** A ring is a radial menu of up to 12 mounts, toys, items or
  spells around the cursor, each ring on a key of its own.
  - **Opening and aiming:** hold the ring's key; the ring opens around the
    cursor. Move the mouse toward a slot (it lights up and its name shows
    in the middle) and let go of the key: that slot is used and the ring
    closes. Let go near the middle and nothing is used.
  - **Tap:** a short tap of the key leaves the ring open. Click a slot to
    use it; Escape or a click outside closes the ring.
  - **Filling:** drag a spell, item, mount or toy from your spell book,
    bags, mount journal or toy box onto an open ring: on a slot it swaps
    (the old one goes on the cursor), on the "+" slot it is added. Drag a
    slot off the ring to take it out. Filling while you hold the key uses
    nothing when you let go: the ring stays open as after a tap. Slots you
    can't use right now are greyed.
  - **Setup** (`/abars rings`, the "Rings..." button in the settings, or
    "Open setup" on an empty ring): your rings on the left ("+ New ring"),
    the chosen ring on the right: its name, its key (click the key field
    and press a key, with Shift, Ctrl or Alt if you like, or mouse button
    3, 4 or 5 over the field; Escape cancels, "Clear" takes the key off),
    "Show on-screen button", its slots with up / down / remove, "+ Add
    slot" and "Delete ring" (asks first). A key that another ring has is
    refused; a key the game already uses for something asks first.
    "+ Add slot" opens a list with tabs Mounts, Toys, Items and Spells and
    a search box; Add puts the slot at the end and the list stays open.
  - **On-screen button:** a ring can also have a button on screen (off by
    default) showing its first slot, key and name; click it to open the
    ring. Move it in Edit Mode.
  - **Copy:** rings belong to the character. "Copy from character..." lists
    your other characters with rings; picking one replaces this
    character's rings with a copy (after asking). Keys are not copied.
  - **Combat:** rings don't open in combat (a short message says so), an
    open ring closes when combat starts, and so do the setup windows.
- **Settings** (`/abars`, or the Settings button in Edit Mode): the skin
  for all bars (Modern, Classic, Forge, Slate, Blizzard; new setups start with
  Modern, the flat navy look with amber accents and a modern font, as in
  AnotherLedger and AnotherHUD), which bars wear the look and the
  "Rings..." button.
- **Blizzard skin:** the bars keep Blizzard's own buttons exactly as the
  game draws them (frame, hover, pressed, cooldown, fonts, autocast); what
  AnotherBars adds still works. At padding 0 the buttons touch, each in its
  own frame. Procs play Blizzard's own proc animation (a yellow pulse if
  the game doesn't have it). Totem and ring slots wear the same button
  frame; the totem time sits under the icon, without a drain bar.
  Switching into or out of Blizzard needs a `/reload`; the bars keep their
  old look until then. Turning a bar off brings Blizzard's look back after a
  `/reload`.
- `/abars version` prints the version.

The design is in `docs/superpowers/specs/`.
