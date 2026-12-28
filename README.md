# MM2 Fucker By psych0pat3

Standalone Murder Mystery 2 cheat suite for Roblox (executor loadstring build).

## Quick start

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gaypridee/MM2/refs/heads/main/main.lua"))()
```

Or paste the whole content of `main.lua` (same file as `dist/mm2_fucker.lua`) into your executor.

`main.lua` at the folder root is the entry point to loadstring: it is byte-identical to
`dist/mm2_fucker.lua` and `dist/vertex_mm2.lua`.

- Menu key: `LeftControl` by default (editable in Settings -> Menu Toggle Key).
- Config + profiles folder: `mm2_fucker/` (executor workspace folder).
- Active profile: `mm2_fucker/config.json` and `mm2_fucker/profiles/<name>.json`.

## Structure

```
src/
  00_core.lua       defaults, config, save/load profiles
  05_assets.lua     generated base64 fallback of assets/ (do not edit by hand)
  10_theme.lua      native Luau UI engine: CanvasGroup glass panels, UIShadow, UIScale animations, 7 color themes, themed MM2 logo, real icon images
  20_roles.lua      role detection (Murderer / Sheriff / Hero / Innocent)
  30_pickup.lua     gun drop pickup without teleport
  35_fling.lua      original ConstraintPhysics-v4 contact fling engine (Spin / Outward)
  36_antifling.lua  anti-fling guard: collision shield, teleport-flinger detection, pre/post physics rewind + brief anchor
  40_esp.lua        outline box + skeleton ESP, usernames, gun drops
  50_combat.lua     Silent Aim + tunable humanized Flick Shot
  60_trade.lua      Supreme Values trade helper
  70_misc.lua       FPS cap, anti-lag, speed
  80_ui.lua         tabs, widgets, profiles modal (delegates to themed prompt)
  99_boot.lua       boot order + ordered teardown
assets/
  images/mm2_logo.png        real MM2 logo shown in the rounded header badge
  icons/settings.png         tab + page icons (settings, esp, innocent, sheriff, fling, trade, misc)
  icons/esp.png
  icons/innocent.png
  icons/sheriff.png
  icons/fling.png
  icons/trade.png
  icons/misc.png
tools/
  embed_assets.js   regenerates src/05_assets.lua from assets/ (node tools/embed_assets.js)
dist/
  mm2_fucker.lua    concatenated ready-to-load script
  vertex_mm2.lua    identical legacy copy
main.lua            the file to loadstring / paste (identical to dist/mm2_fucker.lua)
build.js            concatenates src -> dist (ASCII only)
```

## Features

### ESP
- Outline boxes only (no fill), dark back stroke for contrast.
- Skeleton lines for R6 and R15 rigs.
- Role colors: Murderer red, Sheriff blue, Hero yellow, Innocent green.
- Real username above the box (not the display/profile name).
- Role label + distance below the box.
- Gun drop outline + distance through walls.
- No health bar and no health percentage.

### Fling (original ConstraintPhysics-v4 contact engine, restored in 3.6.0)
- The original contact fling: your root is pinned onto the target's collidable body
  with a huge contact velocity so the physics contact launches the target, then the
  local root is glued back and returned to the saved floor anchor when it stops.
- Uses the live Fling tab keys: Push Speed maps to the contact spin speed, Contact
  Overlap maps to the contact offset, Spin Rate, Burst Duration, Recovery Delay,
  Max Bursts, Return To Start, Cancel On Move, Auto Fling, Auto Range.
- Player picker by username with live role and distance, crosshair/nearest pick.
- Anti-Fling shield pauses itself before the burst (collisions restored on other
  players so the contact transfers) and re-engages after the fling stops.
- Auto-stops when the target is launched, eliminated, you take damage, lose 75%
  health, or move with Cancel On Move.

### Silent Aim
- Enabled by default, key `E` (hold by default, Toggle available).
- Auto-equips the gun from the Backpack and waits Equip Sync Delay so the
  server accepts the shot, then fires the Shoot remote at the threat.
- Silent Aim Wall Check toggle: while on, a target blocked by a wall is never
  fired at and the gun is never equipped, even while the key is held.
- Target priority Crosshair or Nearest.

### Flick Shot
- Key `F` by default, auto-equips the gun only after a visible target is found.
- Flick Shot Wall Check toggle: if a wall blocks the line of sight, the flick
  does not start, does not equip the gun, and an in-flight flick cancels on wall.
- Instant crosshair shot when a threat is inside Crosshair Radius.
- Otherwise humanized camera flick with full parameter set:
  Flick Motion, Flick Speed, Move Time Min/Max, Flick Curve, Overshoot,
  Humanize Motion, Jitter Amount, Jitter Frequency, Lock Time, Fire Delay,
  Return Camera, Return Time, Return Easing, Aim Point, Crosshair Radius,
  Flick Cooldown, Auto Equip Gun.

### Anti-Fling
- Enabled by default on the Fling tab.
- Pre-physics shield strips collisions from other players and loose parts moving at
  fling speed (linear > 150, spin > 40 rad/s) and from players that CFrame-teleport
  onto you (position delta > 3.5 studs in one frame), then restores them after
  Threat Memory expires.
- Forced launches (huge linear velocity, spin above Spin Limit, sudden downward
  impulse) are caught both before physics integrates them (Stepped) and after
  physics (Heartbeat): velocity zeroed, CFrame rewound to the last clean frame and
  the root briefly anchored (0.16 s) so the impulse cannot stick.
- Ragdoll/FallingDown humanoid states disabled while active and an injected
  PlatformStand is cleared and reset to GettingUp.
- Pauses safely while you fling yourself or sit, resumes after Self Grace.
- Tunables: Enable, Speed Threshold, Spin Limit, Threat Memory, Self Grace,
  Touch Shield Radius, Loose Warn Radius. Live status line on the Fling tab.

### UI
- Built only with native Roblox GUI instances and Luau: no external UI libraries.
- Strictly English on every client locale: all TextLabels/TextButtons/TextBoxes are
  created with AutoLocalize = false (Roblox auto-translation is disabled for the UI).
- Compact 660x440 rounded glass window (CanvasGroup clipping, corner radius on every surface, gradient rim stroke, UIShadow depth).
- Real MM2 logo in the 40 px rounded header badge with a pulsing accent halo; badge and
  logo read assets/images/mm2_logo.png; icons read assets/icons/*.png.
- Tabs and tab page badges use real icon images tinted live by the theme palette
  (gear, eye, shield, crosshair, tornado, exchange, sliders).
- Ambient aurora background: four soft radial glows built from eight low-alpha
  concentric discs (true gradient, no opaque blob), each with a rotating gradient arc
  ring, an expanding sonar pulse ring, and slow drift/breathing, plus eight floating
  accent sparks. They follow the active theme colors.
- Header and card sheen, pulsing status dot, hover/press UIScale on buttons, tab rows and cards.
- Rounded cards with hover accent bar and stroke; gradient toggle pills with shadowed knob; sliders with value badge and glowing knob; keybind buttons with listening pulse; dropdowns with scale-in CanvasGroup popup.
- Player list with role dots, distance readout and animated selection highlight.
- Info banners with accent dot, auto-hiding when empty.
- Toasts slide/fade in with a progress bar (max 4 on screen); profile prompt modal pops in with rounded input and Save/Cancel buttons (Enter submits, empty name shakes, 30 s timeout).
- Seven live color themes: Emerald, Rose, Violet, Crimson, Ocean, Sunset, Mono.
- Animations toggle rebuilds the UI with tweens/loops disabled for low-end setups.
- Multiple named config profiles: load, save as, delete (Default always available).

### Assets (icons and MM2 logo)
- The icon and logo PNG files live in the script folder under `assets/icons/` and
  `assets/images/`.
- At runtime the UI looks for them through `getcustomasset` in this order:
  `assets/<rel>`, `MM2-Fucker-By-psych0pat3/assets/<rel>`, `vertex-mm2/assets/<rel>`,
  `mm2_fucker/assets/<rel>` (executor workspace-relative).
- If the folder is not visible to the executor, or the folder copy is older than the
  embedded one, the identical images embedded in `src/05_assets.lua` are written to
  `mm2_fucker/assets/<V.Version>/<rel>` and loaded from there, so icons and the
  MM2 logo always render (including the pure-white Sheriff crosshair icon).
- After changing a PNG in `assets/`, run `node tools/embed_assets.js` to refresh the
  embedded fallback, then `node build.js`.

## Rebuild

```
node tools/embed_assets.js
node build.js
```

Writes `dist/mm2_fucker.lua` and an identical `dist/vertex_mm2.lua`.
ASCII-only output. Validate with `luau-compile --binary dist/mm2_fucker.lua`.

## Notes
- Stream Proof is intentionally non-functional in this build and ignored.
- Gun pickup uses drop detection + remote/prompt/touch calls, no teleport.
