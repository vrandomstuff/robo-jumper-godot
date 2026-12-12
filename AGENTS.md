# AGENTS.md

2D platformer in Godot 4.7 (GDScript). No package manager, build system, tests, or lint.

## Machine-specific setup
- Read `AGENTS.MACHINE.md` before attempting local development or build commands when it exists. It contains machine-specific tool paths and environment details. Keep machine-specific paths and configuration out of this shared file.

## Run / verify
- Project/main-scene load check: `godot --headless --path . --quit`.
- A single level scene (the main scene is the menu, so the project-load check does **not** exercise level scenes): `godot --headless --path . res://lvlN.tscn --quit` (example: `res://lvl1.tscn`).
- Run relevant headless checks after changes that could affect project loading, scripts, scenes, resources, or configuration. Choose individual level-scene checks when appropriate.
- If `godot` is not on `PATH`, use the local binary path from `AGENTS.MACHINE.md`.
- Controls: `A`/`D` or arrows move, `Space` jump, `J`/`R` jetpack, `Ctrl+R` restart (`left`, `right`, `jump`, `jetpack`, `restart`).

## iOS package (`just ios`, local)
- Local `just ios` flow (distinct from CI): exports the PCK (`--export-pack iOS`, preset `iOS`), moves it into `templates/iOS template/Payload/Robo Jumper.app/`, then zips `Payload/` (the only folder at the zip root) to `build/iOS.ipa`. Override the Godot binary with the `GODOT_BIN` env var; it defaults to `godot` on `PATH`.
- `templates/.gdignore` is required: without it Godot's `--import` scans the template app, writes `.import` sidecars into the bundle (which end up in the `.ipa`), and can pull template assets into the PCK. Keep it. The injected `*.pck` is gitignored.
- `build/.gdignore` and `build-ios/.gdignore` are required for the same reason: both dirs hold images (bundle icons, the third-party builder's assets) that otherwise get imported and packed into the PCK by `--export-pack`. These are local-only files because both dirs are gitignored; re-create them after cleaning/re-cloning.

## Level / progression wiring
- `menu.tscn` holds one `levelSelectButton.tscn` instance per level; the instance's `level` export drives everything (unlock check, `res://lvl%d.tscn` target, label text via `@tool levelSelectLabel.gd` — don't hand-edit the Label's `text`).
- Adding level N needs three edits: `lvlN.tscn`, an instance in `menu.tscn` with `level = N`, and `level = N` on the end-flag instance inside `lvlN.tscn`.
- Flag root (`endFlagRoot.gd`) exports `level` (default 1); `end_flag.gd` unlocks `level + 1` unless the Area2D's own `unlock_level` is set. A flag in `lvlN.tscn` without `level = N` silently unlocks level 2 instead of N+1, with no error — that omission is easy to miss because the scene still loads fine.
- Progress is the `GlobalState` autoload (`user://save.cfg`, ConfigFile): `UnlockedLevels` starts as `[1]`, and `loadSave()` re-saves immediately, so a missing/corrupt save is overwritten with defaults. The ConfigFile keys (`unlockedLevels`, `coins` in the `save` section) are the on-disk contract — renaming one silently resets that value to its default on the next load.
- `endFlagRoot.gd` and `levelSelectButton.gd` are one-line export holders on scene roots; the logic sits on children that reach the root via `owner` (flag Area2D) or `get_parent()` (button). Keep that split when re-nesting.
- In-level `Label`s should primarily introduce or explain mechanics, controls, or gameplay concepts to the player (e.g. the keybinds label in `lvl1.tscn`). Avoid labels for narration, decoration, or information that doesn't help the player understand a mechanic or how to play.

## Conventions (non-default — follow these)
- Keep changes scoped to the task. Don't reformat, rename or "fix" unrelated files, scenes or `export_presets.cfg` entries.
- Updating `AGENTS.md` is always allowed and encouraged: record hard-won context here so the next session doesn't rediscover it.
- Follow existing GDScript indentation conventions. Avoid reformatting unrelated code or manually reserializing `.tscn` files. `.gitattributes` keeps every text file LF; `.editorconfig` only pins UTF-8.
- Treat `.tscn` files as Godot-editor-managed serialization. Prefer editing scenes in the Godot editor and avoid manual formatting/reserialization churn.
- **Identifier casing (GDScript):** PascalCase for globals — the `GlobalState` autoload's state is `UnlockedLevels` and `Coins`; camelCase for other vars/functions you add (`jetpackUses`, `loadSave`, `configFile`); SCREAMING_SNAKE for constants (`SPEED`, `JUMP`). Godot's built-in methods, signals and callbacks keep their snake_case, and a few older locals are still snake_case (`flag_root`, `vp_size`) — don't do a drive-by rename pass. There is no linter, so nothing will complain.
- Don't rename an existing `@export` var (`level`, `unlock_level`, `return_scene`) without updating every `.tscn` that sets it — a stale property name in a scene is dropped silently.
- Comment non-obvious engine usage; the project explicitly asks for it.

## Gotchas
- **Walls are procedural:** `levelCommon.gd` `_ready()` builds four `StaticBody2D` edge walls from `get_viewport_rect().size` and re-sizes them on the viewport's `size_changed` signal. It is the root script of `lvl1.tscn`/`lvl2.tscn`; walls exist only at runtime. `levelCommon.gd` also handles the `restart` action.
- **Stretch config:** `canvas_items` / `keep` (`project.godot`) keeps the viewport at the 1152×648 design rectangle (the blue outline in the 2D editor) on every screen and letterboxes the leftover space, so authored level coordinates match what you see in game. Don't switch to `expand`: on screens narrower than 16:9 (e.g. 4:3 tablets) it grows the viewport vertically, dropping the floor wall far below the blocks and making the level look taller. Walls (`levelCommon.gd`) and on-screen controls (`TouchscreenButton.gd`, `TouchscreenJoystick.gd`) read `get_viewport_rect().size`, which is constant under `keep` (it changes with the window under `expand`).
- **Player scene layout:** `player.tscn` root is a `Node2D` wrapper; the `CharacterBody2D` with `player.gd` is the child named `player`. HUD/controls are siblings and must reference it as `../player` (as `jetpackUsesDisplay.gd` does), never `$player`.
- **`VirtualJoystick` is an engine class (Godot 4.7), not project code:** `TouchscreenJoystick.gd` extends it without a `class_name`, so there is no implementation to find in the repo. Its `action_*` properties default to `ui_left`/`ui_right`, which is why `player.gd` sums `left`/`right` **and** `ui_left`/`ui_right`; remapping the joystick means changing both. It hides itself when `DisplayServer.is_touchscreen_available()` is false, so it never shows in desktop runs.
- **Physics callbacks:** scene changes triggered from physics signals must be deferred; `end_flag.gd` uses `get_tree().call_deferred("change_scene_to_file", ...)`.
- **Input map:** don't hand-edit `[input]` in `project.godot` (use the editor). `R` = `jetpack` and `Ctrl+R` = `restart` are deliberately overlapping.
- **UID references:** scenes/config point at resources by `uid://`, not path — `run/main_scene` contains no `menu.tscn` string, so grepping filenames finds nothing. Every `.gd`/asset has a committed `.uid`/`.import` sidecar; never hand-edit UIDs, let the editor regenerate them.
- **Non-default engine settings:** `rendering_device/driver.windows="d3d12"`, `physics/3d/physics_engine="Jolt Physics"` and `textures/canvas_textures/default_texture_filter=0` (nearest) are intentional — don't "fix" them.
- **Controller buttons:** Nintendo names/mappings unless the user asks otherwise.

## CI (`.github/workflows/build.yml`)
- Manual only (`workflow_dispatch`; `godot_version` must be a bare version like `4.7.2`). A `workflow_dispatch` workflow only appears in Actions / for `gh workflow run` once the file is on the default branch.
- One matrix entry per platform, and presets are referenced **by name** from `export_presets.cfg` — renaming `Windows Desktop` or `iOS XCode project` breaks CI.
- Windows: `Windows Desktop` preset (embedded PCK asserted to have no external `.pck`) cross-compiled on `ubuntu-latest`; Godot ≥ 4.5 patches `.exe` resources natively, so no wine/rcedit is needed.
- iOS (CI): `iOS XCode project` preset (`export_project_only`), then `xcodebuild archive` with signing disabled and repackaged as an unsigned `Payload/<App>.app` → `.ipa` for sideloading. This is different from the local `just ios` PCK+template flow.
- The iOS matrix `output` basename becomes the Xcode target / `PRODUCT_NAME` / `EXECUTABLE_NAME`, and Godot writes the `.xcodeproj`, `.pck` and `.xcframework`s into its **parent** directory (`build/`); keep `build/Robo Jumper`.
- Godot editor + templates are cached at `$RUNNER_TEMP/godot` (key `godot-<os>-<version>-v1`); build outputs land in `build/` and `dist/` (gitignored).
- `build-ios/` is a gitignored local clone of a third-party iOS build tool with its own nested repos — not part of this project, and CI does not use it.

## Structure
- `project.godot` — engine config, input map, `GlobalState` autoload, `run/main_scene`.
- `globalState.gd` — `GlobalState`: `UnlockedLevels`, `Coins`, save/load.
- `menu.tscn` / `menu.gd` — main menu; per-level button pieces are `levelSelectButton.tscn`, `levelSelectButton.gd`, `selectLevel.gd`, `levelSelectLabel.gd`.
- `lvl1.tscn`, `lvl2.tscn` — levels: root (`levelCommon.gd`) + `player.tscn` + `block.tscn` instances + `end flag.tscn`.
- `player.tscn` / `player.gd` — player wrapper scene and `CharacterBody2D` controller (movement, jump, jetpack with 3 uses).
- `block.tscn` — static block (sprite + collision).
- `end flag.tscn` / `endFlagRoot.gd` / `end_flag.gd` — level-end `Area2D`: unlocks the next level, saves, returns to `menu.tscn`.
- `TouchscreenJoystick.gd` / `TouchscreenButton.gd` / `jetpackUsesDisplay.gd` — on-screen touch controls/HUD, part of `player.tscn`.
