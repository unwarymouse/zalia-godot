# EXTRACTOR LOOP UNROLLER — plan of record (session 21, 2026-07-07)

> ## ✅ STATUS: SHIPPED same session — diff-gate exact, suite green
> - Implemented in `scripts/extract_spawns.py`: indexed line walk + loop stack
>   (`repeat`/`for`/`while`, brace-depth close detection, cap 64,
>   unresolvable-cond → false + WARN), `+=` accumulation (string via ev_str /
>   int via ev; CLEAR-never-stale), standalone `++`/`--` statements, `ev`
>   operators `&` + `div`, `max()`/`min()` folding, `ev_cond` comparisons,
>   2-arg `hex_str(v, w)` (`gm_hex_str_w`).
> - **Diff-gate: spawn-count changes in EXACTLY the 8 planned rooms (+78,
>   3699→3777; skipped 4→2; unresolved extras 40→18).** Boon xs = rm_w div 4 ×
>   {3,2,1}; Bot column 96..960 step 96; SpikeTrapD SubStates alternate
>   2,1,2,1,2,1 (GM left-to-right `_i++`); Smasher `_Trigger_Position010001C0`
>   / `_Delay0080→00F8` (the max() ramp) / `_Trap_Data` waypoints hand-checked
>   byte-exact vs the GML.
> - **BONUS healing beyond the plan (all traced to authored `+=` lines the old
>   pass dropped):** 13 tiles' stale positions fixed (5 MazIs_068 torches
>   stacked at x=132 → spread 212–884; PalcG_031/035 + EastA_022 Tyell columns;
>   PalcC_020 Myu/Kakusu y; TownA_129/130 LoDoA/NPC_0 +16) and 9 rooms' exits
>   (7 town street doors' `clm3 += 4` landing +4 cols — a real town-fidelity
>   fix; `_WestA_11/_FE` cave exit rects). Each verified against its GML line.
> - Census corrections vs the old DEFERRED note: Eyenocc needed only `+=`;
>   IntermittentPlatformSequence was never blocked. NEW finding: `data_Platform`
>   (PlatformRaft ×14) has no extractor handler → DEFERRED.
> - Suite 7/7 green + load_all; soaks on MazIs_224 / EastA_102 / MazIs_154.


The last big "extractor evaluator v2" item (TOWN_FIDELITY_PLAN §4.5): the
line-interpreter in `scripts/extract_spawns.py` reads loop bodies ONCE and skips
`+=` accumulation entirely, so loop-built spawn columns and `+=`-built data
strings come out undercounted / empty. This plan = the full census, the grammar
design, the expected diff, and the gates.

## 0. CENSUS — every loop + `+=` site in the rm_data_init inputs `[V]`

`grep` over all `gml_Script_rm_data_init_*.gml` (the only files extract_spawns
reads). **8 loops, 3 idioms; 3 non-loop `+=` chains.** No other rm-file loops.

| # | site | idiom | body spawns | today → after |
|---|---|---|---|---|
| L1 | MazIs_A_2.gml:697 | `for (_i = 0; _i < 12; _i++)` | 2× SmasherTrap01 (227 v1) per iter | 2 → **24** |
| L2 | MazIs_A_2.gml:762 | same | 2× SmasherTrap01 (227 v2) per iter | 2 → **24** |
| L3 | MazIs_A.gml:589 | `repeat (10)` + `_i++` in x-arg | 1× Bot_A (52 v4) per iter | 1 → **10** |
| L4 | MazIs_A.gml:608 | `repeat (12)` | 1× Bot_A (52 v4) | 1 → **12** |
| L5 | MazIs_A_2.gml:993 | `repeat (6)` | 1× SpikeTrapD (209) w/ `_SubState" + hex_str(1 + (_i & 1))` | 1 → **6** |
| L6 | MazIs_A_2.gml:1029 | `repeat (4)` | 1× TorchA (219) | 1 → **4** |
| L7 | East_A.gml:1807 | `while (_a > 0)` + `_a--;`, bound by `_a=4; _dist1 = rm_w div _a; _a=_a-1` | 1× Boon01 (50) per iter | 0 (x unresolvable: `div`) → **3** |
| L8 | East_A.gml:1827 | same | 1× Boon01 | 0 → **3** |

Net **+78 spawns** (+44 SmasherTrap01, +20 Bot_A, +5 SpikeTrapD, +3 TorchA,
+6 Boon01) and `skipped` should drop 4 → 2 (L7/L8's two skips resolve).

Non-loop `+=` string chains (fixed by the same `+=` support, **no count change,
extras materialize**):
- **Eyenocc `_Sequence` ×3** — MazIs_A.gml:482, MazIs_A_2.gml:467, :898:
  `_val = object_get_name(Eyenocc) + "_Sequence"; _val += (hex_str(r)+hex_str(c)); …`
  → the 3 existing Eyenocc rows (MazIs_143/158/218) gain their real sequence
  extra. **The DEFERRED note "Eyenocc needs loop-unrolling" was imprecise — it
  only needs `+=`.**
- SmasherTrap `_Trap_Data` bodies (inside L1/L2) — same `+=` machinery.

**Also settled by census:** Challenge_IntermittentPlatformSequence (262) is
spawned via literal-arg `data_spawn_2a` (East_A:2672, West_A:653) — **already
extracted**, never needed the unroller. And a NEW finding out of scope here:
**`data_Platform(257 PlatformRaft, …)` has NO extractor handler** — 14 calls
(East_A ×4, MazIs_A_2 ×10) silently dropped game-wide → logged in DEFERRED.

## 1. GRAMMAR GAPS (exact, from the census bodies)

1. **`+=` / `--` statements** — `_data += (hex_str(x3, 4) + hex_str(_y, 4));`,
   `_delay += max(_val1, _val3 - (_val2 * _i));`, `_a--;`. The assignment regex
   only matches ` = `. Need: `LHS += RHS` (string→ev_str concat, int→ev add;
   unresolvable → CLEAR the sym, never leave stale — the Wave-1 discipline),
   and standalone `NAME--;` / `NAME++;`.
2. **2-arg `hex_str(v, w)`** — `hex_str(x3, 4)`, `hex_str(_delay, 4)`,
   `hex_str(256, 4)`. GM pads left with zeros to width w (clamped 1..8; len>w
   keeps the FIRST w after GM's index-clamp — unreachable for our data, mirror
   anyway). ev_str currently evs the whole `p[8:-1]` and dies on the comma.
3. **`&` and `div` operators in `ev`** — `_i & 1` (SpikeTrapD SubState),
   `rm_w div _a` (Boon01 spacing). GM `div` = integer division.
4. **`max()` / `min()` in `ev`** — `_delay += max(a, b)`. Handled in the
   innermost-paren reducer: when the paren is preceded by `max`/`min`, split
   args on commas, ev each, fold.
5. **comparison eval** for loop conditions — `_i < 12`, `_a > 0`
   (`<, >, <=, >=, ==, !=`; must not eat `<<`/`>>`).
6. **loop replay** — see §2.

## 2. DESIGN — index-based line walk + loop stack

Convert the per-file `for raw in open(...)` into `lines[]` + index `i` so the
interpreter can JUMP. Add a brace-depth counter (decompiled GML always puts
`{`/`}` on their own lines) and a loop stack of
`(body_start_i, depth_at_entry, kind, state)`:

- **`repeat (EXPR)`**: N = ev(EXPR) (all literal here). N<=0 → skip body
  (scan to the matching `}` at entry depth). Else push `remaining=N`; at the
  matching `}`: `remaining -= 1`; if >0 jump to body_start.
- **`for (INIT; COND; STEP)`**: run INIT through the normal assignment logic;
  if COND false → skip body. At the matching `}`: run STEP (`_i++` → ev's
  post-inc mutates syms), re-test COND, jump or pop.
- **`while (COND)`**: test at entry (false → skip body); at `}` re-test.
- **Safety rails**: iteration cap **64** per loop (bail + warn); COND
  unresolvable → treat FALSE + warn (degrades to ≤1 pass ≈ today's behavior);
  a `}` at non-loop depth = plain block close (the files are full of if/else
  braces — only a `}` returning to the recorded entry depth closes the loop).
- Loop bodies re-feed the SAME line dispatch, so `var _y = …` re-assignments,
  data_spawn rows, and dk_bind all work per-iteration unchanged. GM evaluates
  args left-to-right; `split_args` + sequential resolve already mirrors that
  (`_i++` in the x-arg bumps before the extras see `_i` — SubState alternates
  2,1,2,1,2,1 exactly like GM).

## 3. EXPECTED DIFF (the gate)

- `spawns.json` tile-level ADDS confined to the 8 loop rooms (+78 rows,
  §0 table). NO removals anywhere. NO exit changes.
- Extras-only changes allowed and expected: Eyenocc ×3 gain `_Sequence…`;
  SmasherTrap01 rows' `_Trigger_Position`/`_Delay`/`_Trap_Data` fill in
  (today: null/null/empty); SpikeTrapD gains `_SubState0X`; any other 2-arg
  `hex_str` extras game-wide materialize (each reviewed in the diff).
- Extractor stats: spawns 3699 → **3777**; `skipped` 4 → 2; `unresolved
  extras` < 40.
- Then: full 7-probe suite + load_all (data-shape change).

## 4. CONSUMERS (who benefits / who falls to markers)

- **Bot_A, TorchA, Boon01, SpikeTrapD** — dispatchers exist → the new rows are
  live behavior immediately (Bot columns, torch row, Boon flock, spike wall).
  spike_trap_d.gd prefix-scans extras → new `_SubState` entries are ignored
  safely today (SubState phase offset = a future nicety, noted in DEFERRED).
- **SmasherTrap01, Eyenocc** — no dedicated dispatcher yet (their object ports
  stay DEFERRED); their rows land as SpawnMarkers as today, but now with
  CORRECT count + data — the ports are unblocked.

## 5. OUT OF SCOPE (documented, not done here)

- `data_Platform` handler (14 dropped PlatformRaft rows) — new DEFERRED entry;
  same evaluator-v2 family, different slice (unhandled creator, not eval).
- SmasherTrap01 / Eyenocc object ports (own GML research items).
- `hex_str` even-pad datakey fix (separate deferred item, high blast radius).
- Loops in non-rm_data files (none feed extract_spawns).
