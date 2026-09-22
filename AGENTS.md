# AGENTS.md

2D platformer in Godot 4.7 (GDScript). No package manager, build system, tests, or lint — verification is opening the project in the Godot editor or running the main scene. `godot` is not on PATH; use the Godot 4.7 editor binary explicitly.

## Run / verify
- Main scene: `node_2d.tscn` (`project.godot` → `run/main_scene`).
- Launch headlessly from repo root: `godot --headless --path . --quit` (type-checks scripts on load).
- Expected controls: `A`/`D`/arrows move, `Space` jumps (input actions `left`, `right`, `jump`).

## Gotchas
- **Walls are procedural:** `walls.gd` `_ready()` builds four `StaticBody2D` colliders from `get_viewport_rect().size`. The scene looks empty in the editor; walls only exist at runtime and do not exist/rescale if the window resizes.
- **Stretch config:** `canvas_items` / `expand` (`project.godot`) means viewport size varies by window; code reading viewport size must account for this (already what `walls.gd` does).
- **Rendering/physics are non-default:** `rendering/rendering_device/driver.windows="d3d12"` and `physics/3d/physics_engine="Jolt Physics"` are intentionally set even for a 2D project — don't "fix" them.
- **Superfluous uid files:** every `.gd`/asset has a sibling `.uid` (and `.import`) file; scenes reference scripts/textures by `uid://...`, not path. Never hand-edit uids; let the editor regenerate them and commit the sidecar files.
- **player.gd:** the sprite is resolved once via `@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D` and `flip_h` mirrors it for leftward movement. The sprite is offset at `position = Vector2(88, 90)` (pivot is off-center), so flipping only mirrors around that pivot — acceptable for now but worth revisiting.
- `.godot/` is gitignored; `.import`/`.uid` files are committed.

## Structure
- `project.godot` — engine config incl. input map (do not edit `[input]` by hand; use the editor).
- `node_2d.tscn` — main scene: root (walls) + `player` (CharacterBody2D with `AnimatedSprite2D` and `CollisionShape2D`).
- `player.gd` — player controller (`CharacterBody2D`).
- `walls.gd` — runtime-generated screen-bounding walls.
- `playerAnim/` — animation frames (3 PNGs) driving the `walk` SpriteFrames.