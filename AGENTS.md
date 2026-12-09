# AGENTS.md

2D platformer in Godot 4.7 (GDScript). No package manager, build system, tests, or lint.

## Run / verify
- Main scene: `menu.tscn` (`project.godot` → `run/main_scene`); menu button plays a portal anim then loads `res://1.tscn`.
- Headless load/type check (from repo root): `godot --headless --path . --quit`.
- Machine-specific setup (e.g. local Godot binary path) belongs in `AGENTS.MACHINE.md` (gitignored); update it when applicable.
- Controls: `A`/`D` or arrows move, `Space` jump, `J`/`R` jetpack, `Ctrl+R` restart level (`left`, `right`, `jump`, `jetpack`, `restart`).

## Gotchas
- **Walls are procedural:** `levelCommon.gd` `_ready()` builds four `StaticBody2D` colliders from `get_viewport_rect().size`. Attached as the root script on `1.tscn` only; walls exist only at runtime and do not rescale on window resize.
- **Stretch config:** `canvas_items` / `expand` (`project.godot`) means viewport size varies by window; code reading viewport size must account for this (as `levelCommon.gd` does).
- **Player scene layout:** `player.tscn` root is a `Node2D` wrapper; the `CharacterBody2D` (with `player.gd`, sprite, collision) is the inner child named `player`. HUD/on-screen controls are siblings of that body and must reference it as `../player` (not `$player`).
- **Save/load:** `GlobalState` (`globalState.gd`, autoload) holds progress (`UnlockedLevels`, `Coins`) and persists to `user://save.cfg` (ConfigFile). It loads in `_ready()`; `loadSave()` always calls `save()` afterward, so a missing/corrupt save is overwritten with defaults.
- **Physics callbacks:** scene changes/removals triggered by physics signals (e.g. `Area2D.body_entered` in `end_flag.gd`) must be deferred (`get_tree().call_deferred("change_scene_to_file", ...)`), not called directly.
- **Input overlap:** `R` is bound to `jetpack` and `Ctrl+R` to `restart`; keep these bindings consistent when editing the input map.
- **Rendering/physics are non-default:** `rendering/rendering_device/driver.windows="d3d12"` and `physics/3d/physics_engine="Jolt Physics"` are intentionally set even for a 2D project — don't "fix" them.
- **UID/import sidecars:** every `.gd`/asset has a sibling `.uid` (and `.import`) file; scenes reference resources by `uid://...`, not path. Never hand-edit UIDs; let the editor regenerate them and commit the sidecar files.
- `.godot/` is gitignored; `.import`/`.uid` files are committed.
- **Controller buttons:** use Nintendo button names/mappings unless the user asks otherwise.

## Structure
- `project.godot` — engine config/input map (do not edit `[input]` by hand; use the editor).
- `globalState.gd` — `GlobalState` autoload; save/load (`user://save.cfg`).
- `menu.tscn` / `menu.gd` / `select-1.gd` — main menu; portal button transitions to level 1.
- `1.tscn` — level 1: root (`levelCommon.gd`) + `player.tscn` + `block.tscn` instances + `end flag.tscn`.
- `player.tscn` / `player.gd` — player wrapper scene and `CharacterBody2D` controller (movement, jump, jetpack).
- `block.tscn` — static block (sprite + collision).
- `end flag.tscn` / `end_flag.gd` — level-end `Area2D`; unlocks next level, saves, returns to menu.
- `levelCommon.gd` — shared level logic: runtime-generated screen-bounding walls and `restart` action.
- `virtual_joystick.gd` / `jump_button.gd` / `jetpackUsesDisplay.gd` — on-screen touch controls/HUD used by `player.tscn`.
