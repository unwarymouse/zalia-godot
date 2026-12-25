class_name StatTables
## The GM live stat tables (task #203 R4b): the dl_HP / dl_XP ladders, the
## enemy-damage grid, and the spell-cost grid — DEFAULT constants + LIVE
## mutable copies, mirroring GM's `*_DEFAULT` split (g_Create:1929-2047,
## init_data_hp/xp, data_stat_damage, init_data_spells_1a). Vanilla play:
## the live tables stay empty and every read falls through to the default
## (identity — zero behavior change). The rando load-applies
## (file_load.gml:144-262 -> RandoData.apply_on_load) fill the LIVE tables;
## reset() restores vanilla (GM re-copies from *_DEFAULT).
##
## The port baked RESOLVED ladder values into enemy defs (hp_idx/xp_idx in
## comments + combat.json). remap_hp/remap_xp convert a baked DEFAULT-ladder
## value back to its tier and read the LIVE ladder — bijective because both
## ladders are strictly increasing past index 0. Values NOT on the ladder
## (GM literals, e.g. Ganon2's hard-coded hp 9, Ganon2_init1:85) pass
## through unchanged, exactly as GM literals never touch dl_HP.

## init_data_hp.gml:1-40 — the 40-tier HP ladder (idx $00-$27).
const DL_HP_DEFAULT: Array[int] = [0, 1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18,
	20, 24, 28, 32, 40, 48, 56, 64, 72, 80, 96, 112, 128, 144, 168, 192,
	216, 248, 250, 255, 288, 336, 400, 480, 576, 688, 816, 960]

## init_data_xp.gml:1-37 — the 37-tier XP ladder (idx $00-$24).
const DL_XP_DEFAULT: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20,
	25, 30, 40, 50, 60, 70, 80, 90, 100, 150, 200, 250, 300, 400, 500, 600,
	700, 800, 900, 1000, 1200, 1500, 1700, 2000]

## init_data_spells_1a.gml:1-103 — dg_spell_cost as [column][row]: 10 columns
## (grid x = bitNum(spell): 0 none / 1 SHIELD / 2 JUMP / 3 LIFE / 4 FAIRY /
## 5 FIRE / 6 REFLECT / 7 ENIGMA / 8 THUNDER / 9 SUMMON) x 9 rows (MAG level
## 1-9). Consumer: cost = grid[bitNum(spell)][level_mag - 1]
## (get_spell_cost.gml:15). Adopted per the 2026-07-17 user ruling
## (RANDOMIZER_PLAN "R4+R6 EXECUTION PLAN") — retires main.gd's flat
## SPELL_COSTS deviation.
const SPELL_COST_DEFAULT := [
	[240, 240, 240, 240, 240, 240, 240, 240, 240],
	[64, 48, 48, 32, 32, 32, 32, 32, 24],
	[96, 80, 64, 64, 40, 32, 24, 16, 12],
	[140, 140, 120, 120, 100, 100, 100, 100, 80],
	[160, 160, 120, 120, 80, 80, 80, 80, 60],
	[240, 160, 120, 60, 32, 32, 32, 32, 24],
	[240, 240, 160, 96, 80, 64, 48, 32, 24],
	[240, 224, 192, 160, 96, 64, 48, 32, 24],
	[240, 240, 240, 240, 240, 240, 200, 128, 96],
	[96, 96, 96, 96, 96, 96, 96, 96, 96],
]

## init_data_spells_1a.gml:104-114 — dm_Spell `<bit>_Rando_Cost_Max` =
## min(per-spell cap, grid[bitNum][0]); keyed by spell BIT (0 = column 0).
const SPELL_COST_RANDO_MAX := {0: 96, 1: 64, 2: 96, 4: 96, 8: 128, 16: 64,
	32: 96, 64: 96, 128: 160, 256: 96}

# Live tables — empty means "pristine, use the default".
static var dl_hp: Array = []
static var dl_xp: Array = []
static var spell_cost: Array = []      # 10x9 [bitNum][mag-1]
static var enemy_damage: Array = []    # 16x9 [attack_level][level_lif-1]


static func reset() -> void:
	dl_hp = []
	dl_xp = []
	spell_cost = []
	enemy_damage = []


## bitNum: 0 -> 0, else the 1-based bit position (bitNum(1)=1 ... bitNum(256)=9).
static func bit_num(bit: int) -> int:
	if bit <= 0:
		return 0
	var n := 0
	while bit > 0:
		bit >>= 1
		n += 1
	return n


## ds_list_find_value(dl_HP, idx) — out-of-range reads as undefined -> val 0.
static func hp_for(idx: int) -> int:
	var t: Array = dl_hp if not dl_hp.is_empty() else DL_HP_DEFAULT
	return int(t[idx]) if idx >= 0 and idx < t.size() else 0


static func xp_for(idx: int) -> int:
	var t: Array = dl_xp if not dl_xp.is_empty() else DL_XP_DEFAULT
	return int(t[idx]) if idx >= 0 and idx < t.size() else 0


## Baked DEFAULT-ladder value -> live value (identity when pristine or when
## the value is a GM literal that never lived on the ladder).
static func remap_hp(v: int) -> int:
	if dl_hp.is_empty():
		return v
	var i := DL_HP_DEFAULT.find(v)
	return v if i == -1 else int(dl_hp[i])


static func remap_xp(v: int) -> int:
	if dl_xp.is_empty():
		return v
	var i := DL_XP_DEFAULT.find(v)
	return v if i == -1 else int(dl_xp[i])


## PC_take_damage:26 — ds_grid_get(dg_enemy_damage, level_lif-1, attack_level),
## live-first (rando `_Enemy_Damage` rows land here; falls back to combat.json).
static func enemy_damage_for(atk_lvl: int, pc_lvl: int) -> int:
	if not enemy_damage.is_empty():
		var row: Array = enemy_damage[clampi(atk_lvl, 0, enemy_damage.size() - 1)]
		return int(row[clampi(pc_lvl - 1, 0, row.size() - 1)])
	return CombatData.enemy_damage_default(atk_lvl, pc_lvl)


## get_spell_cost.gml:15 — grid[bitNum(bit)][level_mag - 1]. (The CuccoSpell2
## toggle literals 32/16 live at the CALLER, get_spell_cost:2-12.)
static func spell_cost_for(bit: int, level_mag: int) -> int:
	if spell_cost.is_empty():
		return _spell_cost_of_file(bit_num(bit), level_mag)
	var col: Array = spell_cost[clampi(bit_num(bit), 0, spell_cost.size() - 1)]
	return int(col[clampi(level_mag - 1, 0, col.size() - 1)])


static func _spell_cost_of_file(n: int, level_mag: int) -> int:
	n = clampi(n, 0, SPELL_COST_DEFAULT.size() - 1)
	return Balance.spell_cost(n, level_mag, int(SPELL_COST_DEFAULT[n][clampi(level_mag - 1, 0, 8)]))


## Deep-copy helpers for the applies (mutate live without touching defaults;
## Array(const-typed-array) SHARES read-only storage in 4.7 — duplicate()).
static func ensure_live_hp() -> void:
	if dl_hp.is_empty():
		dl_hp = Array(DL_HP_DEFAULT.duplicate())


static func ensure_live_xp() -> void:
	if dl_xp.is_empty():
		dl_xp = Array(DL_XP_DEFAULT.duplicate())


static func ensure_live_spell_cost() -> void:
	if spell_cost.is_empty():
		spell_cost = []
		for n in SPELL_COST_DEFAULT.size():
			spell_cost.append(range(1, 10).map(func(l: int) -> int: return _spell_cost_of_file(n, l)))


static func ensure_live_damage() -> void:
	if enemy_damage.is_empty():
		enemy_damage = []
		for a in 16:
			var row := []
			for l in 9:
				row.append(CombatData.enemy_damage_default(a, l + 1))
			enemy_damage.append(row)
