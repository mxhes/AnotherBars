# AnotherBars

Blizzard's action bars in the look of the "Another" UI suite (AnotherLedger,
AnotherHUD) for WoW Forever: Action Bars 1-8, the Stance bar and the Pet bar,
with tighter spacing, Blizzard's bar artwork hidden and settings in
Blizzard's Edit Mode, plus a totem bar of its own.

In development. What works so far:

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
- **Settings** (`/abars`, or the Settings button in Edit Mode): the skin
  for all bars (Classic, Forge, Slate) and which bars wear the
  look. Turning a bar off brings Blizzard's look back after a `/reload`.
- `/abars version` prints the version.

The design is in `docs/superpowers/specs/`.
