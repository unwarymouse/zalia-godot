# ZALiA → Godot port

GM Studio 1.4 fan-game (decompiled in `extracted/`) being reverse-engineered
into a clean Godot 4.7 project (`godot/`). Gameplay must stay behavior-exact;
the probe suite is the contract.

Read these before working:

- **[GM_PORTING_PLAYBOOK.md](GM_PORTING_PLAYBOOK.md)** — how to read the GML
  and implement it here without repeating solved mistakes. Start here.
- **[ARCHITECTURE.md](ARCHITECTURE.md)** — the system map: GM systems (Part I),
  current-port state (Part II), target design + migration progress (Part III),
  open gaps (Part IV).
- **[GM_ARCHITECTURE.md](GM_ARCHITECTURE.md)** — collision/hitbox/attack
  mechanics reference (coordinate model, CS tables, sword pipeline, bosses).
- **[docs/gm/README.md](docs/gm/README.md)** — deep GM engineering docs
  (18-area index: boot/frame spine, globals/constants, saves, player FSM
  material, AI, data formats, rendering/audio/UI).
- **[DEFERRED.md](DEFERRED.md)** — conscious gaps and out-of-scope decisions.
  (Quest 2 SHIPPED task #198; the randomizer is being ported under tasks
  #200-201 — both unparked by user decision 2026-07-17. R5 structural
  randomizers keep their own gate.)

Hard rules:

- The 4.4 signed-byte math (`core/fixed_math.gd`) is the gameplay — never
  float-ify it. Port GM constants verbatim.
- Never guess at GM behavior: read the script in `extracted/code/`, or say
  which file is needed.
- Run the probes after every change: `godot --headless --path godot -s
  tests/probe_<name>.gd` (services, player, enemy_ai, palace, overworld,
  load_all, ui). Autoload identifiers do not compile under `-s` — services are
  reached via the `Svc` locator; probes call `ServiceBoot.install(get_root())`.
- Godot binary: `Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe`. Run
  `--headless --import` after adding any `class_name` file. Kill stray Godot
  processes after batches (they wedge).
- No display in this environment: end each batch by telling the user what to
  verify visually in-game.
