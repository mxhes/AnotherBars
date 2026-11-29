# Micro Menu and Bag Bar: hide and opacity (short design)

Asked by the player on 2026-11-29; approved the same day.

- **Intent:** the player wants Blizzard's Micro Menu and Bag Bar out of the
  way: hidden, or shown at a lower opacity, set in Edit Mode.
- **Goals:** a **Hide** checkbox and an **Opacity** slider (10-100 %,
  default 100) on each bar's own Edit Mode panel, below Blizzard's settings
  (as the action bars). Hidden = gone and not clickable; key bindings (B,
  C, ...) keep working. Opacity = shown at that opacity all the time. In
  Edit Mode both show fully, so a hidden bar can be found and turned back
  on. Look settings per profile.
- **Non-goals:** restyling the buttons in the suite look (a separate
  request, mockups first); mouse-over or combat fading; our own bars.
- **Anti-goals:** taint of Blizzard's bars or Edit Mode; a hidden bar that
  still catches clicks.
- **Constraints:** AnotherBars (bars of buttons; AnotherHUD stays out of
  action bars). Changes on Blizzard frames out of combat if protected
  (`ns.Combat.after`). Unverified Forever APIs marked and listed in
  `docs/CHECKLIST.md`.
- **Approaches:** (A, chosen) settings on Blizzard's own Edit Mode panels
  through LibEditMode `AddSystemSettings`, as the action bars do; (B)
  settings only in the AnotherBars Settings window: against "in Edit Mode";
  (C) our own replacement bars: far more than asked.
- **Builder's calls:** two `misc` modules (`micromenu`, `bagbar`, not in the
  Settings window's "wear the look" list); `spec.system = { name = ... }`
  selects `Enum.EditModeSystem.MicroMenu` / `.Bags` (no index); the frames
  are `MicroMenuContainer` (else `MicroMenu`) and `BagsBar`; Hide hides the
  frame and hooks its `Show` to keep it hidden outside Edit Mode.
