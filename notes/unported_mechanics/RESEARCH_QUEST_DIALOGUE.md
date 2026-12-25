# RESEARCH — Stateful dialogue page selection (`update_Dialogue_1a` A/B/C/D pick)

Research-only ground truth for the quest-acknowledgment mechanic: how a quest giver
picks a *different* dialogue page once you have made progress. **No code touched.**
GML citations are `ZALiA-src/scripts/<file>.gml:line` for the short scripts and
`extracted/code/gml_Script_init_data_dialogue.gml:line` for the dialogue registry
(that is the file `extract_dialogue.py` parses; its line numbers are stable). Obj/ver
ids per `NPC_init2.gml:1-52` header comments.

## TL;DR

- **The page DATA is already fully present in `godot/data/dialogue.json`.** Every
  stateful entry (NPC_5 quest givers `05_00_`–`05_06_`/`05_40_`, wizards `07_*`,
  masters `06_00_`/`06_01_`, riverman `09_01_`, error `09_02_`, fairy-friend `08_00_`,
  Ache/Bot/Talo/Anju/Bulblin `09_04_/05_/0B_/0C_/41_`, restore-house `04_*`) has its
  B/C/D/E pages. **Missing-page count = 0.** The extractor already handles literal,
  `_dlg` variable, and `ds_map_find_value` copy forms.
- **The gap is 100% in the PORT SELECTOR, not the data.** `npc.gd talk()` only ships a
  stateful pick for **wizards (NPC_7 → page D)** and **masters (NPC_6 → page B)**. Every
  other class always shows **page A**, so the five wise-house quest givers never
  acknowledge (`YOU SAVED THE TROPHY`, `OH! YOU FOUND MY MIRROR`, `THE WATER OF LIFE!`,
  etc. are unreachable), and the Riverman always says `ONLY TOWN FOLK MAY CROSS`.
- The wise-house acknowledgments need **only `Player.items`** — the *same* bits the
  port's `npc.gd:505-519 _quest_complete()` already reads for the door gate. That core
  is **S**. The `dm_quests`/`talked_to_count` chains (Error, Ache, Bot, BOOK sequence,
  Bulblin) need a new small persistence map → **M** for the whole ladder.

## Size estimates (port effort)

| # | Slice | Size | Note |
|---|-------|------|------|
| 1 | NPC_5 wise-house acknowledgment (Mido/Ruto/Saria/Darunia + Nabooru) → page B on item/quest complete | **S** | reuse `_quest_complete()`; pages already in json; one `dialogue_ver` branch in `talk()` |
| 2 | NPC_9 v2 Riverman (`09_01_`) + NPC_8 fairy-friend (`08_00_`) → page B on `ITM_NOTE` / `ITM_FRY1` | **S** | pure item-bit check, pages present |
| 3 | NPC_9 v6 Error (`09_02_`) one-shot via `dm_quests[_ErrorFriend]` written by v7 | **S–M** | needs a `SaveGame.quests` string→bool map (new) |
| 4 | `talked_to_count`-gated NPCs: Ache v4 (`09_04_`), Bot v5 (`09_05_`), Bulblin-Ache vF (`09_41_`) | **M** | needs per-NPC `talked_to_count` (persist across re-talks; incremented in `NPC_activate_dialogue`) |
| 5 | BOOK sequence chain Malo→Anju→Talo (v A/B/C = `09_0A_/0B_/0C_`) | **M** | 3-key `dm_quests` state machine + item hand-off |
| 6 | NPC_0 Hylian book-translation flip (page B when BOOK read) + NPC_C spell-seq translate | **M** | font/`HylianText_read` axis — a separate mechanic, not quest state; listed for completeness |

**Whole ladder = M. Ship slices 1–2 first (S) — that is the visible "quest giver
acknowledges you" win, and it is a two-line change reusing existing state.**

---

## 1. How the page is chosen (the pipeline)

Every open runs `update_Dialogue()` state `SUB_STATE_DLG_0`:

```
ZALiA-src/scripts/update_Dialogue.gml
:182   dialogue_ver = "A";              // DEFAULT — always starts at A
:184   update_Dialogue_1a();            // the ladder MAY overwrite dialogue_ver
:188   var _DIALOGUE_DK = g.dialogue_source.dialogue_datakey + dialogue_ver;
:189   dialogue = val(dm_dialogue[?_DIALOGUE_DK], dialogue_DEF);
```

So the final registry key = **`dialogue_datakey` (per-spawn base, e.g. `05_01_`) +
`dialogue_ver` (the A/B/C/D/E suffix the ladder picks)**. The base is assigned at spawn:
`GameObject_create.gml:74-76` (`dk_spawn+_Dialogue_Datakey`) then overridden per class in
`NPC_init2.gml` (wizard `:358`, sign `:176`, cucco `:387`). GM shows **exactly ONE
context page per open** — never A→B→C paging. `update_Dialogue_1a()` is a single
`switch(object_index)` (`ZALiA-src/scripts/update_Dialogue_1a.gml:5`).

---

## 2. The full page-selection ladder

Per class: state read → resulting `dialogue_ver`, in `update_Dialogue_1a.gml` order.
"→ B" etc. means the ver is overwritten; anything not overwritten stays **A**.

### NPC_0 — signs / mirror / fountain / plaques (`update_Dialogue_1a.gml:9-33`)
| State read | ver | Notes |
|---|---|---|
| `ver==3` (Mirror) | (break, stays A) | `:10-14` reward writes are commented out |
| `ver==4` (Fountain) | (break, stays A) | `:17-24` writes commented out |
| `f.items&ITM_BOOK && HylianText_read && font==spr_Font_Hyrulian` | **B** (translated) | `:27-32` — NOT a quest; the "read the book" translation flip |

### NPC_4 — healer / magic / saver (`:41-53`)
| State read | ver |
|---|---|
| `g.gui_state==gui_state_DIALOGUE2` (inside restore house, i.e. serving) | **B** (`:44`) |
| else (greeting outside) | A |

### NPC_5 — **the town-spell QUEST givers** (`:61-76`)  ← primary target
```
if (quest_is_complete( val(g.dm_spawn[? dk_spawn + STR_Quest + STR_ID], STR_undefined) )) {
    if (!is_undefined(g.town_name)) f.dm_quests[? g.town_name + STR_Quest + STR_Complete] = true;
    dialogue_ver = "B";     // :74  acknowledgment
}
```
`quest_is_complete()` (`ZALiA-src/scripts/quest_is_complete.gml`) is an **item-bit / quest
switch**:
| QuestID | Complete when | ver A→B |
|---|---|---|
| `QuestID_Rauru_Spell` | always `true` (`:8-12`) | always **B** |
| `QuestID_Ruto_Spell` | `f.items & ITM_TRPH` (`:17-21`) | B on trophy |
| `QuestID_Saria_Spell` | `f.items & ITM_MIRR` (`:26-30`) | B on mirror |
| `QuestID_Mido_Spell` | `f.items & ITM_MEDI` (`:35-39`) | B on medicine/IO-flower |
| `QuestID_Darunia_Spell` | `f.items & ITM_CHLD` (`:55-59`) | B on child |
| `QuestID_Nabooru_Spell` | `f.dm_quests[?<town>_Quest_Complete]` (`:44-50`) | B when fountain quest flagged |
| `QuestID_NewKasuto_Container` | `cont_cnt_mp() >= CONT_MAX_MP-1` (`:100-108`) | B on 7 magic containers |
| `QuestID_Bulblin_Spell` | always `true` (`:82-86`) | always **B** |
| `QuestID_Saria_Bridge` | `f.items & ITM_NOTE` (`:91-95`) | (used by NPC_9 v2, below) |

**Side effect:** completing writes `f.dm_quests[?<town>_Quest_Complete]=true` (`:71`).

### NPC_6 — skill knight (`:84-97`)  ← already ported
| ver | State | ver A→B |
|---|---|---|
| 1 (downthrust) | `f.skills&SKILL_THD` | **B** if known; then `f.skills\|=SKILL_THD` |
| 2 (upthrust) | `f.skills&SKILL_THU` | **B** if known; then `f.skills\|=SKILL_THU` |

### NPC_7 — spell-giving wizard (`:105-151`)  ← already ported (D path)
Priority order:
1. `f.spells & give_spell` → **D** (revisit hint "BOULDER CIRCLE"), except `give_spell==SPL_SUMM` → **B** (`:108-112`)
2. else if `mod_AcquireSpellRequirement==1` **or** `get_stat_max(Magic) >= get_spell_cost(bit)` → **A** (learn now; `f.spells|=bit`) (`:113-123`)
3. else → **C** ("come back when ready") (`:124-127`)
4. cucco mod overlay → **E** / forced **A** (`:129-150`) — out of scope (cucco mod OFF)

`mod_AcquireSpellRequirement==1` is authored, so **C is unreachable** — the port's
comment (`npc.gd:596-599`) is correct.

### NPC_8 — restore-fairy's friend (`:159-161`)
| State | ver |
|---|---|
| `f.items & ITM_FRY1` (rescued the fairy) | **B** ("HERO FOR SAVING MY FRIEND") |
| else | A ("RESCUE THE FAIRY…") |

### NPC_9 — riverman / townfolk quest chains (`:170-267`) switch on `ver`
| ver | Who | State read | ver picked |
|---|---|---|---|
| `$2` | **Riverman** | `f.items & ITM_NOTE` → also writes `f.dm_quests[?BuildBridge_QUAL_DK+scene]=true` | **B** (`:174-180`) |
| `$4` | Nabooru Ache | `talked_to_count >= 4` | **B** (`:185-187`) |
| `$5` | Saria Bot | `talked_to_count >= 4` | **B** (`:191-193`) |
| `$6` | Error | `f.dm_quests[?_ErrorFriend]` | **B** (`:197-199`) |
| `$7` | Error's friend | (writes `f.dm_quests[?_ErrorFriend]=true`) | A only (`:203-205`) |
| `$8` | Scroblin | `f.dm_quests[?Scroblin_DATAKEY1]` | **B** (`:209-211`) |
| `$A` | Malo (BOOK 1) | (writes `f.dm_quests[?_Malo_State]=1`) | A only (`:215-217`) |
| `$B` | Anju (BOOK 2) | if `_Malo_State`: writes `_Talo_State=1` | **B** (`:221-229`) |
| `$C` | Talo (BOOK 3) | `switch(_Talo_State)` 0/1/2 | **A/B/C** (`:233-243`) |
| `$E` | Boulder hint | (write commented out) | A only (`:247-249`) |
| `$F` | Bulblin Ache | `talked_to_count>=4` →B; `>=7` →**C** + writes `Scroblin_Open_Path` | **B/C** (`:253-265`) |

### NPC_B minigame / NPC_D shop / Zelda / NPC_C (`:275-332`)
- **NPC_B** `:275-277`: ver taken straight from `g.dialogue_source.dialogue_ver` (host sets it per win/lose).
- **NPC_D** `:286-294`: ver from instance; if item-randomizer on and ver=="C" → **G** ("NOTHING LEFT"). Randomizer OUT.
- **Zelda** `:304-316`: ver1→A; ver2→instance `dialogue_ver`. Endgame, separate.
- **NPC_C** `:326-332`: BOOK/font translate → **B** else **A**. Font mechanic (like NPC_0), not quest.

---

## 3. The five wise-house quest givers + Nabooru / New-Kasuto specials

All are **NPC_5** (except the Bagu/Riverman note chain = NPC_9 v2). Spawn rows +
per-spawn `dialogue_datakey` + `QuestID`, from `ZALiA-src/scripts/rm_data_init_Town_A.gml`
(Bulblin from `rm_data_init_Town_B.gml`):

| Town giver | Spawn | dlg base | QuestID | complete-when | Page A (before) | Page B (after) |
|---|---|---|---|---|---|---|
| **Ruto trophy** | `Town_A.gml:272` | `05_01_` | `_Ruto_Spell` | `ITM_TRPH` 262144 | `GORIYA OF TANTARI STOLE OUR TROPHY.` | `YOU SAVED THE TROPHY> COME SEE MY UNCLE.` |
| **Saria mirror** | `Town_A.gml:395` | `05_02_` | `_Saria_Spell` | `ITM_MIRR` 131072 | `I LOST MY MIRROR…` | `OH! YOU FOUND MY MIRROR! FOLLOW ME.` |
| **Mido flower** | `Town_A.gml:491` | `05_03_` | `_Mido_Spell` | `ITM_MEDI` 524288 | `PLEASE. MY DAUGHTER IS SICK. HELP HER!` | `THE WATER OF LIFE! QUICK COME WITH ME.` |
| **Darunia child** | `Town_A.gml:754` | `05_05_` | `_Darunia_Spell` | `ITM_CHLD` 1048576 | `RESCUE THE KIDNAPPED CHILD…` | `YOU ARE A HERO FOR SAVING MY CHILD. COME` |
| **Nabooru water** | `Town_A.gml:672` | `05_04_` | `_Nabooru_Spell` | `dm_quests[Nabooru_Quest_Complete]` | `I AM THIRSTY.` | `YOU HAVE WATER. COME TO MY HOUSE.` |
| Rauru (free) | `Town_A.gml:147` | `05_00_` | `_Rauru_Spell` | always true | `TALK WITH MY FATHER…` | (B identical text) |
| New Kasuto | `Town_A.gml:887` | `05_06_` | `_NewKasuto_Container` | `cont_cnt_mp≥MAX-1` | `DO YOU HAVE THE 7 MAGIC CONTAINERS` | `YOU DESERVE MY HELP. FOLLOW ME.` |
| Bulblin (free) | `Town_B.gml:292` | `05_40_` | `_Bulblin_Spell` | always true | `YOU LEARN SPELL INSIDE. COME.` | (B = A copy) |
| **Bagu's note** (Riverman) | `Town_A.gml:1658/1685` | `09_01_` | `_Saria_Bridge` (NPC_9 v2) | `ITM_NOTE` 65536 | `ONLY TOWN FOLK MAY CROSS THIS RIVER!` | `YOU KNOW BAGU? THEN I CAN HELP YOU CROSS.` |

Item bits verified against `godot/data/items.json`: ItmC0=262144, ItmC1(note)=65536,
ItmC2=131072, ItmC3=524288, ItmC4=1048576 — **exactly** the constants the port's
`_quest_complete()` already hard-codes (`npc.gd:509-518`). Page texts from
`init_data_dialogue.gml:923-1016` (NPC_5) and `:1146-1150` (Riverman). Note the medicine
item's B text is mod-gated (`init_data_dialogue.gml:977-985`): with `mod_MedicinePlantItem`
default the page is `THE WATER OF LIFE!…`; the extractor keeps only the first `case`
branch → json has `THE WATER OF LIFE!…` (fine, that is the default build).

**Bagu himself** (NPC_9 v1, `09_00_`, `Town_A.gml`) is **not** a stateful picker — he only
ever shows page A (`BAGU IS MY NAME. SHOW MY NOTE…`) and spawns the note item via
`NPC_9_update.gml:13-17`→`NPC_update_3`. The state lives on the **Riverman** (v2).

---

## 4. dialogue.json coverage audit (present / missing page keys)

Audited `godot/data/dialogue.json` against every stateful base the ladder can pick:

| base | pages in json | GM expects | verdict |
|---|---|---|---|
| `05_00_`–`05_06_`, `05_40_` (NPC_5) | **A,B** (all 8) | A,B | ✅ complete |
| `04_00_`–`04_06_` (NPC_4 restore) | **A,B** (all) | A,B | ✅ |
| `06_00_`, `06_01_` (NPC_6) | **A,B,C** | A,B,C | ✅ |
| `07_00_`–`07_08_`, `07_40_` (NPC_7) | **A,B,C,D** (+E on `07_03_`/`07_08_`) | A–D(+E) | ✅ |
| `08_00_` (NPC_8) | **A,B** | A,B | ✅ |
| `09_00_` (Bagu) | A | A | ✅ |
| `09_01_` (Riverman) | **A,B** | A,B | ✅ |
| `09_02_` (Error) | **A,B** | A,B | ✅ |
| `09_03_` (Error friend) | A | A | ✅ |
| `09_04_`,`09_05_` (Ache/Bot) | **A,B** | A,B | ✅ |
| `09_0A_` (Malo) | A | A | ✅ |
| `09_0B_` (Anju) | **A,B** | A,B | ✅ |
| `09_0C_` (Talo) | **A,B,C** | A,B,C | ✅ |
| `09_0E_` (boulder hint) | A | A | ✅ |
| `09_40_` (Scroblin) | **A,B** | A,B | ✅ |
| `09_41_` (Bulblin Ache) | **A,B,C** | A,B,C | ✅ |

**Missing page keys: 0.** The extractor (`scripts/extract_dialogue.py:21-74`) already
captures the three set-forms — literal (`set_re`), `_dlg`-variable (`setvar_re`, e.g.
NPC_7 B/C from `_dlg1/_dlg2/_dlg3`), and `ds_map_find_value` copy (`setcopy_re`, e.g.
`05_40_`/`07_40_` B = copy of A). Nothing to fix on the data side.

*(One earlier false alarm: `09_0F_` looks missing, but ver `$F` (Bulblin Ache) actually
spawns with base `09_41_` — the ver→datakey map is NOT 1:1; always read the spawn row's
`Dialogue+DK` arg, never assume `ver` == datakey nibble.)*

---

## 5. GM 'already-answered' / one-shot writes (persistence beyond the wizard teach)

Writes in the ladder that permanently flip a picker (these are what a `SaveGame.quests`
map must persist):

| Writer | Key written | Read by | Effect |
|---|---|---|---|
| NPC_5 complete (`update_Dialogue_1a.gml:71`) | `f.dm_quests[?<town>_Quest_Complete]=true` | Nabooru's own `quest_is_complete:47` | latches town quest |
| Riverman v2 (`:177-178`) | `f.dm_quests[?BuildBridge_QUAL_DK+scene]=true` | bridge cutscene | builds Saria bridge (see `RESEARCH` bridge docs) |
| Error's friend v7 (`:204`) | `f.dm_quests[?_ErrorFriend]=true` | Error v6 (`:198`) | Error → page B |
| Malo vA (`:216`) | `f.dm_quests[?_Malo_State]=1` | Anju vB (`:222`) | unlocks Anju's hand-off |
| Anju vB (`:224-225`) | `f.dm_quests[?_Talo_State]=1` | Talo vC (`:238`) | Talo → page B (give item) |
| Talo vC (`:234-236`) | `f.dm_quests[?_Talo_State]=2` | Talo vC (`:241`) | Talo → page C (nothing left); also re-derived in `NPC_init2.gml:160-165` from item presence |
| Bulblin Ache vF (`:261-262`) | `f.dm_quests[?Scroblin_Open_Path]=true` | Scroblin door (`update_Dialogue.gml:806-828`) | opens path to Ganon tower |
| NPC_7 teach (`:117`) | `f.spells \|= bit` | NPC_7 revisit (`:108`) | **already ported** (`Player.spells_learned`) |
| NPC_6 teach (`:89/94`) | `f.skills \|= SKILL_*` | NPC_6 revisit (`:88/93`) | **already ported** (`Player.skills`) |

`talked_to_count` is **incremented once per talk** in `NPC_activate_dialogue.gml:23`
(`talked_to_count++`) — a per-NPC-instance counter, NOT persisted across scene reloads in
GM (it is an instance var). Ache/Bot/Bulblin-Ache use `>=4`/`>=7` thresholds, so their
alt pages are a *"kept talking to me"* effect within one visit.

---

## 6. Port state today + integration sketch

### What the port has (`godot/scripts/npc.gd`)
- `talk()` (`:581-631`): **wizard** (`:595-614`) picks page **D/B vs A** off
  `Player.spells_learned & spell_id`; **master** (`:615-630`) picks **B vs A** off
  `Player.skills & sbit`. Both call `open_text(pages.get(pg), pages.get(pg+"_skip"))`.
- **Everything else** falls to `:631` `open_pages(talk_pages, talk_skips)` where
  `talk_pages` was frozen to **`[page_a]`** in `make()` (`:200`). → NPC_5, NPC_9, NPC_8
  ALWAYS show page A.
- `pages` (`:180`) holds the whole entry `{A,B,C,…,A_skip,…}` — B/C/D are in memory,
  just never selected.
- `quest_id` (`:95`, wired `main.gd:2230`), `spell_id` (`:100`), `ver` (`:48`),
  `door_exit` (`main.gd:2242`) all available.
- `_quest_complete()` (`:505-519`) already maps `quest_id`→item bit for the **door gate**
  — the *exact* predicate NPC_5's page-B pick needs.

### What a stateful `dialogue_ver` selector needs
Inputs (all but one already exist):
- `Player.items` (`player.gd:225`) — bits; covers Ruto/Saria/Mido/Darunia/Riverman/Fairy.
- `Player.spells_learned` (`:254`), `Player.skills` (`:116`) — wizard/master (done).
- **NEW** `SaveGame.quests: Dictionary` (string→int/bool) for the `dm_quests` keys
  (`_ErrorFriend`, `_Malo_State`, `_Talo_State`, `Scroblin_*`, `<town>_Quest_Complete`).
  `save_game.gd` already has sibling maps (`barriers`, `challenges`, `kakusu` `:41-83`);
  add one more the same shape.
- **NEW** per-NPC `talked_to_count` (increment in `talk()`; only Ache/Bot/Bulblin need it).

### Where it plugs in — `npc.gd talk()`
Add a `_pick_ver() -> String` helper and, for the generic path, replace
`open_pages(talk_pages, talk_skips)` (`:631`) with:
```gdscript
var pg := _pick_ver()                       # "A" default; ladder overwrites
var txt := str(pages.get(pg, greet_text))
if obj_name == "NPC_B": txt = _insert_cost(...)   # keep the cost glue
get_tree().call_group("dialogue_ui", "open_text", txt, str(pages.get(pg + "_skip", "CLOSE")))
```
`_pick_ver()` mirrors `update_Dialogue_1a`:
- NPC_5 (`is_interior`): `return "B" if _quest_complete() else "A"` — one line, reuses the
  door predicate. (This also matches the door: door opens ⇔ page B.)
- NPC_9 v2 riverman: `"B" if (Player.items & 65536) else "A"`.
- NPC_8 fairy-friend: `"B" if (Player.items & 256) else "A"` (ITM_FRY1 = ItmA8 = 256).
- Error/Malo/Anju/Talo/Bulblin: read/write `SaveGame.quests` per the table in §5.

**Fix while here:** `_quest_complete()` (`npc.gd:507`) matches `"_NewKasuto_Spell"`/
`"_OldKasuto_Spell"`, but the actual New-Kasuto spawn's `quest_id` is
**`_NewKasuto_Container`** (confirmed in `spawns.json`; GM `QuestID_NewKasuto_Container`).
So New Kasuto currently returns the `false` default → door never opens / never
acknowledges. Add `_NewKasuto_Container`, `_Rauru_Spell`/`_Bulblin_Spell` already handled.

---

## 7. Probe pins (every expectation GML-derived)

Representative NPCs, expected page key under state X vs Y. Cite `update_Dialogue.gml:188`
key assembly + the ladder line.

| NPC (spawn) | State X → key | State Y → key | GML basis |
|---|---|---|---|
| **Ruto trophy** (NPC_5, `05_01_`, Town_A:272) | `items&262144==0` → **`05_01_A`** (`GORIYA…STOLE OUR TROPHY`) | `items&262144` → **`05_01_B`** (`YOU SAVED THE TROPHY`) | `update_Dialogue_1a.gml:67-74` + `quest_is_complete.gml:17-21` |
| **Saria mirror** (NPC_5, `05_02_`, Town_A:395) | no mirror → **`05_02_A`** (`I LOST MY MIRROR`) | `items&131072` → **`05_02_B`** (`OH! YOU FOUND MY MIRROR!`) | `:67-74` + `quest_is_complete.gml:26-30` |
| **Riverman** (NPC_9 v2, `09_01_`, Town_A:1658) | no note → **`09_01_A`** (`ONLY TOWN FOLK MAY CROSS`) | `items&65536` (note) → **`09_01_B`** (`YOU KNOW BAGU?`) | `:174-180` + `quest_is_complete.gml:91-95` |
| **Wizard SHIELD/Protect** (NPC_7 v1, `07_00_`, Town_A:2369) | `spells&bit==0` → **`07_00_A`** (`IN PARAPA DESERT USE THIS MAGIC`) + sets bit | `spells&bit`, bit≠SUMM → **`07_00_D`** (`BOULDER CIRCLE...`) | `:108-127` (D at :110) — **already ported**, pins current behavior |
| **SUMMON wizard** (NPC_7, `07_40_`, Town_B:808) | not learned → **`07_40_A`** (`YELL THIS WORD…GANON!`) | learned, bit==SUMM → **`07_40_B`** (`I DONT KNOW ANYMORE SPELL`) | `:108-112` (SUMM→B branch) |
| **Skill knight downthrust** (NPC_6 v1, `06_00_`) | `skills&1==0` → **`06_00_A`** (`…DOWNWARD TO STAB`) + sets bit | `skills&1` → **`06_00_B`** (`HOLD JUMP…BETTER BOUNCE`) | `:88` — **already ported** |

Probe recipe: set `Player.items`/`spells_learned`/`skills`, call the NPC's page picker,
assert the resolved `dialogue_datakey + ver` equals the expected key (or the resolved
text equals `dialogue.json[key]`). Registered probe = `probe_ui` (the town/NPC probe).

---

## 8. Open questions / missing files

- **No missing GML files** — every script named resolved
  (`update_Dialogue.gml`, `update_Dialogue_1a.gml`, `quest_is_complete.gml`,
  `NPC_init2.gml`, `NPC_activate_dialogue.gml`, `NPC_catch_item.gml`, `data_spawn.gml`,
  `rm_data_init_Town_A/B.gml`, `init_data_dialogue.gml`).
- **`talked_to_count` persistence semantics** — GM treats it as an instance var (resets
  when the NPC re-spawns on scene reload). Confirm the port wants the same (Ache/Bot alt
  pages only within a single visit) before adding it to `SaveGame`. *Recommend: keep it
  instance-local (a plain `var` on NPC), do NOT persist — matches GM.*
- **`ITM_*` macro numeric defs** not found in `extracted/code/` (GM stores macros
  outside the decompiled scripts). Values are nonetheless **pinned** via `items.json`
  bits + `_quest_complete()` — no ambiguity.
- **Nabooru `_Nabooru_Spell`** depends on `dm_quests[Nabooru_Quest_Complete]`, which is
  set by the **fountain** cutscene (`NPC_0 ver4`, writes commented in `:17-24` — the real
  write lives in the fountain quest system, out of this ladder). Until that quest is
  ported, Nabooru's page B is unreachable in the port — same as a GM fresh save. Flag as
  a documented deferral, not a bug.
- **BOOK sequence (Malo/Anju/Talo)** spans Nabooru Bay → Rauru → Whale Island across
  three scenes; it needs the item hand-off (`NPC_catch_item.gml` / `NPC_update_3`) which
  is a separate mechanic. Scope slice 5 only if the BOOK item chain is being ported too.
