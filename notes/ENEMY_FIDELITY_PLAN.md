# ENEMY_FIDELITY_PLAN — full-roster GM-vs-port behavior audit (2026-07-07, session 22)

**✅ STATUS (2026-07-08, session 22): ALL 6 WAVES EXECUTED.**
- **W1 SHIPPED**: extract_enemies.py resolves hp/xp/pal through dl_HP/dl_XP +
  prop2 rows (block-boundary + mod_Ra_HP gate handled) → enemies.json regenerated
  (72 stat diffs + per-ver `ver_stats` overlaid in main.gd); hardcoded defs fixed
  (IrKn/Moblin/Geru/Moa_A/Giru/Bot per-ver rows); Wosu speed 16; `bullet1`/
  `bullet1v2`/`mace1` projectile kinds; Balshot/Mau/Aneru-v3/FieryMoa fire the
  GM shots. Probe pins re-derived from GML (probe_services ×10, probe_player
  fencer-hp, probe_enemy_ai Mau kind).
- **W2 SHIPPED**: Stallakk = EnemyGround.Kind.STALLAKK floor pacer
  (Stallakk_update FSM, init1 literals, arm blade, Top/Bottom layer draw, ai tag
  "stallakk"); Myu = EnemyBot.set_myu() Bot-wander (BLU 3/3 + palace overrides);
  probe block `_enemy_fidelity_w2_checks`.
- **W3 SHIPPED**: Moblin + Geru real duel FSMs in enemy_walker `_brain_duel`
  (draw→stab ladders, spear/Mace1 throws, stance odds vs dHeld, GM pacing/mirror
  movement, shield-parry `_duel_blade`, Geru press-reactive shield); RockGeru
  identity DEFERRED (see DEFERRED.md).
- **W4 SHIPPED**: Bot walk FSM (pulse walking, Bit stagger wave, Nyb fast, v3
  close-jump) — done in W2; Bagin death-respawn (die_start re-spawn submerged)
  + bubble ver==2 gate; Girubokku front shield + lvl-2-sword pierce; Balshot
  sword-killable (hp1/xp20, footprint cleared); Mago teleport view-centred;
  Ra ver2/3 HSPD/SPAWN_YOFF.
- **W5**: Eyenocc + SmasherTrap01 object builds (delegated build; see
  TEAM_D ledger "Wave 5 build notes").
- **W6 SHIPPED**: reference-doc corrections banner, DEFERRED entries (RockGeru,
  per-area overrides, attack_level, mod defaults, refuted items), dead Myu path
  removed from enemy_walker.
Verification: suite green after every wave (probe_enemy_ai / services / palace /
overworld / ui / load_all / player) + soaks MazIs_235 (Stallakk), DthMt_019
(Myu), DthMt_002 (Moblin), EastA_002, TownA_000.

Goal: every field enemy behaves exactly as the GameMaker original. Method:
4 parallel Opus research agents, one per family group, each auditing the
official GML (`ZALiA-src\scripts\`) against the port
(`godot\scripts\enemy_*.gd` + `godot\data\enemies.json`), all claims cited
`file:line`. Leader (this session) spot-verified the load-bearing claims.

**Detail ledgers (the evidence — read the relevant one before coding a wave):**
- `notes/enemy_fidelity/TEAM_A_walkers_hoppers.md` — 14 walkers/crawlers/hoppers
- `notes/enemy_fidelity/TEAM_B_flyers.md` — 14 flyers/floaters
- `notes/enemy_fidelity/TEAM_C_fencers_casters.md` — 12 fencers + casters
- `notes/enemy_fidelity/TEAM_D_turrets_spawners.md` — 11 emplacements/streamed + spawner mechanic + Eyenocc/SmasherTrap specs

Bosses are NOT in scope here — they have their own task of record
(`notes/BOSS_CHAIN_PLAN.md` §4-8, task #63; Phases 1-3 shipped, 4 partial).
One addendum belongs there, not here: per-boss *attack-pattern* audits
(the `<Boss>_update` GML vs `boss_*.gd`) are not yet covered by any phase.

---

## §1 Leader verification notes (adjudications)

Spot-checked before adopting; these rulings override the ledgers where they
conflict.

1. **CONFIRMED — systemic HP/XP under-set.** The GM prop2 hp/xp columns are
   INDICES into `dl_HP`/`dl_XP` (`GO_set_prop_values.gml:41-45`;
   `init_data_hp.gml` table). Verified concretely: Aneru prop2 hp `$08`
   (`GameObjectData_Create.gml:2183`) → `dl_HP[$08] = 12`, but
   `enemies.json` says 3. Teams A and B found this independently across
   ~15 enemies. The `z2_enemy_reference.md` HP/XP columns (and the json
   rows built from them) are wrong wherever they disagree with the index
   chain.
2. **CONFIRMED — reference doc's GObjData line cites are stale.** Aneru is
   at `GameObjectData_Create.gml:2180`, not the doc's 966 (966 is
   `Challenge_SpellSequenceA`). Do not trust the doc's line numbers; grep
   `ZALiA-src\scripts\GameObjectData_Create.gml` fresh.
3. **CONFIRMED — Stallakk wrong-brained.** json tag `ai:"stalfos"` →
   `main.gd:1803` → `EnemyJumper.Kind.STALFOS` (hopping, chain-hung).
   GM `Stallakk_update` is a floor pacer with a sword-thrust FSM.
4. **REFUTED — Team D's Geldarm "128f bottom-pause is a port bug" claim.**
   The GM rise-gate is `if (scrunch_dir || !timer)` with
   `scrunch_dir = -2` — but GML 1.4 truthiness is **value > 0.5**, so −2
   is FALSE and GM waits for `timer==0` exactly like the port
   (`Geldarm_update.gml:11-14` sets `timer = $80` at full scrunch;
   `enemy_emplace.gd:424`). **The port is already GM-correct — do not
   "fix" it.** (Classic GML truthiness trap; recorded here so nobody
   re-opens it.)
5. **ADOPTED — Team B's reference-doc corrections:** Moa_A/Moa_B are
   swapped in the doc (port dispatch is correct); Bot does NOT split;
   Bubble (BubbA) is NOT sword-immune (`SWDa`, killable — port correct;
   the dead `sword_immune=true` def in `enemy_float.gd` is unreachable).

## §2 Verdict roll-up (51 field enemies)

**MATCH (19)** — leave alone: Octorok (all variants), Gellzem, Grunt, Bago,
Moby, spawner emitters, Boggnipp, Goriya, Daira, Doomknocker, Fokkeru,
Fokka, Iron Knuckle (2 config UNVERIFIEDs), Deeler, Bubble, Blooby,
Blaze, Tyell (unverified init constants), BoBo, plus Geldarm after §1.4.

**Stat/data-only MISMATCH (many)** — Wave 1 fixes.

**Behavior MISMATCH / NOT PORTED:**
| Enemy | Problem | Ledger |
|---|---|---|
| Moblin (MoblA) | generic walker stub — no melee, no shield, no ver/throw FSM | C |
| Geru (GeruA/B) | generic stub — no duel brain, no parry, blue Mace1 missing | C |
| Stallakk | wrong AI family (hopper vs GM floor pacer) | A |
| Myu | wrong AI (GERU approach vs GM Bot-style wander) + missing per-palace overrides | A |
| Girubokku | missing front ShieldHB + lvl-2-sword pierce + 1/32 eye-open freeze | A |
| Bot | ground walk/idle FSM (ABL_WALK, Bit RUN alternation) unported — only hops | B |
| Bagin | death-respawn (re-emerge from water, `Bagin_update_1`) unported; bubble gated on wrong condition | B |
| Balshot | not sword-killable (GM is); fires bullet2 not Bullet1v1; drops `_Projectile*` extras | D |
| Mau | fires bullet2 not Bullet1v2 | D |
| Mago | teleport biased ~112px left of GM's view-anchored roll | C |
| Ache | non-hostile dive vspd 64 vs GM $20=32; attack-trigger diff | B |
| Ra | ver2/3 hspd + SPAWN_YOFF constants wrong | B |
| Aneru | v3 fires rock2, GM fires Fireball1 | A |
| Wosu | speed 24 vs GM $10=16 | A |
| shield-parry | GM fencer melee runs `GOB_sword_collision_2a` (PC shield parries the stab); port generic stabs are unblockable | C |
| Eyenocc | NOT PORTED (SpawnMarker) — build spec in ledger D | D |
| SmasherTrap01 | NOT PORTED — build spec in ledger D | D |

**UNVERIFIED tail** (confirm before/while coding): mod-flag defaults
(Wizzrobe `mod_Wizard_TELEPORT_AREA` case 0 vs 1; IrKn AggroAI/ShieldAI
hardcodes), Tyell/BoBo/Stallakk `_init` constants the agents flagged as
unread, Magnot trigger box + SWDc clank, Moa momentum/band, Boon
view-bound proxy + Aruroda movement gap (already DEFERRED), Atta bob
phase, Zora deferred pair.

## §3 Fix waves (dependency-ordered; each = plan-gate → code → suite green → soak → playtest)

**Wave 1 — data extraction + one-liners (no AI logic).**
New `scripts/extract_enemy_stats.py`: resolve every enemy's prop2 row
through `dl_HP`/`dl_XP` (and capture `_init2` HP_IDX/per-area overrides as
structured variants, not baked scalars) → regenerate `enemies.json`
hp/xp/pal; diff-gate. Known deltas: Ra 2→56, FieryMoa 16/50, Snaraa 24,
Boon xp 50, Moa 8, Aneru 12, Leever 16, Tektite 24, Stallakk 10,
Girubokku 16, Lowder 4, Megmat 4, Myu 3, StalA 8. Palettes: Atta→RED,
Guma→RED, Mago→ORG, Wizzrobe→RED, Myu→BLU, Wosu→ORG, Girubokku→RED.
Wosu speed→16. Projectiles: add a `bullet1` kind, then Aneru v3→Fireball1,
Balshot→Bullet1v1, Mau→Bullet1v2, FieryMoa→Flame1 (verify).
Probe: pin a sample of resolved hp/xp literals from the GML chain.

**Wave 2 — wrong-brain rewires.** Stallakk → new floor-pacer mode (port
`Stallakk_update` FSM verbatim); Myu → Bot-style wander + per-palace
override variants. Both need their `_init2` read first (UNVERIFIED tail).

**Wave 3 — fencer core completion.** Real duel FSMs for Moblin and Geru
(the IrKn/Fokka brains already have the machinery); Geru-blue Mace1;
shield-parry (`GOB_sword_collision_2a` semantics) for all generic fencer
melee — this piece touches the shared combat path, so it gates behind its
own mini plan-doc + probe.

**Wave 4 — missing mechanics.** Bot walk FSM; Bagin death-respawn +
bubble ver-gate; Girubokku shield/eye; Balshot killable + extras; Mago
teleport centering; Ache dive 32; Ra ver constants.

**Wave 5 — new objects.** Eyenocc (waypoint eye-mover) and SmasherTrap01
(IDLE→DELAY→TELL→ATTACK crusher) from ledger D's build-ready specs; spawn
data already extracts byte-exact (`DEFERRED.md`).

**Wave 6 — UNVERIFIED tail + doc hygiene.** Adjudicate the §2 tail;
correct `z2_enemy_reference.md` (Moa swap, Bot split, Bubble immunity,
stale line cites, HP/XP columns) or mark it superseded by the ledgers;
remove the dead BubbA def in `enemy_float.gd`.

## §4 Verification spec

- probe_enemy_ai grows a per-wave block; expected literals derived from
  GML, never from port output (cite the GML line next to each literal).
  Wave 1: stat-resolution pins. Wave 2/3: FSM state-ladder + timer pins
  (e.g. Stallakk IDLE1/IDLE2/ATTACK cadence; Moblin throw timing from its
  DRW→ATK FSM, not `counter&127`). Wave 4+: per-mechanic pins.
- Pre-existing probe defect: probe_enemy_ai's SCRIPT ERROR (~line 1484)
  silently skips Area VIII — fix opportunistically during Wave 1.
- Soaks per wave in rooms that field the touched enemies; end each wave
  with a user eyeball list.

## §5 Reference-doc corrections (for z2_enemy_reference.md)

Moa_A=flying eye / Moa_B=FieryMoa (doc has them swapped); Bot does not
split; Bubble is killable (SWDa); GObjData line numbers stale throughout;
HP/XP columns are unresolved indices for ~15 enemies (see Wave 1 deltas).
