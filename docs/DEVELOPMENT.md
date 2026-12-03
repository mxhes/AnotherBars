# AnotherBars development

Status: Plan 1 (core, bar list, padding math, spike) done and checked in the
client; Plan 3 (button skin, pet badge, Look / Text settings, Settings
window) built, waiting for its client check. The design and its
reasons are in `docs/superpowers/specs/2026-11-26-anotherbars-design.md`.

## Setup

- Repo: https://github.com/mxhes/AnotherBars (`main`, changes through pull
  requests).
- Client: WoW Forever, `C:\Program Files (x86)\World of Warcraft\_forever_\`.
  For testing in game, link the addon folder into `Interface\AddOns`:
  `New-Item -ItemType Junction -Path "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\AnotherBars" -Target "D:\GitRepos\AnotherBars\AnotherBars"`.
- `Libs/` is fetched by the packager (`.pkgmeta` externals). For a local copy
  with Edit Mode, copy the `Libs` folder from the zip of the CI
  `package-dry-run` artifact (Actions > CI > Run workflow) into
  `AnotherBars/Libs/` (git-ignored). Or copy
  https://github.com/p3lim-wow/LibEditMode (tag 19, `embed.xml` at its root)
  into `AnotherBars/Libs/LibEditMode/`, plus LibStub and CallbackHandler-1.0
  from their own releases. Never from another addon's copy (it may be
  modified).
- Tools: Lua 5.4 (local), luacheck, gh.

**Spike check (Plan 1).** Run once by the player, in PowerShell; nothing here
is done by the build.

1. Close the game. Link the addon:
   `New-Item -ItemType Junction -Path "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\AnotherBars" -Target "D:\GitRepos\AnotherBars\AnotherBars"`.
2. Libraries: download the latest `AnotherBars-dry-run` artifact (Actions >
   CI, a `workflow_dispatch` run) and copy the `AnotherBars\Libs` folder from
   its zip to `D:\GitRepos\AnotherBars\AnotherBars\Libs\`.
3. Start the game, enable AnotherBars, log in. Check the library first (first
   line of the spike checks in `docs/CHECKLIST.md`), then
   `/console taintLog 1` and `/reload` once so logging starts clean.
4. Run the "Plan 1 spike" checks in `docs/CHECKLIST.md`. The taint log is
   `C:\Program Files (x86)\World of Warcraft\_forever_\Logs\taint.log`
   (written on logout / `/reload`): search it for `AnotherBars`.
5. Write the results under "Results" in `docs/CHECKLIST.md`.
6. `/console taintLog 0` when done.

## Code layout

| Folder / file | What it holds |
| --- | --- |
| `AnotherBars.toc` | load order |
| `embeds.xml` | LibStub, CallbackHandler, LibEditMode |
| `Core/Util.lua`, `Core/Locale.lua`, `Locales/deDE.lua` | helpers, texts (from AnotherHUD) |
| `Core/Theme.lua`, `Media/Skins/Rounded.tga`, `Media/Fonts/Inter-*.ttf` | colors, palettes, fonts, sizes, skins (from AnotherHUD, unit frame parts left out); the Rounded edge strip and Inter (with its license) for Modern |
| `Core/DB.lua` | saved state: profiles, totem bar positions per Edit Mode layout |
| `Core/Modules.lua`, `Core/Options.lua` | module registry (kinds `bar` / `misc`, optional `system`), settings |
| `Core/Combat.lua` | `Combat.after(key, fn)`: queues work until combat ends |
| `Core/Bars.lua` | the ten Blizzard bars: frame, button prefix, count, Edit Mode system key |
| `Core/Grid.lua` | pure padding math: Blizzard's rows / columns from button offsets, new offsets for our padding, the padding-0 step, divider pairs |
| `Core/Layout.lua` | client glue: hook after Blizzard lays out a bar, move its buttons to our padding by changing only the offset on Blizzard's own anchor (main bar: each button's container), out of combat |
| `EditMode/Panel.lua` | pure: a module's `settings` -> LibEditMode setting rows (from AnotherHUD) |
| `EditMode/System.lua` | adds each module's settings to Blizzard's own Edit Mode panel (`AddSystemSettings`): an action bar by `system = { index = <EditModeActionBarSystemIndices key> }`, another Blizzard system by `system = { name = <Enum.EditModeSystem key> }` (no index); passes Edit Mode enter / exit to those modules' `onEditMode` |
| `EditMode/Snap.lua`, `EditMode/Glue.lua` | our own Edit Mode frames (from AnotherHUD): `AddFrame`, positions per Edit Mode layout, snapping; only modules with a `defaultPosition` and no `system`, plus frames that are not modules through `Glue.addFrame(id, frame, label, defaultPosition)` / `Glue.removeFrame(id)` (same positions and snapping under their own id, no settings panel; queued until `registerAll`; the library has no remove, so a removed frame is hidden by its owner and only drops out of our tables) |
| `Core/Reactive.lua` | the reactive spell list per class and the glow rule (usable and not on cooldown) |
| `Core/Art.lua` | pure: Blizzard's bar art per bar (dot paths and pools) that Hide Blizzard art hides |
| `Core/Totems.lua` | pure totem bar rules: slot size and offsets, whether a slot is up (a secret flag counts as up), whether the bar shows, Edit Mode samples |
| `Core/Rings.lua` | pure radial menu rules: ring radius, slot positions and wedge angles, aiming with the cursor, keeping the ring on screen, adding / removing / moving / swapping slots |
| `Core/RingStore.lua` | saved radial menu rings per character (`ns.db.rings["Name-Realm"]`): new, delete, rename, key (one ring per key), copy from another character, change callbacks |
| `Core/RingSlot.lua` | radial menu slot actions: secure button attributes per kind (mount / toy / item / spell), slot from the cursor, pickup, info (icon, name, usable, count, cooldown); a missing API gives an unusable slot with the question mark icon |
| `Core/RingCatalog.lua` | radial menu picker lists: `list(tab)` for mounts / toys / items (bag items with a use) / spells (known, not passive) as rows { slot, name, icon, usable } sorted by name (name, icon, usable from `RingSlot.info`), `filter(list, text)` case-insensitive substring; a missing API gives an empty list |
| `Core/Fade.lua` | pure fading rule: the alpha a bar wants (combat, Edit Mode, mouse-over, opacity) and the step toward it |
| `Core/Look.lua` | pure look rules: skin of the profile and its palette / font (`Look.colors()`, `Look.font()`), edge lines, shading, icon tints, text sizes |
| `Skin/Blizzard.lua` | every Blizzard button region and hook name, in one place (missing names do nothing) |
| `Skin/Draw.lua` | drawing helpers for our own frames: tinted tiles, line rects, gradient strips, the gold cooldown font shared by action buttons and ring slots |
| `Skin/Base.lua` | the base of the button look, shared by action buttons and totem slots: panel fill (Classic round edge), skin edge lines, shading |
| `Skin/Button.lua` | the approved button look on a Blizzard button (our back / front / text frames, states from hooks) |
| `Skin/Glow.lua`, `Media/Glow/Halo.tga` | the gold pulse proc glow (also the aimed ring slot): one rounded picture in nine parts (four corners `slice` px, four stretched edges, no middle) tinted `glow` of the active palette (`Glow.paint` on every layout), an Alpha animation only (no size change). Texture drawn by `tools/render_glow.py` (`python tools/render_glow.py`) |
| `Skin/ProcFlipbook.lua` | the Blizzard skin's proc glow: Blizzard's proc loop flipbook (`Theme.atlas.procLoop`, `Theme.button.procFlipbook`) on a frame of ours; `Glow.attachFor` picks it in a native skin when `C_Texture.GetAtlasInfo` knows the atlas, else the smooth pulse |
| `Skin/Procs.lua` | which buttons glow: the client's proc events matched to each button's spell (or macro spell) |
| `Skin/Art.lua` | hides / shows the listed art by alpha 0, keeping each region's own alpha in our table |
| `Skin/BarFrame.lua` | padding 0: one skin panel of ours around the bar and 1 px dividers between the icons |
| `Skin/Fade.lua` | one driver frame of ours per fading bar: polls the mouse, animates the bar frame's alpha |
| `Skin/TotemSlot.lua` | one totem slot: a secure right-click `destroytotem` button of ours in the button look, time text binding, drain bar, empty look, samples |
| `Skin/RingView.lua`, `Media/Rings/*.tga` | one radial menu ring on screen: a DIALOG holder with 12 secure slot buttons (`AnotherBarsRingSlot<i>`) in the button look, the band, ring lines (stacked circle outlines), centre badge, aim wedge (`Wedge<n>`, turned with `SetRotation`), aimed name, "+" slot and the empty ring's hint; layout / showAt / hide wait for combat to end, setAim only touches our art. Textures drawn by `tools/render_rings.py` (`python tools/render_rings.py`) |
| `Skin/Autocast.lua`, `Media/Shapes/Disc.tga` | the pet autocast badge (disc stack as AnotherHUD's ring) |
| `Bars/Common.lua` | one module per bar: Look / Text settings, create skins its buttons; `Common.layout` runs art, padding and bar frame |
| `Bars/ActionBar.lua`, `Bars/Stance.lua`, `Bars/Pet.lua` | the ten bar modules (Pet adds the autocast badge) |
| `Bars/Totem.lua` | the totem bar module: holder, inner frame, four slots, `PLAYER_TOTEM_UPDATE`, Edit Mode samples, Blizzard's `TotemFrame` hidden |
| `Bars/Blizzard.lua` | the `micromenu` and `bagbar` modules (kind `misc`, `system = { name = "MicroMenu" / "Bags" }`): Hide and Opacity on Blizzard's `MicroMenuContainer` (else `MicroMenu`) and `BagsBar`, no restyle; a hidden bar stays hidden through a `hooksecurefunc(frame, "Show")`, shows fully in Edit Mode, and only a bar we hid is shown again |
| `Bars/Rings.lua` | the radial menu module (`ns.RingsModule`): one hidden secure launcher per ring (`AnotherBarsRingLauncher<uid>`, reused by uid) bound to the ring's key by an override binding click; key down opens the one ring view at the cursor, a driver frame of ours aims, key up copies the aimed slot's attributes onto the launcher and closes; a tap leaves it open (slot click, Escape, an empty-handed click outside: `GLOBAL_MOUSE_UP` with nothing on the cursor, so a drag can start); a slot click closes it in either mode; a slot edit while the key is held makes the key up use nothing (the ring stays open as a tap); `PLAYER_REGEN_DISABLED` closes it and the launcher's type is cleared on every close; drops and drags on the slots; bindings made again on store changes out of combat only when the rings or their keys changed, the open ring laid out again on every change; the store read again on `PLAYER_LOGIN` |
| `UI/RingButtons.lua` | the optional on-screen ring buttons (`ns.UI.RingButtons.refresh()`): one plain 36 px button per ring with `button` on (`AnotherBarsRingButton<uid>`, reused by uid) in the approved button look, first slot icon (the approved empty slot look for an empty ring), short key (`Rings.shortKey`) and name; a click opens the ring around it in tap mode (`RingsModule.open(uid, "tap", at)`); in Edit Mode as `"ring:<full character name>:<uid>"` (positions in `db.positions[layout]`, account-wide like the modules, so the id names the character as the uids are per character); refreshed on module create and every store change, out of combat (`rings:buttons`) |
| `UI/Settings.lua` | the Settings window: Blizzard's Settings panel, skin and bars on / off, the "Rings..." button |
| `UI/RingSetup.lua` | the radial menu setup window (`ns.UI.RingSetup.open(uid)`, `AnotherBarsRingSetup`): ring list, new / copy (our `ANOTHERBARS_RINGS_COPY` popup), name, press-a-key field (`keyFrom`, `takeKey`; `ANOTHERBARS_RINGS_KEY` popup for a key the game binds), on-screen button toggle, slot rows (up / down / remove), add slot, delete (`ANOTHERBARS_RINGS_DELETE`); also `RingSetup.widgets`, the small window widgets both windows draw with (skin panel, buttons, input boxes, check box, skin lines, icon in the button look) |
| `UI/RingPicker.lua` | the radial menu picker (`ns.UI.RingPicker.open(uid)`, `AnotherBarsRingPicker`): Mounts / Toys / Items / Spells tabs from `RingCatalog.list`, search through `RingCatalog.filter`, rows with Add (greyed at 12 slots); the list is read again on `GET_ITEM_INFO_RECEIVED` while open |
| `Core/Core.lua` | start-up and the `/abars` slash command |
| `Boot.lua` | starts the addon on `ADDON_LOADED` |

## The button skin

Each skinned button gets our frames, parented to the button (state in
the weak table of `Skin/Button.lua`, never on the button):

| Frame | Level | Holds |
| --- | --- | --- |
| back | button - 1 | the panel fill; Classic: the round tooltip edge (backdrop) |
| Blizzard's cooldown | button + 1 | moved inside the edge, our swipe alpha and gold countdown font |
| front | button + 2 | edge lines, shading, active edge and glow, hover / pressed / empty overlays |
| text | button + 3 | Blizzard's hotkey, count and macro name, re-parented (off = alpha 0) |
| glow | button + 4 | the proc glow |

Blizzard's normal, highlight, pushed, checked, flash, border and spell-alert
textures go to alpha 0. Hooks (`Skin/Blizzard.lua`):
`ActionButton_UpdateRangeIndicator`, the button's `Update` / `UpdateUsable` /
`SetChecked` / `SetButtonState`, `OnEnter` / `OnLeave` / `OnMouseDown` /
`OnMouseUp` (HookScript), the spell alert (`ActionButtonSpellAlertManager` or
the older overlay glow globals), and the pet bar's update with
`GetPetActionInfo`. Hook bodies only show, hide and tint our regions and the
icon. The active edge follows `GetChecked`, re-read after `SetChecked`,
`PostClick`, `Update`, a key release and `ACTIONBAR_UPDATE_STATE`: the game
clears the flag after a cast without calling `SetChecked` (seen in the client
with Whirlwind, Execute, Cleave and Bloodrage).

**Proc glow.** On Forever the game never signals a proc (no alert, no proc
event; Plan 3 results in `docs/CHECKLIST.md`). `Skin/Procs.lua` lights a
button when its spell, or the spell its macro casts, has the name of one of
the player's reactive spells (`Core/Reactive.lua`), `IsUsableAction` says
usable, and `C_Spell.GetSpellCooldown(id).isActive` is not true (no math on
cooldown numbers; an unknown cooldown counts as off, and `isOnGCD` true
means only the global cooldown, which does not hide the glow). It re-checks on
usable, cooldown, slot, page, bonus bar, target, target health and stance
events. The game's proc events (`SPELL_ACTIVATION_OVERLAY_GLOW_SHOW` /
`_HIDE`, `IsSpellOverlayed` at login) and the alert hooks stay as a second
source. Buff procs (Plan 7) are the third: `Reactive.BUFFS` lists per class a
proc buff (the aura on the player) and the spells worth spending it on; on
`UNIT_AURA` for the player, `PLAYER_ENTERING_WORLD` and start, Procs reads
each buff with `C_UnitAuras.GetPlayerAuraBySpellID` (only "is there an
aura", no aura fields; a secret result keeps the last state, no
`C_UnitAuras` counts as down). A listed spell (by name, also in a macro)
glows while one of its buffs is up and `IsUsableAction` is not plainly
false. `UNIT_AURA` fires often, so it re-checks the buttons only when a
proc buff changed state (never for a class without proc buffs). A button
glows when any of the three sources says so.

**Adding a reactive spell:** one line `{ id = <spell id>, name = "<name>" }`
under the class token in `Reactive.SPELLS` (`Core/Reactive.lua`); a new
class is a new key. Any rank's id works, since buttons match by name. The
tests never name the shipped list, so no test changes; a test checks every
entry is valid (`tests/test_reactive.lua`). Add a CHECKLIST line for the
client check.

**Adding a buff proc:** one entry `{ buff = <aura id>, name = "<buff>",
spells = { { id, name }, ... } }` under the class token in `Reactive.BUFFS`.
The buff id is the aura on the player, not the talent. A test checks every
entry's shape; add a CHECKLIST line for the client check.

**Padding and art (Plan 4).** `Common.layout(id)` runs per bar on create,
on a setting change, after Blizzard's `UpdateGridLayout`, when a button is
shown, on `PLAYER_ENTERING_WORLD` / `EDIT_MODE_LAYOUTS_UPDATED` (the main
bar's buttons only sit right once the Edit Mode layout is in) and on a skin
change (the edge width sets the padding-0 step). It queues, in this order:

1. `Skin/Art.lua`: Hide Blizzard art (the main bar's dividers are made on
   each layout, so they are hidden again each time).
2. `Layout.repack(id, Grid.spacing(padding, edge))` with Own padding on,
   else `Layout.reset(id)` (every moved button back on Blizzard's anchor).
   At padding 0 the spacing is `1 - 2 * edge`: the buttons overlap and
   their icons sit 1 px apart. Only shown buttons are packed (past "# of
   Icons" Blizzard leaves hidden ones on stale anchors); an empty slot that
   shows while a spell is dragged repacks the bar. `reset` restores only
   buttons still on our anchor.
3. `Skin/BarFrame.lua` at own padding 0: our panel, anchored to the
   outermost buttons of the repack, with `Grid.dividers` lines. The buttons
   get `opts.framed`: no fill or edge of their own, hover as a 1 px gold
   inner edge, and the glow placed around the icon (`Glow.place`).

**Fading (Plan 5).** `Common` calls `Skin.Fade.apply(id, fadeOpts)` on
create and on a setting change, outside `Combat.after` (alpha on a bar frame
is allowed in combat, Plan 1 spike). While the bar's opacity is below 100 a
driver frame of ours runs `OnUpdate`: every 0.1 s it reads `IsMouseOver` of
the bar frame (gaps included) and its shown buttons, then moves the bar's
alpha toward `Fade.target` with `Fade.step` (0.2 s up, 0.5 s down). It steps
its own copy of the alpha, never `GetAlpha` (the client stores a 32-bit float
that never reads back equal, and an outside change must not be fought), and
calls `SetAlpha` only when that copy changes: a settled bar is not written. Combat comes from `PLAYER_REGEN_DISABLED` /
`_ENABLED`, Edit Mode from LibEditMode's `enter` / `exit` callbacks
(`EditMode/System.lua`). Back at 100 the driver sets alpha 1 once (if it
changed it) and stops. `/abars fade` prints each driver's state
(`Skin.Fade.report`: combat, Edit Mode, our alpha, target, mouse, the
frame's alpha) for client checks. Never `UIFrameFadeIn` / `UIFrameFadeOut`: they write
`fadeInfo` onto the frame (taint). Our overlays, glow and bar frame are
children of the bar or its buttons and fade with it.

**Totem bar (Plan 6).** `EditMode/Glue.lua` creates the module out of
combat and registers its holder (`AnotherBarsTotemBar`) with `AddFrame`;
Blizzard's bars stay on `EditMode/System.lua` (`AddSystemSettings`), and
`Core.init` leaves the create of a module with a `defaultPosition` to Glue.
The holder carries an inner frame and four secure slot buttons
(`SecureActionButtonTemplate`, `type2 = "destroytotem"`, `totem-slot`),
created once and never shown, hidden or moved again in combat. Each
`PLAYER_TOTEM_UPDATE` reads `GetTotemInfo` per slot; `haveTotem` goes
through `Totems.isUp` (a secret counts as up), the icon to `SetTexture`, and
`GetTotemDuration(slot)` untouched to the drain bar's `SetTimerDuration`
(remaining time) and the duration text binding (as AnotherHUD's cast bar).
The bar shows by the inner frame's alpha (0 without totems), so a totem
dropped in combat shows at once; fading runs on the holder
(`Skin.Fade.apply("totem", opts, { frame, buttons })`). Edit Mode
(`onEditMode` from Glue) shows `Totems.SAMPLES` at full alpha. `TotemFrame`
is reparented to a hidden frame of ours, out of combat; turning the module
off needs a `/reload`.

**Adding an art region:** one dot path under the bar's id in
`Art.REGIONS` (`Core/Art.lua`), or a pool key in `Art.POOLS`. Names the
client doesn't have are skipped; add a CHECKLIST line for the client check.

**Secret values.** Every range, usable, mana, checked or autocast value from
the client goes through `Util.plain(v)` (nil for a secret) before a branch;
on nil the hook changes nothing, so Blizzard's own tint stays.

**Radial menu.** Rings live in `ns.db.rings["Wren Bashford"]`
(`Core/RingStore.lua`; the key is the full character name from
`UnitFullName("player")` (forename and surname: Forever has no realms), else
`UnitName("player")`; rings saved under the earlier "Name-Realm" or name-only
keys move over on first read; while the client doesn't know the name yet,
`charKey()` is nil and `mine()` an unsaved empty table); every change fires
`RingStore.onChange` (each listener under `pcall`, errors to
`geterrorhandler()`), and edits
made on a ring's own tables (slot lists, the button flag: drags in
`Bars/Rings.lua`, the setup window's slot rows, the picker's Add) call
`RingStore.changed(uid)` so every listener hears them. The listeners are
`RingsModule.refresh` (launchers and override bindings rebuilt and the open
ring laid out again, out of combat through `Combat.after("rings:bindings")`),
`RingButtons.refresh` and the two windows' repaint. The ring view, slots and
launchers are secure (`Skin/RingView.lua`, `Bars/Rings.lua`); the setup
window, the picker and the on-screen buttons are plain frames of ours, so
nothing in them waits for combat. The two windows don't open in combat and
close on `PLAYER_REGEN_DISABLED`; the on-screen buttons stay shown in combat
(a click there only prints the message). Both windows sit at DIALOG strata, move by
dragging, close on Escape through `UISpecialFrames` and confirm with our
own `StaticPopupDialogs` entries (`ANOTHERBARS_RINGS_*`). The key field
waits for the next key on the field's own `OnKeyDown` (keyboard taken from
the game while it waits), builds `ALT-` / `CTRL-` / `SHIFT-` prefixes in
that order (the game's own), ignores lone modifiers and takes mouse buttons 3-5
(`OnMouseDown`); a key another ring has is refused, a key with a game
binding (`GetBindingAction`) asks first. Slots are `{ kind, id }`
(`Core/RingSlot.lua` turns them into secure attributes); the picker's lists
come from `Core/RingCatalog.lua`. `/abars rings` and the Settings button
open the setup.

**Skins and palettes.** A skin (`Theme.skins`) names its border, ring
shades, buttons and lines picks, a palette and a font. Classic, Forge and
Slate use the leather palette (`Theme.colors`) and the game font; Modern
(AnotherHUD's approved mockup 8) uses Polaris (AnotherLedger's preset, its
own table in `Theme.palettes`), Inter, the Rounded edge (a backdrop strip,
edge width 1) and a 2 px ring (`Theme.ringShades`). The skin is one per
profile, so every part paints from `Look.colors()` / `Look.font()`, never
from `Theme.colors` or `Theme.fonts.file` directly. Palette keys beyond
AnotherHUD's: `glow` (proc glow, autocast halo, radial aim wedge) and
`hoverFill`; hover edges use `buttonEdgeHover`. The cooldown font object is
made per skin look (`AnotherBarsCooldown<size>` for leather in the game
font, `AnotherBarsCooldown<size><skin id>` otherwise). The setup windows' widgets (`RingSetup.widgets`) remember each text's size
and palette key; `W.restyle` repaints them on every window open and on a
skin switch. New profiles start
Modern (`DB.lua`); a saved profile without a skin is from before Modern and
gets Classic.

**Native skins (Blizzard, APPROVED.md §10).** A skin with `native = true`
keeps Blizzard's own button art; `Look.native()` is the one switch.
`Button.skin` then only adds the proc glow (`Glow.attachFor`: Blizzard's
flipbook from `Skin/ProcFlipbook.lua` when `C_Texture.GetAtlasInfo` knows
`Theme.atlas.procLoop`, else the smooth pulse in the palette's `glow`) and
wires the alert hook; the shared range / checked hooks skip native states.
`Autocast.attach` makes no badge, `Look.framed` is false and
`Common.layout` repacks with the bar's padding as is (0 = touching).
Our own slots (totem, ring) draw `Theme.atlas` art through
`Base.layout` (frameArt, returns edge 0) and `Base.nativeIcon` (icon over
the button with Blizzard's mask); the totem holder grows by the time line
(`Totems.holderSize(native)`). Blizzard's regions can't be given back
live, so `Settings.setSkin` returns `true, true` for a switch into or out
of a native skin, stores the new skin, pins the drawn one
(`Look.pin`) and asks for a `/reload`. Palette `blizzard` is shared with
AnotherHUD and AnotherLedger.

**Relayout.** A skin change (Settings window) calls `Button.relayoutAll`,
`Autocast.relayoutAll` and `TotemSlot.relayoutAll` out of combat; a bar setting re-skins that bar's
buttons (`Button.skin` again only relayouts).
