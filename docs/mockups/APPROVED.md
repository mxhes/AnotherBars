# Approved mockups

Copied from AnotherHUD's `docs/mockups/` (approved there on 2026-11-21; the
action bars moved to AnotherBars on 2026-11-25). Pages 4 and 5 are kept as
they were approved; page 5 also shows the class resource bar, which stays in
AnotherHUD.

The art the player approved, per mockup page in this folder. Open a page via a
local web server from this folder (for example `python -m http.server`), as
the pages load `kit.js`, `kit.css` and `units.js`. Colors and skin rules come
from AnotherLedger's `Theme.lua` (`Theme.colors`, `Theme.edgeRects`,
`Theme.skinScales`); every part is drawn in all four skins (Classic, Forge,
Slate, Gilded) and tinted with the theme colors.

**Gilded is withdrawn** (2026-11-26) and **removed** (2026-11-28): the
player dropped the skin from every Another addon. `kit.js` no longer offers
it in the skin picker; the Gilded parts below (studs, 6 px border, dotted
lines) are history, not approved art.

**Modern** (approved 2026-11-29 in AnotherHUD's `docs/mockups/8-modern.html`,
its APPROVED.md §8, "for AnotherHUD and AnotherBars"): AnotherLedger's
Polaris colors and Inter, the Rounded 1 px edge with 4 px corners, 2 px
rings, Flat buttons, Plain lines; hover lights the edge sky blue (`80d1ff`)
with a faint sky blue fill; the active edge, cooldown time and the proc
glow (and the radial aim wedge) in amber (`e6ba66`). `kit.js` / `kit.css`
are AnotherHUD's (with the Modern palette and Inter), so every page can show
it in the skin picker.

Shared rules (all mockups):

- **Panel**: `panelTint` (0.15, 0.10, 0.06) fill; border = the skin's
  `edgeRects` lines in `panelBorder` (0.55, 0.42, 0.24) shades (Classic: the
  soft round tooltip edge, ~4 px; Forge bevel 5 px; Slate thin 2 px; Gilded
  6 px plus 10 px corner studs).
- **Ring** (portrait and round badges): the same border lines bent into a
  circle, outside in; Gilded adds four 9 px studs at 45 / 135 / 225 / 315 deg.
- **Dividers** (between health and power, beside a cast icon): the skin's
  Lines pick in `goldLine` (gold / groove / plain / dotted).
- **Texts**: game font (FRIZQT) with outline; level numbers in `gold`.

## 4. Action buttons and proc glow (`4-buttons.html`)

- Edge variant: **A, skin border**: the frames' border lines around the icon
  (Classic soft round 3 px with 4 px corner radius, Forge bevel 5 px, Slate
  2 px, Gilded 6 px plus 7 px corner studs), `panelTint` behind. Icon cropped
  to fill the inside.
- Buttons pick shading inside the edge: Bronze = 1 px dark line
  (`panelBorder` x 0.3) plus a faint warm top light; Raised = 1 px light
  top / left (`panelBorder` x 1.9) and dark bottom / right (x 0.25); Flat =
  nothing.
- States: hover = edge lines in `goldLine` plus a 16% warm overlay; pressed =
  icon at 70% brightness; active / toggled = 2 px `gold` inner edge with a
  soft gold inner glow; empty slot = panel at 75% with a dark inner shadow.
- Tints: out of range red (0.8, 0.1, 0.1) multiplied on the icon and the
  hotkey in red; no mana blue (0.5, 0.5, 1); unusable grey (desaturated,
  ~55% brightness). Cooldown: 72% black swipe, time centered in `gold` 15 pt.
- Texts (at 40 px): hotkey top right 10 pt white; count / charges bottom
  right 12 pt; macro name bottom center 9 pt cream (0.93, 0.87, 0.72).
- Proc glow: **1, Gold pulse**: a halo 5 px outside the button (2 px
  `goldLine` line, 10 px outer glow at 75%, 8 px inner glow at 60%) that
  breathes between 55% and 100% opacity and 100-106% size, 1.1 s per cycle.
  Drawn smooth since 2026-11-29 (§9: one rounded picture, brightness only).

## 5. Totem bar (`5-resources.html`, totem part)

- Totem bar: **as shown**. Four 32 px slots, 4 px apart, in the approved
  action button look (skin border); time left in `gold` 11 pt at the bottom of
  the icon; a 3 px `goldLine` bar under each slot that drains with the time
  left; an empty slot is a faint panel (50%) with a dim 1 px edge.

## 6. Padding 0 (`6-padding.html`)

- Variant: **C, one bar frame** (the player's choice; Claude had suggested B,
  shared border). At padding 0 the buttons lose their own skin border: one
  skin panel (the frames' `panelTint` fill at full opacity, the skin's border
  lines, Classic 5 px round corners, Gilded studs on the panel's four
  corners) wraps the whole bar, rows included.
- Inside, the icons keep the approved icon size (button size minus twice the
  skin's border width) and sit 1 px apart; the 1 px between them is a divider
  in the skin's Lines pick (gold / groove / plain / dotted), vertical between
  columns, horizontal between rows.
- Each icon keeps the Buttons pick shading (Bronze / Raised / Flat) and the
  approved states, drawn inside the icon: hover = 1 px `goldLine` inner edge
  plus the 16% warm overlay; active = 2 px `gold` inner edge with the soft
  inner glow; empty slot = panel at 75% with the dark inner shadow;
  cooldown, tints and texts as in §4. The proc glow (§4) sits around the
  icon, 5 px out, over the panel and its neighbours.
- Padding 1 px and up: back to the approved per-button look (§4) with real
  gaps; only 0 switches to the bar frame.
- Placement: **first button fixed**. Blizzard's bar frame keeps its size;
  the buttons close up toward button 1, which stays where Blizzard put it;
  the free space is at the far end.
- Open for Plan 4 (not art): the icons sit closer than Blizzard's button
  frames are wide, so neighbouring buttons' frames overlap; which button
  takes a click in the overlap has to be checked in the client.

## 7. Pet bar autocast (`7-pet.html`)

- Marker: **3, badge** (the player's choice; Claude had suggested 1, corner
  notch). An 11 px round badge in the top-left inside corner of the icon:
  the skin's ring lines (as the level badge on AnotherHUD's unit frames, no
  studs) around a `panelTint` fill.
- Autocast on: a 4 px `gold` dot in the badge with a soft `goldLine` glow,
  breathing between 70% and 100% opacity, 1.4 s per cycle.
- Can autocast, but off: the empty badge. Abilities that can't autocast have
  no badge.
- The pet bar uses the approved button look (§4) at Blizzard's pet button
  size; toggled commands / stances (Attack, Defensive, ...) use the approved
  active state.

## 8. Radial menu (`8-radial.html`)

- Ring look: **1, slots on a ring line** (Claude's pick). Slots are the
  approved action button (§4) at 32 px, spread evenly on one circle (first
  slot at the top, clockwise). The circle is the skin's ring lines (as the
  portrait ring) over a faint dark band (`panelTint`, fading in and out
  around the line, ~70% at its strongest).
- Radius grows with the slot count: at least 66 px, else (slot size + 20) x
  slots / 2 pi, so slots never touch; 12 slots at most.
- Centre badge: a 34 px disc (`panelTint`) in the skin's ring lines with
  the ring name in `gold` 8 pt; the aimed slot's name under it, white 10 pt.
- Aimed slot: a soft `goldLine` wedge (50% at the centre side, fading
  outward, cut out around the badge) from the centre toward the slot; the
  slot shows the approved hover state plus the gold pulse glow (§4). A
  greyed slot (unusable) is drawn as the unusable tint and still lights up
  when aimed.
- Dead zone: nothing aimed, no wedge, no name.
- Dragging onto a ring: a "+" slot (empty slot look, gold "+") takes the
  next place and the ring spreads to make room.
- Empty ring: the badge plus a small panel "Drag something here or" with an
  "Open setup" button.
- On-screen ring button: the approved button at 36 px, the ring's first
  slot as icon, the key in the hotkey corner, the ring name under it (9 pt).
- Setup menu and picker: our own windows in the skin's panel, as drawn
  (ring list left, chosen ring right with name, key, button toggle and slot
  rows with up / down / remove; picker with Mounts / Toys / Items / Spells
  tabs, search box, rows with an Add button).

## 9. Smooth glow (`9-glow.html`)

- Approved 2026-11-29: **1, the gold pulse drawn smooth**. Replaces the
  drawing of the §4 proc glow (the look stays the gold pulse); used on the
  action bars and on the aimed slot of a radial menu ring (§8).
- One pre-drawn picture with rounded corners: a 2 px `goldLine` line 3-5 px
  outside the button, a soft glow outside it (75%, fading to 0 at 15 px out)
  and inside it (60%, gone about 10 px in). Cut into nine parts so it fits
  any button size; the middle stays empty.
- Breathes in brightness only, 55% to 100%, 1.1 s per cycle; no size change
  (the old 100-106% size pulse is dropped: it made the edges shimmer).

## 10. Blizzard skin (`10-blizzard.html`)

- Approved 2026-12-02 (also published as a private page for the player).
  A fifth skin, **Blizzard**, shared by name, palette and fonts with
  AnotherHUD and AnotherLedger.
- **Buttons: Blizzard's own art as it is.** On the action, stance and pet
  bars we stop hiding and restyling anything: Blizzard's icon frame, icon
  mask, empty slot, hover, pressed, checked, flash, cooldown (swipe, edge,
  numbers), range / mana / usable tints, hotkey / count / macro fonts and
  the pet autocast overlay stay as Blizzard draws them.
- **Padding 0: Blizzard frames touch.** No bar frame of ours; each button
  keeps its own Blizzard frame and the buttons sit edge to edge.
- **Proc glow: Blizzard's own proc animation** (the loop flipbook), played
  by us from the reactive / buff lists. If its atlas is missing on Forever:
  the §9 smooth pulse tinted Blizzard yellow `ffd100`.
- **Totem bar:** the same Blizzard button art on our slots, the time left
  under the icon in Blizzard's small white font, **no drain bar**.
- Radial menu: slots in the Blizzard button art; ring lines, band and
  wedge stay our pictures, tinted in the shared palette (bronze `8c6b3e`,
  gold `e6c35c`). The setup windows in Blizzard templates get their own
  mockup later.
- Shared palette (AnotherHUD's "blizzard" table): panelTint `1a1612`
  (0.92), panelBorder `8c6b3e`, goldLine `c9a24a`, gold `e6c35c`,
  Blizzard yellow `ffd100`, ink `ffffff`, hint `9a948a`, buttonFill
  `8a2b12`, selected `1f3c6e`, inputFill `0e0c0a`. Fonts: `Fonts\FRIZQT__.TTF`
  for texts, `Fonts\ARIALN.TTF` for numbers.
