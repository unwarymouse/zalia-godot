class_name RandoQual
## GENERATED FILE — do not hand-edit. Regenerate with:
##   python scripts/transpile_rando_logic.py
## Source: Rando_is_qual_location(.gml/_1a) + every Rando_can_*.gml
## (the randomizer world graph), transpiled with a CLOSED grammar —
## see the script header for the exact call/identifier mapping.
## `g` is the RandoGen instance (state + helpers).


## GENERATED from gml_Script_Rando_is_qual_location.gml
static func is_qual_location(g, _LOCATION_ID: String, _ITEM_ID: String = "undefined") -> int:
	var _RM_NAME = g.gml_string_copy(_LOCATION_ID, 1, "_WestA_".length() + 2)
	g.required_spell = 0
	match _LOCATION_ID:
		"_TownA_5F01":
			if RandoQual.can_reach_MorugeSwamp(g):
				return 1
		"_EastA_6301":
			if RandoQual.can_reach_East(g) and g.is_attainable(["_BOOTS"]):
				if RandoQual.is_qual_location(g, g.sd("_Town_Rando_RauruA", "_Rauru")):
					if g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g):
						return 1
		"_WestA_0001":
			if g.quest_num == 2:
				return 1
		"_WestA_2C01":
			return 1
		"_WestA_2901":
			return 1
		"_WestA_2D01":
			return 1
		"_WestA_3F01":
			return 1
		"_WestA_2601":
			return 1
		"_WestA_3601":
			if g.is_attainable(["_CANDLE", "_FIRE"]):
				return 1
		"_EastA_2001":
			if g.is_attainable(["_RAFT"]):
				return 1
		"_WestA_FF01":
			if RandoQual.is_qual_location(g, "_Ruto") and RandoQual.can_traverse_Ruto_town(g):
				if g.is_attainable(["_JUMP"]):
					return 1
		"_WestA_FA01":
			if RandoQual.can_reach_RutoMtnRuins(g):
				if g.is_attainable(["_JUMP"]) and g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_WestA_5A01":
			if RandoQual.can_reach_MorugeSwamp(g) and g.is_attainable(["_HAMMER"]):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if g.is_attainable(["_JUMP", "_FAIRY"]):
						return 1
		"_WestA_3301":
			if RandoQual.can_reach_MorugeSwamp(g):
				return 1
		"_WestA_1101":
			if RandoQual.can_reach_MidoroField(g) and g.is_attainable(["_HAMMER"]):
				if g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_WestA_3401":
			if RandoQual.can_reach_MidoroField(g):
				return 1
		"_WestA_2001":
			if RandoQual.is_qual_location(g, "_Saria"):
				return 1
		"_TownA_9001":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_SariaA", "_Saria")):
				if _ITEM_ID != "_RFAIRY":
					return 1
		"_WestA_3701":
			if RandoQual.can_reach_Saria2(g):
				return 1
		"_WestA_5401":
			if RandoQual.can_reach_Saria2(g):
				if g.is_attainable(["_FIRE"]) and g.is_attainable(["_JUMP"]):
					return 1
		"_DthMt_2401":
			if RandoQual.can_reach_Z1Area(g):
				if g.is_attainable(["_BOOTS"]):
					return 1
		"_DthMt_1501":
			if RandoQual.can_reach_Z1Area(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_DthMt_1A01":
			if RandoQual.can_reach_Z1Area(g):
				if g.is_attainable(["_HAMMER"]):
					return 1
		"_DthMt_1101":
			if RandoQual.can_reach_Z1Area(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_DthMt_0901":
			if RandoQual.can_reach_Saria2(g) or RandoQual.can_reach_Z1Area(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if g.is_attainable(["_JUMP", "_FAIRY"]):
						return 1
		"_DthMt_2201":
			if RandoQual.can_reach_Saria2(g) or RandoQual.can_reach_Z1Area(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if g.is_attainable(["_JUMP", "_FAIRY"]):
						return 1
		"_WestA_3801":
			if RandoQual.can_reach_RoyalCemetery(g):
				return 1
		"_EastA_0701":
			if RandoQual.can_reach_East(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_TownA_6E01":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_NabooruA", "_Nabooru")) and g.is_attainable(["_JUMP"]):
				return 1
		"_TownA_6F01":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_MidoA", "_Mido")) and g.is_attainable(["_RFAIRY"]):
				return 1
		"_TownA_8901":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_NabooruA", "_Nabooru")):
				return 1
		"_EastA_1201":
			if RandoQual.is_qual_location(g, "_Nabooru") and g.is_attainable(["_BOOTS"]):
				return 1
		"_EastA_6B01":
			if RandoQual.can_reach_DaruniaField(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_EastA_3A01":
			if RandoQual.can_reach_DaruniaField(g):
				return 1
		"_TownA_9101":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_DaruniaA", "_Darunia")) and g.is_attainable(["_STABDOWN"]):
				return 1
		"_MazIs_0301":
			if RandoQual.can_reach_MazeIsl(g):
				return 1
		"_MazIs_0401":
			if RandoQual.can_reach_MazeIsl(g):
				if g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_MazIs_0A01":
			if RandoQual.can_reach_MazeIsl(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_EastA_1601":
			if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_EastA_1501":
			if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_EastA_3401":
			if RandoQual.can_reach_KasutoArea(g):
				return 1
		"_TownA_6801":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_New_KasutoA", "_New_Kasuto")):
				return 1
		"_TownA_8801":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_New_KasutoA", "_New_Kasuto")):
				return 1
		"_TownA_6A01":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_New_KasutoA", "_New_Kasuto")) and g.is_attainable(["_ENIGMA"]):
				return 1
		"_TownA_6A02":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_New_KasutoA", "_New_Kasuto")) and g.is_attainable(["_ENIGMA"]) and g.is_attainable(["_BRACELET"]):
				return 1
		"_TownA_5C01":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_Old_KasutoA", "_Old_Kasuto")) and g.is_attainable(["_CROSS"]):
				return 1
		"_EastA_1F01":
			if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_CROSS"]) and g.is_attainable(["_BOOTS"]):
				return 1
		"_WestA_6001":
			if RandoQual.can_reach_RoyalCemetery(g) and g.is_attainable(["_BOOK"]):
				var _return = 0
				var _dk = "_Spell_Sequence01"
				var _spell_seq = g.quests(_dk)
				if not (_spell_seq == null):
					_return = 1
					_spell_seq = g.sd(_dk, _spell_seq)
					var _count = g.gml_string_length(_spell_seq) >> 1
					for _i in _count:
						var _spell_name = g.gml_string_copy(_spell_seq, (_i << 1) + 1, 2)
						_spell_name = g.spell_map(_spell_name + "_Name")
						if (_spell_name == null) or not g.is_attainable([_spell_name]):
							_return = 0
							break
				return _return
		"_EastA_5101":
			if RandoQual.can_reach_DaruniaField(g) and g.is_attainable(["_BOOTS"]) and g.is_attainable(["_BOOK"]) and g.is_attainable(["_REFLECT"]):
				var _return = 0
				var _dk = "_Spell_Sequence02"
				var _spell_seq = g.quests(_dk)
				if not (_spell_seq == null):
					_return = 1
					_spell_seq = g.sd(_dk, _spell_seq)
					var _count = g.gml_string_length(_spell_seq) >> 1
					for _i in _count:
						var _spell_name = g.gml_string_copy(_spell_seq, (_i << 1) + 1, 2)
						_spell_name = g.spell_map(_spell_name + "_Name")
						if (_spell_name == null) or not g.is_attainable([_spell_name]):
							_return = 0
							break
				return _return
		"_DthMt_3001":
			if RandoQual.can_reach_Z1Area(g) and g.is_attainable(["_HAMMER"]):
				var _Bulblin_SPELL = g.sd("_Bulblin_Spell", 0)
				var _code_count = 0
				_code_count += int((g.is_attainable(["_PROTECT"]) and _Bulblin_SPELL != "_PROTECT"))
				_code_count += int((g.is_attainable(["_JUMP"]) and _Bulblin_SPELL != "_JUMP"))
				_code_count += int((g.is_attainable(["_HEAL"]) and _Bulblin_SPELL != "_HEAL"))
				_code_count += int((g.is_attainable(["_FIRE"]) and _Bulblin_SPELL != "_FIRE"))
				_code_count += int((g.is_attainable(["_REFLECT"]) and _Bulblin_SPELL != "_REFLECT"))
				_code_count += int((g.is_attainable(["_ENIGMA"]) and _Bulblin_SPELL != "_ENIGMA"))
				_code_count += int((g.is_attainable(["_THUNDER"]) and _Bulblin_SPELL != "_THUNDER"))
				if _code_count >= 6:
					return 1
		"_EastA_4801":
			if RandoQual.is_qual_location_1a(g):
				return 1
		"_EastA_4A01":
			if RandoQual.is_qual_location_1a(g):
				return 1
		"_WestA_0D01":
			if RandoQual.can_reach_MidoroField(g):
				if g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_WestA_1A01":
			return 1
		"_WestA_1F01":
			if RandoQual.can_reach_RoyalCemetery(g):
				return 1
		"_WestA_2902":
			if g.is_attainable(["_JUMP"]):
				return 1
		"_WestA_4201":
			if g.is_attainable(["_JUMP"]):
				return 1
		"_WestA_3C01":
			if g.is_attainable(["_JUMP"]):
				return 1
		"_WestA_2B01":
			return 1
		"_WestA_2E01":
			if RandoQual.is_qual_location(g, "_Saria"):
				return 1
		"_WestA_2F01":
			if g.is_attainable(["_RAFT"]):
				return 1
		"_WestA_4401":
			if g.is_attainable(["_BOOTS"]):
				return 1
		"_WestA_4501":
			if RandoQual.can_reach_RoyalCemetery(g) or RandoQual.can_reach_Z1Area(g):
				if g.is_attainable(["_BOOTS"]):
					return 1
		"_WestA_4701":
			if RandoQual.can_reach_MidoroField(g):
				return 1
		"_WestA_4801":
			if g.are_attainable(["_STABDOWN", "_GLOVE"]) and g.is_attainable(["_JUMP"]):
				return 1
		"_WestA_4D01":
			if RandoQual.can_reach_Saria2(g) and g.is_attainable(["_FIRE"]) and g.is_attainable(["_JUMP"]):
				return 1
		"_WestA_5501":
			if RandoQual.can_reach_Saria2(g) and g.is_attainable(["_FIRE"]) and g.is_attainable(["_JUMP"]):
				return 1
		"_WestA_F401":
			if RandoQual.can_reach_RutoMtnRuins(g) and g.is_attainable(["_JUMP"]) and g.is_attainable(["_CANDLE", "_FIRE"]):
				return 1
		"_WestA_FE01":
			if RandoQual.can_reach_RutoMtnRuins(g) and g.is_attainable(["_JUMP"]):
				return 1
		"_EastA_0A01":
			if RandoQual.can_reach_East(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_EastA_0C01":
			if RandoQual.can_reach_KasutoArea(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_EastA_1101":
			if RandoQual.can_reach_DaruniaField(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_EastA_1C01":
			if RandoQual.can_reach_DaruniaField(g):
				return 1
		"_EastA_2101":
			if RandoQual.can_reach_East(g):
				if g.is_attainable(["_HAMMER", "_BOOTS"]) and g.is_attainable(["_JUMP"]):
					return 1
		"_EastA_2601":
			if RandoQual.can_reach_East(g):
				return 1
		"_EastA_2C01":
			if RandoQual.can_reach_KasutoArea(g):
				return 1
		"_EastA_3301":
			if RandoQual.can_reach_KasutoArea(g):
				return 1
		"_EastA_3F01":
			if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_CROSS"]) and g.is_attainable(["_JUMP", "_RFAIRY"]):
				return 1
		"_EastA_5C01":
			if RandoQual.is_qual_location(g, "_Nabooru") and RandoQual.can_traverse_Nabooru_town(g):
				if RandoQual.can_get_in_NabooruWell(g):
					if _ITEM_ID != "_RFAIRY":
						return 1
		"_EastA_5301":
			if RandoQual.is_qual_location(g, "_Nabooru") and RandoQual.can_traverse_Nabooru_town(g):
				if RandoQual.can_get_in_NabooruWell(g):
					if g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]) and g.is_attainable(["_JUMP"]):
						if g.is_attainable(["_JUMP", "_FAIRY"]):
							return 1
		"_EastA_7601":
			if RandoQual.can_reach_Dragmire(g) and g.is_attainable(["_JUMP"]):
				return 1
		"_EastA_9002":
			if RandoQual.can_reach_Dragmire(g) and g.is_attainable(["_JUMP"]):
				return 1
		"_EastA_A801":
			if RandoQual.is_qual_location(g, "_Bulblin") and g.is_attainable(["_HAMMER"]) and g.are_attainable(["_BRACELET", "_JUMP", "_GLOVE"]):
				return 1
		"_EastA_A802":
			if RandoQual.is_qual_location(g, _RM_NAME + "01"):
				return 1
		"_EastA_A803":
			if RandoQual.is_qual_location(g, _RM_NAME + "01"):
				return 1
		"_TownA_6101":
			if RandoQual.is_qual_location(g, _RM_NAME + "_Spell") and g.is_attainable(["_JUMP"]):
				return 1
		"_TownA_6301":
			if RandoQual.is_qual_location(g, _RM_NAME + "_Spell") and g.is_attainable(["_FAIRY"]):
				return 1
		"_TownA_6501":
			if RandoQual.is_qual_location(g, _RM_NAME + "_Spell") and g.is_attainable(["_FIRE"]):
				return 1
		"_PalcA_0001":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Parapa_PalaceA", "_Parapa_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Parapa_Palace", 1)) >= 1:
					return 1
		"_PalcA_0801":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Parapa_PalaceA", "_Parapa_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Parapa_Palace", 1)) >= 3:
					return 1
		"_PalcA_0101":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Parapa_PalaceA", "_Parapa_Palace")):
				if not g.key_locations_on:
					return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Parapa_Palace", 1)) >= 1:
						return 1
		"_PalcA_0201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Parapa_PalaceA", "_Parapa_Palace")):
				if g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if not g.key_locations_on:
						return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Parapa_Palace", 1)) >= 1:
							return 1
		"_PalcA_0301":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Parapa_PalaceA", "_Parapa_Palace")):
				if not g.key_locations_on:
					return 1
				if g.key_locations_on:
					if g.gml_string_pos("_KEY", _ITEM_ID) or g.gml_string_pos("_PBAG", _ITEM_ID):
						return 1
					if g.is_attainable(["_FAIRY"]):
						return 1
					if g.is_attainable(["_GLOVE"]):
						return 1
		"_PalcB_0001":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if g.is_attainable(["_JUMP"]):
					return 1
		"_PalcB_1601":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if g.is_attainable(["_GLOVE"]):
					return 1
		"_PalcB_0601":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Midoro_Palace", 2)) >= 4:
					return 1
		"_PalcB_1501":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Midoro_Palace", 2)) >= 1:
						return 1
		"_PalcB_0301":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if not g.key_locations_on:
					return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Midoro_Palace", 2)) >= 1:
						return 1
		"_PalcB_0901":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if not g.key_locations_on:
					return 1
				if g.key_locations_on:
					if g.gml_string_pos("_KEY", _ITEM_ID) or g.gml_string_pos("_PBAG", _ITEM_ID):
						return 1
					if g.is_attainable(["_FAIRY"]):
						return 1
					if g.is_attainable(["_GLOVE"]):
						return 1
		"_PalcB_0E01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if not g.key_locations_on:
						return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Midoro_Palace", 2)) >= 1:
							return 1
		"_PalcB_1001":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Midoro_PalaceA", "_Midoro_Palace")):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_PalcC_0402":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.are_attainable(["_STABDOWN", "_GLOVE"]):
					return 1
		"_PalcC_1201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 4:
						return 1
		"_PalcC_1301":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 4:
						if g.is_attainable(["_FAIRY"]):
							return 1
		"_PalcC_0702":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 3:
						return 1
		"_PalcC_0801":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]) and g.is_attainable(["_JUMP"]):
					return 1
		"_PalcC_0C01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 4:
						if g.is_attainable(["_JUMP"]):
							return 1
		"_PalcC_0D01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 4:
						return 1
		"_PalcC_0401":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]) and g.are_attainable(["_STABDOWN", "_GLOVE"]):
					return 1
		"_PalcC_0601":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					return 1
		"_PalcC_0701":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if not g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.are_attainable(["_STABDOWN", "_GLOVE"]):
							return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 3:
							return 1
		"_PalcC_0A01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					if not g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.are_attainable(["_STABDOWN", "_GLOVE"]):
							return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Island_Palace", 3)) >= 3:
							return 1
		"_PalcD_0401":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_STABDOWN"]) or (not g.gml_string_pos("_KEY", _ITEM_ID) and not g.gml_string_pos("_PBAG", _ITEM_ID)):
					return 1
		"_PalcD_0901":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_FAIRY"]):
					return 1
		"_PalcD_0F01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				return 1
		"_PalcD_1001":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Maze_Island_Palace", 4)) >= 6:
					return 1
		"_PalcD_0102":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Maze_Island_Palace", 4)) >= 4:
					if g.is_attainable(["_GLOVE"]):
						return 1
		"_PalcD_0B01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Maze_Island_Palace", 4)) >= 6:
					if g.is_attainable(["_JUMP"]):
						return 1
		"_PalcD_0101":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if not g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]):
						return 1
					if g.is_attainable(["_JUMP", "_FAIRY"]) and g.are_attainable(["_GLOVE", "_JUMP", "_STABUP"]) and g.is_attainable(["_GLOVE"]):
						return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Maze_Island_Palace", 4)) >= 4:
						if g.is_attainable(["_GLOVE"]):
							return 1
		"_PalcD_0201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if not g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) and g.are_attainable(["_JUMP", "_STABUP", "_GLOVE"]):
						return 1
					if g.is_attainable(["_JUMP", "_FAIRY"]) and g.is_attainable(["_GLOVE"]) and g.are_attainable(["_JUMP", "_STABUP", "_GLOVE"]):
						return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Maze_Island_Palace", 4)) >= 3:
						if g.are_attainable(["_JUMP", "_STABUP", "_GLOVE"]):
							return 1
		"_PalcD_0701":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if not g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]):
						return 1
					if g.is_attainable(["_JUMP", "_FAIRY"]) and g.are_attainable(["_GLOVE", "_JUMP", "_STABUP"]) and g.is_attainable(["_GLOVE"]):
						return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Maze_Island_Palace", 4)) >= 4:
						return 1
		"_PalcD_0A01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_JUMP", "_FAIRY"]):
					return 1
		"_PalcD_1101":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				if g.is_attainable(["_GLOVE"]):
					return 1
		"_PalcD_1401":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Maze_Island_PalaceA", "_Maze_Island_Palace")):
				return 1
		"_PalcE_0001":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_JUMP"]):
					return 1
		"_PalcE_0A01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					return 1
		"_PalcE_0C01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 1:
						if g.is_attainable(["_JUMP"]):
							return 1
		"_PalcE_1A01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 5:
						return 1
		"_PalcE_0B01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 4:
						if g.are_attainable(["_GLOVE", "_STABDOWN", "_STABUP"]):
							if g.is_attainable(["_JUMP"]) or _ITEM_ID != "_RFAIRY":
								return 1
		"_PalcE_1302":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 1:
						if g.are_attainable(["_GLOVE", "_STABDOWN", "_STABUP"]):
							if g.is_attainable(["_JUMP"]) or _ITEM_ID != "_RFAIRY":
								return 1
		"_PalcE_1201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 4:
						if g.is_attainable(["_JUMP"]):
							return 1
						if g.is_attainable(["_GLOVE"]) and _ITEM_ID != "_RFAIRY":
							return 1
		"_PalcE_0201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					return 1
		"_PalcE_0801":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if not g.key_locations_on and g.is_attainable(["_JUMP", "_GLOVE"]):
						return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 1:
							if g.is_attainable(["_JUMP", "_GLOVE"]):
								return 1
		"_PalcE_0F01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if not g.key_locations_on and g.is_attainable(["_JUMP"]):
						return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 1:
							if g.is_attainable(["_JUMP"]):
								return 1
		"_PalcE_1301":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if not g.key_locations_on and g.is_attainable(["_JUMP"]):
						return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 1:
							if g.is_attainable(["_JUMP"]):
								return 1
		"_PalcE_1D01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Palace_On_The_SeaA", "_Palace_On_The_Sea")):
				if g.is_attainable(["_FAIRY"]):
					if not g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]):
							return 1
						if g.is_attainable(["_JUMP", "_GLOVE"]) and g.is_attainable(["_JUMP"]):
							return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Palace_On_The_Sea", 5)) >= 4:
							return 1
		"_PalcF_0102":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_BRACELET"]) and g.are_attainable(["_STABUP", "_GLOVE"]):
					if _ITEM_ID != "_RFAIRY":
						return 1
		"_PalcF_0201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.are_attainable(["_STABUP", "_GLOVE"]) and g.is_attainable(["_JUMP"]):
					return 1
		"_PalcF_0801":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 5:
					if g.is_attainable(["_GLOVE"]) and g.is_attainable(["_JUMP"]) and g.is_attainable(["_STABDOWN"]):
						return 1
		"_PalcF_0601":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 5:
					if g.is_attainable(["_GLOVE"]):
						return 1
		"_PalcF_0A01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 5:
					return 1
		"_PalcF_0C01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 1:
					return 1
		"_PalcF_1201":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 6:
					if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
						return 1
		"_PalcF_1302":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 1:
					return 1
		"_PalcF_1702":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 4:
					if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_GLOVE"]):
						return 1
		"_PalcF_1A01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 6:
					if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
						return 1
		"_PalcF_1C01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 6:
					if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_STABDOWN"]) and g.is_attainable(["_GLOVE"]):
						return 1
		"_PalcF_0101":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.are_attainable(["_BRACELET", "_STABUP", "_GLOVE"]):
					if _ITEM_ID != "_RFAIRY":
						return 1
		"_PalcF_0901":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if not g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.are_attainable(["_BRACELET", "_STABUP", "_GLOVE"]):
						return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 1:
						return 1
		"_PalcF_0B01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if not g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]):
						return 1
					if g.are_attainable(["_BRACELET", "_STABUP", "_GLOVE"]) and g.are_attainable(["_FAIRY", "_JUMP"]):
						return 1
				if g.key_locations_on:
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 5:
						return 1
		"_PalcF_1301":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.gml_string_pos("_KEY", _ITEM_ID) or g.gml_string_pos("_PBAG", _ITEM_ID):
					if not g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.are_attainable(["_BRACELET", "_STABUP", "_GLOVE"]):
							return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 1:
							return 1
		"_PalcF_1701":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_GLOVE"]):
					if not g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.are_attainable(["_BRACELET", "_STABUP", "_GLOVE"]):
							return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 4:
							return 1
		"_PalcF_1F01":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
				if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					if not g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.are_attainable(["_BRACELET", "_STABUP", "_GLOVE"]):
							return 1
					if g.key_locations_on:
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 4:
							return 1
		"_PalcG_0401":
			if RandoQual.can_get_inside_P7(g):
				return 1
		"_PalcG_0B01":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_GLOVE"]):
					return 1
		"_PalcG_2901":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					return 1
		"_PalcG_2903":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					return 1
		"_PalcG_2902":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_JUMP"]):
						return 1
					if g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABUP"]):
						return 1
		"_PalcG_2D01":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_GLOVE"]) and g.are_attainable(["_FAIRY", "_JUMP"]):
					return 1
				if g.is_attainable(["_ALLKEY"]):
					if g.is_attainable(["_JUMP"]):
						return 1
					if g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABUP"]):
						return 1
		"_PalcG_2D02":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					return 1
		"_PalcG_2F01":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					return 1
		"_PalcG_3001":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					return 1
		"_PalcG_3A01":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_GLOVE"]):
					return 1
		"_PalcG_3C01":
			var _dungeon_name1 = g.sd("_Dungeon_Rando_Great_PalaceA", "_Great_Palace")
			if RandoQual.is_qual_location(g, _dungeon_name1):
				if _dungeon_name1 == "_Island_Palace":
					if g.is_attainable(["_JUMP"]):
						return 1
				else:
					return 1
		"_PalcG_4201":
			if RandoQual.can_get_inside_P7(g):
				if g.is_attainable(["_ALLKEY"]) and g.is_attainable(["_GLOVE"]):
					return 1
		"_Parapa_Palace":
			return 1
		"_Midoro_Palace":
			if RandoQual.can_reach_MidoroField(g):
				return 1
		"_Island_Palace":
			if RandoQual.can_reach_RoyalCemetery(g):
				if g.are_attainable(["_FAIRY", "_JUMP"]):
					if g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
						return 1
		"_Maze_Island_Palace":
			if RandoQual.can_reach_MazeIsl(g):
				return 1
		"_Palace_On_The_Sea":
			if RandoQual.can_reach_East(g) and g.is_attainable(["_BOOTS"]):
				return 1
		"_Three_Eye_Rock_Palace":
			if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_FLUTE"]):
				return 1
		"_Great_Palace":
			if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_CROSS"]) and g.is_attainable(["_JUMP", "_FAIRY"]):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					return 1
		"_Dragmire_Tower":
			if RandoQual.is_qual_location(g, "_Bulblin") and g.is_attainable(["_MASK"]):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if g.is_attainable(["_JUMP"]) and g.is_attainable(["_STABDOWN"]):
						return 1
		"_TownA_60_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_RauruA", "_Rauru")):
				return 1
		"_TownA_61_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_RutoA", "_Ruto")) and g.is_attainable(["_TROPHY"]):
				return 1
		"_TownA_62_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_SariaA", "_Saria")) and g.is_attainable(["_MIRROR"]):
				return 1
		"_TownA_63_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_MidoA", "_Mido")) and g.is_attainable(["_FLOWER"]):
				return 1
		"_TownA_65_Spell":
			if RandoQual.is_qual_location(g, "_Nabooru") and RandoQual.can_traverse_Nabooru_town(g):
				if RandoQual.can_get_in_NabooruWell(g) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]) and g.is_attainable(["_JUMP"]):
					if RandoQual.is_qual_location(g, g.sd("_Town_Rando_NabooruA", "_Nabooru")):
						return 1
		"_TownA_66_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_DaruniaA", "_Darunia")) and g.is_attainable(["_CHILD"]):
				return 1
		"_TownA_69_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_New_KasutoA", "_New_Kasuto")):
				return 1
		"_TownA_6B_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_Old_KasutoA", "_Old_Kasuto")) and g.is_attainable(["_CROSS"]):
				return 1
		"_TownB_60_Spell":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_BulblinA", "_Bulblin")) and g.is_attainable(["_MASK"]):
				return 1
		"_Rauru":
			return 1
		"_Ruto":
			return 1
		"_Saria":
			var _can_reach_Midoro_area = 0
			match g.rauru_pass_ver:
				1:
					if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
						_can_reach_Midoro_area = 1
				2:
					if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
						_can_reach_Midoro_area = 1
				3:
					if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
						_can_reach_Midoro_area = 1
				_:
					pass
			if _can_reach_Midoro_area:
				return 1
			if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
				if RandoQual.can_traverse_Mido_town(g) and RandoQual.can_fast_travel_MidoToSaria(g):
					return 1
				if g.is_attainable(["_HAMMER"]):
					return 1
				if RandoQual.can_get_from_RoyalCemeteryToZ1Area(g) and RandoQual.can_traverse_DeathMtn(g) and RandoQual.can_cross_SariaBridge(g):
					return 1
		"_Mido":
			var _can_reach_Midoro_area = 0
			match g.rauru_pass_ver:
				1:
					if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
						_can_reach_Midoro_area = 1
				2:
					if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
						_can_reach_Midoro_area = 1
				3:
					if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
						_can_reach_Midoro_area = 1
				_:
					pass
			if _can_reach_Midoro_area:
				if g.is_attainable(["_HAMMER"]):
					return 1
				if RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g) and RandoQual.can_traverse_DeathMtn(g):
					return 1
			if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
				return 1
		"_Nabooru":
			if RandoQual.can_reach_East(g):
				return 1
		"_Darunia":
			if RandoQual.can_reach_DaruniaField(g):
				return 1
		"_New_Kasuto":
			if RandoQual.can_reach_East(g):
				if g.are_attainable(["_BOOTS", "_BRACELET"]):
					if g.is_attainable(["_HAMMER"]):
						return 1
				if g.is_attainable(["_FLUTE"]):
					if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
						if g.is_attainable(["_HAMMER"]):
							return 1
		"_Old_Kasuto":
			if RandoQual.can_reach_KasutoArea(g):
				return 1
		"_Bulblin":
			if RandoQual.can_reach_Dragmire(g):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if g.is_attainable(["_JUMP"]) and g.is_attainable(["_BRACELET"]):
						return 1
		"_STABDOWN":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_MidoA", "_Mido")) and g.is_attainable(["_JUMP", "_FAIRY"]):
				if g.quest_num == 1 or g.is_attainable(["_GLOVE"]):
					return 1
			if RandoQual.is_qual_location(g, "_Great_Palace"):
				return 1
		"_STABUP":
			if RandoQual.is_qual_location(g, g.sd("_Town_Rando_DaruniaA", "_Darunia")):
				if g.is_attainable(["_JUMP"]) or g.is_attainable(["_STABDOWN"]):
					return 1
		_:
			pass
	return 0


## GENERATED from gml_Script_Rando_is_qual_location_1a.gml
static func is_qual_location_1a(g) -> int:
	if not g.is_attainable(["_STABDOWN", "_GLOVE"]) or not g.is_attainable(["_JUMP"]):
		return 0
	var _REQUIRED_COUNT = 12
	var _count = 0
	if g.is_attainable(["_JUMP"]):
		_count += 1
	if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Parapa_PalaceA", "_Parapa_Palace")) and g.is_attainable(["_CANDLE", "_FIRE"]):
		_count += 1
	if RandoQual.can_reach_Z1Area(g):
		_count += 1
	if RandoQual.can_reach_RoyalCemetery(g) and g.is_attainable(["_JUMP", "_FAIRY"]):
		_count += 1
	if RandoQual.can_reach_RutoMtnRuins(g) and g.is_attainable(["_JUMP"]) and g.is_attainable(["_STABDOWN"]):
		_count += 1
	if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Island_PalaceA", "_Island_Palace")) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
		_count += 1
	if RandoQual.is_qual_location(g, g.sd("_Town_Rando_DaruniaA", "_Darunia")) and RandoQual.can_traverse_Darunia_town(g) and g.is_attainable(["_STABDOWN"]) and g.is_attainable(["_STABUP"]) and g.is_attainable(["_GLOVE"]) and g.is_attainable(["_JUMP"]):
		_count += 1
	if RandoQual.can_reach_DaruniaField(g):
		_count += 1
	if RandoQual.can_reach_MazeIsl(g) and g.is_attainable(["_FAIRY"]):
		_count += 1
	if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Three_Eye_Rock_PalaceA", "_Three_Eye_Rock_Palace")):
		if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num_Three_Eye_Rock_Palace", 6)) >= 6:
			if g.are_attainable(["_FAIRY", "_JUMP"]) and g.is_attainable(["_STABDOWN"]) and g.is_attainable(["_GLOVE"]):
				_count += 1
	if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_CROSS"]) and g.is_attainable(["_BOOK"]):
		var _dk = "_Spell_Sequence03"
		var _spell_seq = g.quests(_dk)
		if not (_spell_seq == null):
			_count += 1
			_spell_seq = g.sd(_dk, _spell_seq)
			var _COUNT = g.gml_string_length(_spell_seq) >> 1
			for _i in _COUNT:
				var _spell_name = g.gml_string_copy(_spell_seq, (_i << 1) + 1, 2)
				_spell_name = g.spell_map(_spell_name + "_Name")
				if (_spell_name == null) or not g.is_attainable([_spell_name]):
					_count -= 1
					break
	if g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g) and g.is_attainable(["_THUNDER"]):
		_count += 1
	return int(_count >= _REQUIRED_COUNT)


## GENERATED from gml_Script_Rando_can_cross_SariaBridge.gml
static func can_cross_SariaBridge(g) -> int:
	if g.is_attainable(["_NOTE"]):
		return 1
	if g.are_attainable(["_JUMP", "_FAIRY"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_fast_travel_MidoToSaria.gml
static func can_fast_travel_MidoToSaria(g) -> int:
	return 1


## GENERATED from gml_Script_Rando_can_get_from_NabooruToDaruniaField.gml
static func can_get_from_NabooruToDaruniaField(g) -> int:
	return 1


## GENERATED from gml_Script_Rando_can_get_from_RoyalCemeteryToZ1Area.gml
static func can_get_from_RoyalCemeteryToZ1Area(g) -> int:
	if g.is_attainable(["_BOOTS"]) or g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_get_in_NabooruWell.gml
static func can_get_in_NabooruWell(g) -> int:
	if g.are_attainable(["_STABDOWN", "_GLOVE"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_get_inside_P7.gml
static func can_get_inside_P7(g) -> int:
	if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando_Great_PalaceA", "_Great_Palace")):
		if RandoQual.can_reach_CrystalHolder(g, "_Parapa_Palace") and RandoQual.can_reach_CrystalHolder(g, "_Midoro_Palace") and RandoQual.can_reach_CrystalHolder(g, "_Island_Palace") and RandoQual.can_reach_CrystalHolder(g, "_Maze_Island_Palace") and RandoQual.can_reach_CrystalHolder(g, "_Palace_On_The_Sea") and RandoQual.can_reach_CrystalHolder(g, "_Three_Eye_Rock_Palace"):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_CrystalHolder.gml
static func can_reach_CrystalHolder(g, _DUNGEON_NAME: String) -> int:
	match _DUNGEON_NAME:
		"_Parapa_Palace":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando" + _DUNGEON_NAME + "A", _DUNGEON_NAME)):
				if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num" + _DUNGEON_NAME, 1)) >= 3:
						return 1
		"_Midoro_Palace":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando" + _DUNGEON_NAME + "A", _DUNGEON_NAME)):
				if g.is_attainable(["_GLOVE"]):
					if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
						if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num" + _DUNGEON_NAME, 2)) >= 4:
							return 1
		"_Island_Palace":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando" + _DUNGEON_NAME + "A", _DUNGEON_NAME)):
				if g.is_attainable(["_GLOVE"]) and g.is_attainable(["_STABDOWN"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num" + _DUNGEON_NAME, 3)) >= 4:
						return 1
		"_Maze_Island_Palace":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando" + _DUNGEON_NAME + "A", _DUNGEON_NAME)):
				if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num" + _DUNGEON_NAME, 4)) >= 6:
					if g.is_attainable(["_REFLECT"]):
						return 1
		"_Palace_On_The_Sea":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando" + _DUNGEON_NAME + "A", _DUNGEON_NAME)):
				if g.is_attainable(["_FAIRY"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num" + _DUNGEON_NAME, 5)) >= 5:
						return 1
		"_Three_Eye_Rock_Palace":
			if RandoQual.is_qual_location(g, g.sd("_Dungeon_Rando" + _DUNGEON_NAME + "A", _DUNGEON_NAME)):
				if g.is_attainable(["_GLOVE"]) and g.are_attainable(["_JUMP", "_STABDOWN"]):
					if g.is_attainable(["_ALLKEY"]) or g.attainable_key_count(g.dungeon_num("_Dungeon_Num" + _DUNGEON_NAME, 6)) >= 6:
						if g.is_attainable(["_FAIRY"]):
							return 1
		_:
			pass
	return 0


## GENERATED from gml_Script_Rando_can_reach_DaruniaField.gml
static func can_reach_DaruniaField(g) -> int:
	if RandoQual.can_reach_East(g) and RandoQual.can_get_from_NabooruToDaruniaField(g):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_Dragmire.gml
static func can_reach_Dragmire(g) -> int:
	if RandoQual.can_reach_KasutoArea(g) and g.is_attainable(["_CROSS"]) and g.is_attainable(["_BOOTS"]) and g.quest_num == 2 and g.is_attainable(["_RAFT"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_East.gml
static func can_reach_East(g) -> int:
	var _can_reach_Midoro_area = 0
	match g.rauru_pass_ver:
		1:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		2:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		3:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		_:
			pass
	if _can_reach_Midoro_area:
		if g.is_attainable(["_HAMMER"]):
			if g.is_attainable(["_RAFT"]):
				return 1
		if RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g) and RandoQual.can_traverse_DeathMtn(g):
			if g.is_attainable(["_RAFT"]):
				return 1
	if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
		if g.is_attainable(["_RAFT"]):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_KasutoArea.gml
static func can_reach_KasutoArea(g) -> int:
	if RandoQual.can_reach_East(g):
		if g.is_attainable(["_FLUTE"]):
			return 1
		if g.are_attainable(["_BRACELET", "_BOOTS"]):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_MazeIsl.gml
static func can_reach_MazeIsl(g) -> int:
	if RandoQual.can_reach_East(g) and RandoQual.can_get_from_NabooruToDaruniaField(g) and g.is_attainable(["_STABDOWN"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_MidoroField.gml
static func can_reach_MidoroField(g) -> int:
	match g.rauru_pass_ver:
		1:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				return 1
		2:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				return 1
		3:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
				return 1
		_:
			pass
	if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
		if g.is_attainable(["_HAMMER"]):
			return 1
		if RandoQual.can_traverse_Mido_town(g) and RandoQual.can_fast_travel_MidoToSaria(g) and RandoQual.can_traverse_Saria_town(g):
			return 1
		if RandoQual.can_get_from_RoyalCemeteryToZ1Area(g) and RandoQual.can_traverse_DeathMtn(g) and RandoQual.can_cross_SariaBridge(g) and RandoQual.can_traverse_Saria_town(g):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_MorugeSwamp.gml
static func can_reach_MorugeSwamp(g) -> int:
	match g.rauru_pass_ver:
		1:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				return 1
		2:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				return 1
		3:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
				return 1
		_:
			pass
	if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
		if g.is_attainable(["_HAMMER"]):
			return 1
		if RandoQual.can_traverse_Mido_town(g) and RandoQual.can_fast_travel_MidoToSaria(g) and RandoQual.can_traverse_Saria_town(g):
			return 1
		if RandoQual.can_get_from_RoyalCemeteryToZ1Area(g) and RandoQual.can_traverse_DeathMtn(g) and RandoQual.can_cross_SariaBridge(g) and RandoQual.can_traverse_Saria_town(g):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_P5_key2_location.gml
static func can_reach_P5_key2_location(g) -> int:
	pass
	return 0


## GENERATED from gml_Script_Rando_can_reach_RoyalCemetery.gml
static func can_reach_RoyalCemetery(g) -> int:
	var _can_reach_Midoro_area = 0
	match g.rauru_pass_ver:
		1:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		2:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		3:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		_:
			pass
	if _can_reach_Midoro_area:
		if g.is_attainable(["_HAMMER"]):
			return 1
		if RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g) and RandoQual.can_traverse_DeathMtn(g):
			return 1
	if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_RutoMtnRuins.gml
static func can_reach_RutoMtnRuins(g) -> int:
	if RandoQual.is_qual_location(g, "_Ruto"):
		if RandoQual.can_traverse_Ruto_town(g) and g.is_attainable(["_JUMP"]) and g.is_attainable(["_STABDOWN", "_FAIRY"]):
			if g.darkroom_difficulty >= 1 or g.is_attainable(["_CANDLE", "_FIRE"]):
				return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_Saria2.gml
static func can_reach_Saria2(g) -> int:
	var _can_reach_Midoro_area = 0
	match g.rauru_pass_ver:
		1:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		2:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		3:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		_:
			pass
	if _can_reach_Midoro_area:
		if RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g):
			return 1
		if g.is_attainable(["_HAMMER"]) and RandoQual.can_get_from_RoyalCemeteryToZ1Area(g) and RandoQual.can_traverse_DeathMtn(g):
			return 1
	if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
		if g.is_attainable(["_HAMMER"]) and RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g):
			return 1
		if RandoQual.can_traverse_Mido_town(g) and RandoQual.can_fast_travel_MidoToSaria(g) and RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g):
			return 1
		if RandoQual.can_get_from_RoyalCemeteryToZ1Area(g) and RandoQual.can_traverse_DeathMtn(g):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_reach_Z1Area.gml
static func can_reach_Z1Area(g) -> int:
	var _can_reach_Midoro_area = 0
	match g.rauru_pass_ver:
		1:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		2:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_RauruToMidoroCave(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		3:
			if RandoQual.can_traverse_RauruPass(g) or RandoQual.can_traverse_JUMPCave(g):
				_can_reach_Midoro_area = 1
		_:
			pass
	if _can_reach_Midoro_area:
		if g.is_attainable(["_HAMMER"]):
			if RandoQual.can_get_from_RoyalCemeteryToZ1Area(g):
				return 1
		if RandoQual.can_traverse_Saria_town(g) and RandoQual.can_cross_SariaBridge(g) and RandoQual.can_traverse_DeathMtn(g):
			return 1
	if g.is_attainable(["_FIRE"]) or (g.is_attainable(["_RAFT"]) and RandoQual.can_traverse_NIslMtnPass(g)):
		if RandoQual.can_get_from_RoyalCemeteryToZ1Area(g):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Bulblin_town.gml
static func can_traverse_Bulblin_town(g) -> int:
	if g.sd("_Town_Rando_BulblinB", "_Bulblin") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Darunia_town.gml
static func can_traverse_Darunia_town(g) -> int:
	if g.sd("_Town_Rando_DaruniaB", "_Darunia") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_DeathMtn.gml
static func can_traverse_DeathMtn(g) -> int:
	if g.darkroom_difficulty >= 2 or g.is_attainable(["_CANDLE", "_FIRE"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_JUMPCave.gml
static func can_traverse_JUMPCave(g) -> int:
	if g.darkroom_difficulty > 0 or g.is_attainable(["_CANDLE", "_FIRE"]):
		if g.is_attainable(["_JUMP"]):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Mido_town.gml
static func can_traverse_Mido_town(g) -> int:
	if g.sd("_Town_Rando_MidoB", "_Mido") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Nabooru_town.gml
static func can_traverse_Nabooru_town(g) -> int:
	if g.sd("_Town_Rando_NabooruB", "_Nabooru") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_NewKasuto_town.gml
static func can_traverse_NewKasuto_town(g) -> int:
	if g.sd("_Town_Rando_New_KasutoB", "_New_Kasuto") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_NIslMtnPass.gml
static func can_traverse_NIslMtnPass(g) -> int:
	if g.is_attainable(["_HAMMER"]):
		if g.is_attainable(["_JUMP", "_FAIRY"]):
			return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_OldKasuto_town.gml
static func can_traverse_OldKasuto_town(g) -> int:
	if g.sd("_Town_Rando_Old_KasutoB", "_Old_Kasuto") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Rauru_town.gml
static func can_traverse_Rauru_town(g) -> int:
	if g.sd("_Town_Rando_RauruB", "_Rauru") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_RauruPass.gml
static func can_traverse_RauruPass(g) -> int:
	match g.rauru_pass_ver:
		1:
			if g.is_attainable(["_HAMMER"]):
				return 1
		2:
			if g.is_attainable(["_FLUTE"]):
				return 1
		3:
			if g.is_attainable(["_GLOVE", "_BRACELET"]):
				return 1
		_:
			pass
	return 0


## GENERATED from gml_Script_Rando_can_traverse_RauruToMidoroCave.gml
static func can_traverse_RauruToMidoroCave(g) -> int:
	if g.is_attainable(["_GLOVE", "_BRACELET"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Ruto_town.gml
static func can_traverse_Ruto_town(g) -> int:
	if g.sd("_Town_Rando_RutoB", "_Ruto") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0


## GENERATED from gml_Script_Rando_can_traverse_Saria_town.gml
static func can_traverse_Saria_town(g) -> int:
	if g.sd("_Town_Rando_SariaB", "_Saria") != "_Old_Kasuto" or g.is_attainable(["_CROSS"]):
		return 1
	return 0
