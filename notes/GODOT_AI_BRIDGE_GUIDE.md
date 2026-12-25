# godot-ai bridge — capability guide & use-lanes (research 2026-07-19)

Synthesized from a 3-agent source-level research pass (plugin
`godot/addons/godot_ai/` v3.0.3 + the Python MCP server package in the uv
cache). This is the cross-session reference for what the bridge can do
beyond the digest slice we already use (screenshots / game_eval / input_key
/ run-stop / logs). Everything below is source-cited by the agents; the
"lanes" section was verified against THIS project's code, not assumed.

## 1. The parts of the surface we never knew about

- **`resource_manage`** — a whole rollup absent from the server's own
  self-description: `search/load/assign/get_info/create` for any Resource,
  plus `curve_set_points`, `environment_create` (5 sky presets),
  `physics_shape_autofit` (fit a collision shape to a sprite/mesh),
  `gradient_texture_create`, `noise_texture_create` (simplex etc.).
- **`ui_manage(op="draw_recipe")`** — declarative custom drawing onto a
  Control (`line|rect|arc|circle|polyline|polygon|string`), plus
  `build_layout` = one-shot atomic nested Control-tree builder with
  `theme_override_*` support.
- **`api_manage(op="get_class")`** — a live ClassDB browser through the
  connected editor (properties/methods/signals/enums/constants/inheritors,
  paginated). Beats guessing property names.
- **A bespoke test framework**: `test_run`/`test_manage` discovers
  `res://tests/test_*.gd` scripts subclassing `McpTestSuite`; captures
  script errors per-test via a custom Logger, fails 0-assertion passes,
  auto-cleans leaked `_McpTest*` nodes. **NOT compatible with our
  `probe_*.gd` SceneTree-runner suite** — see §4 rejections.
- **17 `godot://` resource URIs** (sessions, editor/state, scene/current,
  scene/hierarchy, node/{path}/properties|children|groups,
  class/{name}, script/{path}, project/info|settings, materials,
  input_map, performance, test/results, logs/recent, selection/current).
- **`client_manage`** — installs/removes this server's config entry in 21
  other AI-tool config files (a bundled client installer).
- **Preset catalogs**: material `metal/glass/emissive/unlit/matte/ceramic`;
  particle `fire/smoke/spark_burst/magic_swirl/rain/explosion/lightning`
  (additive blend on the glow ones); camera `topdown_2d/platformer_2d/
  cinematic_3d/action_3d`; animation `fade/slide/shake/pulse`;
  environment `default/clear/sunset/night/fog`.
- **`--exclude-domains`** server flag (fit hard tool-count caps) and
  **`--allow-host`** (LAN HTTP/SSE; the editor WS bridge stays
  loopback-only regardless).

## 2. Hard limits & gotchas (source-verified)

| Limit | Value | Consequence |
|---|---|---|
| game_eval wall clock (game side) | **8 s** | only catches hung `await`; a CPU-bound tight loop blocks the guard too |
| eval timeout ladder | 8s game < 10s editor < 15s dispatcher | must never invert; only the 8s layer names the cause |
| eval result size | **6 MiB** | `EVAL_RESULT_TOO_LARGE` (Godot's debugger TCP drops >~8 MiB silently) |
| editor↔server WS message | 4 MiB | caps screenshot base64 |
| screenshot timeout | 30 s | |
| batch_execute | **500 sub-commands**, synchronous, stops at first error, LIFO rollback when `undo=true` | freezes the editor for the batch duration |
| **batch_execute CANNOT batch game-process ops** | game_eval / game_manage / screenshot(source=game) are deferred-reply; the batch dispatcher never polls deferred replies | atomic eval+screenshot sequences are impossible via batch — keep single-eval-does-everything patterns (the 40r lesson stands) |
| readiness gating | `importing` = retry; `playing` = must `project_manage(op="stop")` first | a stale cache self-heals via a 2s probe before rejecting |
| `script_patch` | raw file edit — **not** Ctrl+Z-undoable | unlike scene mutations |
| game logs | require Godot 4.5+; boot-time parse errors are NEVER in the game buffer | read `source="editor"` for those |
| version floor | Godot 4.5+ (4.7 recommended) | drops into the 4.6 clone projects unmodified |
| never-resuming eval | orphans one detached Node per occurrence (documented accepted leak) | |

## 3. New lanes for THIS project (ranked; verified against our code)

1. **Editor-side art sweep, game never launched** — loop
   `scene_open(path)` → `editor_screenshot(source="viewport_2d")` per
   scene. Removes the boot-per-room cost that dominates art digests.
   Caveats: `viewport_2d` has NO framing params (captures the editor's
   current pan/zoom — set a fit zoom once per session); do the loop as
   separate call pairs, NOT batch_execute (scene_open settles deferred).
2. **`game_manage get_node_info` / `get_scene_tree` for runtime reads** —
   structured JSON property dumps with zero GDScript; avoids the eval
   failure modes (TAB indent, no-await, error → debugger break).
3. **`input_gamepad` to exercise the gamepad lanes** — the ONLY untested
   input path: `force_held` never overrides `_gp_down()` polling
   (game_input.gd), so GP_DEFAULTS, the pause/magic gamepad channels, and
   the EDIT CONTROLS remap page have never been live-verified.
   `input_gamepad` feeds `Input.parse_input_event()` which IS what
   `is_joy_button_pressed()` reads — it will reach our polling code.
4. **`scene_get_hierarchy` snapshots as structural regression fixtures**
   — per-scene node-tree JSON diffed against checked-in baselines; catches
   accidental editor-drag/reparent dirt before probes or eyeballs.
5. **Perf sampling during soaks via `game_eval` +
   `Performance.get_monitor()`** (node count, draw calls, physics
   objects) — leak sniffing. ⚠ `editor_manage monitors_get` reads the
   EDITOR process, not the game — wrong tool for this.
6. **`signal_manage(op="list")` wiring audits** — editor-scene-scoped
   `get_signal_connection_list()`; verify architecture-contract signal
   wiring after refactors without booting.
7. **`node_get_properties` on scene-authored markers** vs extracted GM
   data — art-layer geometry only (spawns/stats are runtime JSON, not in
   .tscn; the probes own those).
8. **`logs_read(source="editor", since_cursor=...)`** alongside sessions —
   catches editor-side push_warning/deprecation drift the game buffer
   never sees.
9. **`logs_read(source="game", since_run_id=...)` as the defect-triage
   opener** — run-scoped log slices per repro (formalizes what 40j needed).
10. **`get_ui_elements` for the two real Controls** — hud.gd +
    dialogue_box.gd only (everything else is custom-drawn Node2D);
    assert dialogue TEXT programmatically instead of reading pixels.
11. **`batch_execute` for editor-only read chains** — pure round-trip
    reduction on multi-scene audits (lanes 4/6/7). Never for game ops.

### Rejected (so nobody re-proposes them)

- `input_action` / `input_state` / `input_map_manage` — **dead here**:
  project.godot has NO `[input]` section; game_input.gd polls raw
  keys/joy buttons, never InputMap actions.
- `test_run` for the probe suite — incompatible framework
  (`McpTestSuite` vs our SceneTree `probe_*.gd`); wrapping would fork the
  test surface against the CLAUDE.md headless contract.
- `monitors_get` for game perf — wrong process (see lane 5).
- batch_execute for eval+screenshot atomicity — impossible (deferred ops).
- `camera_manage`/`theme_manage` — no surface here (2D, custom-drawn UI,
  no Theme resources doing work).

## 4. Other projects (from the authoring-side pass)

- **godot_game_window_system**: the bridge is ALREADY INSTALLED + enabled
  (addon v3.0.2, `_mcp_game_helper` autoload live) — unused. Highest-value
  first move anywhere: a scripted screenshot sweep of all 5 UiTheme skins
  × every menu screen (the playtest pre-screen its HANDOFF banners wait
  on), plus `game_eval` assertions over the 8 font channels + 14-channel
  UiSfx map, and `input_map_manage(list_actions)` for the controller-first
  binding audit (reads project.godot's [input] directly — catches
  runtime-registered-but-never-persisted actions). Could also surgically
  fix the known demo.tscn stray-Vignette dirt via node_set_property.
- **zelda2clone** (next-best fresh install): phase-13 verification =
  exactly the input-injection film-strip lane; it HAS real InputMap
  actions so `input_action` works there; `tilemap_manage(get_used_cells)`
  sanity over the rip-derived tile data.
- **megamanclone** (4.6 — addon compatible): repeatable boss-pattern film
  strips (the boss framework recurs ~7 more times), `camera_manage
  platformer_2d` preset for room transitions, `ui_manage build_layout`
  to scaffold the stage-select grid (the next unbuilt phase),
  particle presets (spark_burst/explosion) for weapon FX.
- **godot_zscript** (no code yet): `game_eval` + `get_node_info` could BE
  the DSL's runtime validation harness (parse actor → eval spawn → assert
  node state) without building a bespoke test rig.

## 5. Retro-explanations of things we hit in session 40r

- The eval that "parked the game at a debugger break": by design — eval
  runtime errors are attributed per-call and the break never self-resumes
  (`project_manage stop` is the documented recovery).
- The walker-churn atomicity fix (one big eval doing find+act+shoot) is
  the CORRECT pattern — batch_execute could never have replaced it.
- `editor_screenshot` returning 480×270: the WS 4 MiB cap + max_resolution
  default (640) — full-res evidence stays the in-game `save_png` lane.
