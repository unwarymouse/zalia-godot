var _LOCATION_ID = argument[0];
var _ITEM_ID = "undefined";
if (argument_count > 1)
{
    _ITEM_ID = argument[1];
}
var _RM_NAME = string_copy(_LOCATION_ID, 1, string_length("_WestA_") + 2);
required_spell = 0;
switch (_LOCATION_ID)
{
    case "_TownA_5F01":
        if (Rando_can_reach_MorugeSwamp())
        {
            return 1;
        }
        break;
    case "_EastA_6301":
        if (Rando_can_reach_East() && Rando_is_attainable("_BOOTS"))
        {
            if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_RauruA"), "_Rauru")))
            {
                if (Rando_is_attainable("_RAFT") && Rando_can_traverse_NIslMtnPass())
                {
                    return 1;
                }
            }
        }
        break;
    case "_WestA_0001":
        if (QUEST_NUM == 2)
        {
            return 1;
        }
        break;
    case "_WestA_2C01":
        return 1;
        break;
    case "_WestA_2901":
        return 1;
        break;
    case "_WestA_2D01":
        return 1;
        break;
    case "_WestA_3F01":
        return 1;
        break;
    case "_WestA_2601":
        return 1;
        break;
    case "_WestA_3601":
        if (Rando_is_attainable("_CANDLE", "_FIRE"))
        {
            return 1;
        }
        break;
    case "_EastA_2001":
        if (Rando_is_attainable("_RAFT"))
        {
            return 1;
        }
        break;
    case "_WestA_FF01":
        if (Rando_is_qual_location("_Ruto") && Rando_can_traverse_Ruto_town())
        {
            if (Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_WestA_FA01":
        if (Rando_can_reach_RutoMtnRuins())
        {
            if (Rando_is_attainable("_JUMP") && Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_WestA_5A01":
        if (Rando_can_reach_MorugeSwamp() && Rando_is_attainable("_HAMMER"))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (Rando_is_attainable("_JUMP", "_FAIRY"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_WestA_3301":
        if (Rando_can_reach_MorugeSwamp())
        {
            return 1;
        }
        break;
    case "_WestA_1101":
        if (Rando_can_reach_MidoroField() && Rando_is_attainable("_HAMMER"))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 1 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_WestA_3401":
        if (Rando_can_reach_MidoroField())
        {
            return 1;
        }
        break;
    case "_WestA_2001":
        if (Rando_is_qual_location("_Saria"))
        {
            return 1;
        }
        break;
    case "_TownA_9001":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_SariaA"), "_Saria")))
        {
            if (_ITEM_ID != "_RFAIRY")
            {
                return 1;
            }
        }
        break;
    case "_WestA_3701":
        if (Rando_can_reach_Saria2())
        {
            return 1;
        }
        break;
    case "_WestA_5401":
        if (Rando_can_reach_Saria2())
        {
            if (Rando_is_attainable("_FIRE") && Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_DthMt_2401":
        if (Rando_can_reach_Z1Area())
        {
            if (Rando_is_attainable("_BOOTS"))
            {
                return 1;
            }
        }
        break;
    case "_DthMt_1501":
        if (Rando_can_reach_Z1Area())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_DthMt_1A01":
        if (Rando_can_reach_Z1Area())
        {
            if (Rando_is_attainable("_HAMMER"))
            {
                return 1;
            }
        }
        break;
    case "_DthMt_1101":
        if (Rando_can_reach_Z1Area())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_DthMt_0901":
        if (Rando_can_reach_Saria2() || Rando_can_reach_Z1Area())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (Rando_is_attainable("_JUMP", "_FAIRY"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_DthMt_2201":
        if (Rando_can_reach_Saria2() || Rando_can_reach_Z1Area())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (Rando_is_attainable("_JUMP", "_FAIRY"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_WestA_3801":
        if (Rando_can_reach_RoyalCemetery())
        {
            return 1;
        }
        break;
    case "_EastA_0701":
        if (Rando_can_reach_East() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_TownA_6E01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_NabooruA"), "_Nabooru")) && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_TownA_6F01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_MidoA"), "_Mido")) && Rando_is_attainable("_RFAIRY"))
        {
            return 1;
        }
        break;
    case "_TownA_8901":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_NabooruA"), "_Nabooru")))
        {
            return 1;
        }
        break;
    case "_EastA_1201":
        if (Rando_is_qual_location("_Nabooru") && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_EastA_6B01":
        if (Rando_can_reach_DaruniaField() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_EastA_3A01":
        if (Rando_can_reach_DaruniaField())
        {
            return 1;
        }
        break;
    case "_TownA_9101":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_DaruniaA"), "_Darunia")) && Rando_is_attainable("_STABDOWN"))
        {
            return 1;
        }
        break;
    case "_MazIs_0301":
        if (Rando_can_reach_MazeIsl())
        {
            return 1;
        }
        break;
    case "_MazIs_0401":
        if (Rando_can_reach_MazeIsl())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 1 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_MazIs_0A01":
        if (Rando_can_reach_MazeIsl() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_EastA_1601":
        if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_EastA_1501":
        if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_EastA_3401":
        if (Rando_can_reach_KasutoArea())
        {
            return 1;
        }
        break;
    case "_TownA_6801":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_New_KasutoA"), "_New_Kasuto")))
        {
            return 1;
        }
        break;
    case "_TownA_8801":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_New_KasutoA"), "_New_Kasuto")))
        {
            return 1;
        }
        break;
    case "_TownA_6A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_New_KasutoA"), "_New_Kasuto")) && Rando_is_attainable("_ENIGMA"))
        {
            return 1;
        }
        break;
    case "_TownA_6A02":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_New_KasutoA"), "_New_Kasuto")) && Rando_is_attainable("_ENIGMA") && Rando_is_attainable("_BRACELET"))
        {
            return 1;
        }
        break;
    case "_TownA_5C01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_Old_KasutoA"), "_Old_Kasuto")) && Rando_is_attainable("_CROSS"))
        {
            return 1;
        }
        break;
    case "_EastA_1F01":
        if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_CROSS") && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_WestA_6001":
        if (Rando_can_reach_RoyalCemetery() && Rando_is_attainable("_BOOK"))
        {
            var _return = 0;
            var _dk = "_Spell_Sequence01";
            var _spell_seq = ds_map_find_value(f.dm_quests, _dk);
            if (!is_undefined(_spell_seq))
            {
                _return = 1;
                _spell_seq = val(ds_map_find_value(dm_save_data, _dk), _spell_seq);
                var _count = string_length(_spell_seq) >> 1;
                for (var _i = 0; _i < _count; _i++)
                {
                    var _spell_name = string_copy(_spell_seq, (_i << 1) + 1, 2);
                    _spell_name = ds_map_find_value(g.dm_Spell, _spell_name + "_Name");
                    if (is_undefined(_spell_name) || !Rando_is_attainable(_spell_name))
                    {
                        _return = 0;
                        break;
                    }
                }
            }
            return _return;
        }
        break;
    case "_EastA_5101":
        if (Rando_can_reach_DaruniaField() && Rando_is_attainable("_BOOTS") && Rando_is_attainable("_BOOK") && Rando_is_attainable("_REFLECT"))
        {
            var _return = 0;
            var _dk = "_Spell_Sequence02";
            var _spell_seq = ds_map_find_value(f.dm_quests, _dk);
            if (!is_undefined(_spell_seq))
            {
                _return = 1;
                _spell_seq = val(ds_map_find_value(dm_save_data, _dk), _spell_seq);
                var _count = string_length(_spell_seq) >> 1;
                for (var _i = 0; _i < _count; _i++)
                {
                    var _spell_name = string_copy(_spell_seq, (_i << 1) + 1, 2);
                    _spell_name = ds_map_find_value(g.dm_Spell, _spell_name + "_Name");
                    if (is_undefined(_spell_name) || !Rando_is_attainable(_spell_name))
                    {
                        _return = 0;
                        break;
                    }
                }
            }
            return _return;
        }
        break;
    case "_DthMt_3001":
        if (Rando_can_reach_Z1Area() && Rando_is_attainable("_HAMMER"))
        {
            var _Bulblin_SPELL = val(ds_map_find_value(dm_save_data, "_Bulblin_Spell"));
            var _code_count = 0;
            _code_count += (Rando_is_attainable("_PROTECT") && _Bulblin_SPELL != "_PROTECT");
            _code_count += (Rando_is_attainable("_JUMP") && _Bulblin_SPELL != "_JUMP");
            _code_count += (Rando_is_attainable("_HEAL") && _Bulblin_SPELL != "_HEAL");
            _code_count += (Rando_is_attainable("_FIRE") && _Bulblin_SPELL != "_FIRE");
            _code_count += (Rando_is_attainable("_REFLECT") && _Bulblin_SPELL != "_REFLECT");
            _code_count += (Rando_is_attainable("_ENIGMA") && _Bulblin_SPELL != "_ENIGMA");
            _code_count += (Rando_is_attainable("_THUNDER") && _Bulblin_SPELL != "_THUNDER");
            if (_code_count >= 6)
            {
                return 1;
            }
        }
        break;
    case "_EastA_4801":
        if (Rando_is_qual_location_1a())
        {
            return 1;
        }
        break;
    case "_EastA_4A01":
        if (Rando_is_qual_location_1a())
        {
            return 1;
        }
        break;
    case "_WestA_0D01":
        if (Rando_can_reach_MidoroField())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 1 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_WestA_1A01":
        return 1;
        break;
    case "_WestA_1F01":
        if (Rando_can_reach_RoyalCemetery())
        {
            return 1;
        }
        break;
    case "_WestA_2902":
        if (Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_WestA_4201":
        if (Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_WestA_3C01":
        if (Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_WestA_2B01":
        return 1;
        break;
    case "_WestA_2E01":
        if (Rando_is_qual_location("_Saria"))
        {
            return 1;
        }
        break;
    case "_WestA_2F01":
        if (Rando_is_attainable("_RAFT"))
        {
            return 1;
        }
        break;
    case "_WestA_4401":
        if (Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_WestA_4501":
        if (Rando_can_reach_RoyalCemetery() || Rando_can_reach_Z1Area())
        {
            if (Rando_is_attainable("_BOOTS"))
            {
                return 1;
            }
        }
        break;
    case "_WestA_4701":
        if (Rando_can_reach_MidoroField())
        {
            return 1;
        }
        break;
    case "_WestA_4801":
        if (Rando_are_attainable("_STABDOWN", "_GLOVE") && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_WestA_4D01":
        if (Rando_can_reach_Saria2() && Rando_is_attainable("_FIRE") && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_WestA_5501":
        if (Rando_can_reach_Saria2() && Rando_is_attainable("_FIRE") && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_WestA_F401":
        if (Rando_can_reach_RutoMtnRuins() && Rando_is_attainable("_JUMP") && Rando_is_attainable("_CANDLE", "_FIRE"))
        {
            return 1;
        }
        break;
    case "_WestA_FE01":
        if (Rando_can_reach_RutoMtnRuins() && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_EastA_0A01":
        if (Rando_can_reach_East())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_EastA_0C01":
        if (Rando_can_reach_KasutoArea())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_EastA_1101":
        if (Rando_can_reach_DaruniaField() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_EastA_1C01":
        if (Rando_can_reach_DaruniaField())
        {
            return 1;
        }
        break;
    case "_EastA_2101":
        if (Rando_can_reach_East())
        {
            if (Rando_is_attainable("_HAMMER", "_BOOTS") && Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_EastA_2601":
        if (Rando_can_reach_East())
        {
            return 1;
        }
        break;
    case "_EastA_2C01":
        if (Rando_can_reach_KasutoArea())
        {
            return 1;
        }
        break;
    case "_EastA_3301":
        if (Rando_can_reach_KasutoArea())
        {
            return 1;
        }
        break;
    case "_EastA_3F01":
        if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_CROSS") && Rando_is_attainable("_JUMP", "_RFAIRY"))
        {
            return 1;
        }
        break;
    case "_EastA_5C01":
        if (Rando_is_qual_location("_Nabooru") && Rando_can_traverse_Nabooru_town())
        {
            if (Rando_can_get_in_NabooruWell())
            {
                if (_ITEM_ID != "_RFAIRY")
                {
                    return 1;
                }
            }
        }
        break;
    case "_EastA_5301":
        if (Rando_is_qual_location("_Nabooru") && Rando_can_traverse_Nabooru_town())
        {
            if (Rando_can_get_in_NabooruWell())
            {
                if (Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN") && Rando_is_attainable("_JUMP"))
                {
                    if (Rando_is_attainable("_JUMP", "_FAIRY"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_EastA_7601":
        if (Rando_can_reach_Dragmire() && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_EastA_9002":
        if (Rando_can_reach_Dragmire() && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_EastA_A801":
        if (Rando_is_qual_location("_Bulblin") && Rando_is_attainable("_HAMMER") && Rando_are_attainable("_BRACELET", "_JUMP", "_GLOVE"))
        {
            return 1;
        }
        break;
    case "_EastA_A802":
        if (Rando_is_qual_location(_RM_NAME + "01"))
        {
            return 1;
        }
        break;
    case "_EastA_A803":
        if (Rando_is_qual_location(_RM_NAME + "01"))
        {
            return 1;
        }
        break;
    case "_TownA_6101":
        if (Rando_is_qual_location(_RM_NAME + "_Spell") && Rando_is_attainable("_JUMP"))
        {
            return 1;
        }
        break;
    case "_TownA_6301":
        if (Rando_is_qual_location(_RM_NAME + "_Spell") && Rando_is_attainable("_FAIRY"))
        {
            return 1;
        }
        break;
    case "_TownA_6501":
        if (Rando_is_qual_location(_RM_NAME + "_Spell") && Rando_is_attainable("_FIRE"))
        {
            return 1;
        }
        break;
    case "_PalcA_0001":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Parapa_PalaceA"), "_Parapa_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Parapa_Palace"), 1)) >= 1)
            {
                return 1;
            }
        }
        break;
    case "_PalcA_0801":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Parapa_PalaceA"), "_Parapa_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Parapa_Palace"), 1)) >= 3)
            {
                return 1;
            }
        }
        break;
    case "_PalcA_0101":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Parapa_PalaceA"), "_Parapa_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                return 1;
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Parapa_Palace"), 1)) >= 1)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcA_0201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Parapa_PalaceA"), "_Parapa_Palace")))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 1 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    return 1;
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Parapa_Palace"), 1)) >= 1)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcA_0301":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Parapa_PalaceA"), "_Parapa_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                return 1;
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (string_pos("_KEY", _ITEM_ID) || string_pos("_PBAG", _ITEM_ID))
                {
                    return 1;
                }
                if (Rando_is_attainable("_FAIRY"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcB_0001":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_PalcB_1601":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcB_0601":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Midoro_Palace"), 2)) >= 4)
            {
                return 1;
            }
        }
        break;
    case "_PalcB_1501":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Midoro_Palace"), 2)) >= 1)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcB_0301":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                return 1;
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Midoro_Palace"), 2)) >= 1)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcB_0901":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                return 1;
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (string_pos("_KEY", _ITEM_ID) || string_pos("_PBAG", _ITEM_ID))
                {
                    return 1;
                }
                if (Rando_is_attainable("_FAIRY"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcB_0E01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    return 1;
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Midoro_Palace"), 2)) >= 1)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcB_1001":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Midoro_PalaceA"), "_Midoro_Palace")))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcC_0402":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_are_attainable("_STABDOWN", "_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcC_1201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 4)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcC_1301":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 4)
                {
                    if (Rando_is_attainable("_FAIRY"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcC_0702":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 3)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcC_0801":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE") && Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_PalcC_0C01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 4)
                {
                    if (Rando_is_attainable("_JUMP"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcC_0D01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 4)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcC_0401":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE") && Rando_are_attainable("_STABDOWN", "_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcC_0601":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcC_0701":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_are_attainable("_STABDOWN", "_GLOVE"))
                    {
                        return 1;
                    }
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 3)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcC_0A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_are_attainable("_STABDOWN", "_GLOVE"))
                    {
                        return 1;
                    }
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Island_Palace"), 3)) >= 3)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcD_0401":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_STABDOWN") || (!string_pos("_KEY", _ITEM_ID) && !string_pos("_PBAG", _ITEM_ID)))
            {
                return 1;
            }
        }
        break;
    case "_PalcD_0901":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                return 1;
            }
        }
        break;
    case "_PalcD_0F01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            return 1;
        }
        break;
    case "_PalcD_1001":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Maze_Island_Palace"), 4)) >= 6)
            {
                return 1;
            }
        }
        break;
    case "_PalcD_0102":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Maze_Island_Palace"), 4)) >= 4)
            {
                if (Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcD_0B01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Maze_Island_Palace"), 4)) >= 6)
            {
                if (Rando_is_attainable("_JUMP"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcD_0101":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_JUMP", "_FAIRY") && Rando_are_attainable("_GLOVE", "_JUMP", "_STABUP") && Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Maze_Island_Palace"), 4)) >= 4)
                {
                    if (Rando_is_attainable("_GLOVE"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcD_0201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") && Rando_are_attainable("_JUMP", "_STABUP", "_GLOVE"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_JUMP", "_FAIRY") && Rando_is_attainable("_GLOVE") && Rando_are_attainable("_JUMP", "_STABUP", "_GLOVE"))
                {
                    return 1;
                }
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Maze_Island_Palace"), 4)) >= 3)
                {
                    if (Rando_are_attainable("_JUMP", "_STABUP", "_GLOVE"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcD_0701":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_JUMP", "_FAIRY") && Rando_are_attainable("_GLOVE", "_JUMP", "_STABUP") && Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Maze_Island_Palace"), 4)) >= 4)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcD_0A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_JUMP", "_FAIRY"))
            {
                return 1;
            }
        }
        break;
    case "_PalcD_1101":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcD_1401":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Maze_Island_PalaceA"), "_Maze_Island_Palace")))
        {
            return 1;
        }
        break;
    case "_PalcE_0001":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_PalcE_0A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                return 1;
            }
        }
        break;
    case "_PalcE_0C01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 1)
                {
                    if (Rando_is_attainable("_JUMP"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcE_1A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 5)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcE_0B01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 4)
                {
                    if (Rando_are_attainable("_GLOVE", "_STABDOWN", "_STABUP"))
                    {
                        if (Rando_is_attainable("_JUMP") || _ITEM_ID != "_RFAIRY")
                        {
                            return 1;
                        }
                    }
                }
            }
        }
        break;
    case "_PalcE_1302":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 1)
                {
                    if (Rando_are_attainable("_GLOVE", "_STABDOWN", "_STABUP"))
                    {
                        if (Rando_is_attainable("_JUMP") || _ITEM_ID != "_RFAIRY")
                        {
                            return 1;
                        }
                    }
                }
            }
        }
        break;
    case "_PalcE_1201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 4)
                {
                    if (Rando_is_attainable("_JUMP"))
                    {
                        return 1;
                    }
                    if (Rando_is_attainable("_GLOVE") && _ITEM_ID != "_RFAIRY")
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcE_0201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                return 1;
            }
        }
        break;
    case "_PalcE_0801":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (!KeyLocations_WILL_RANDOMIZE && Rando_is_attainable("_JUMP", "_GLOVE"))
                {
                    return 1;
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 1)
                    {
                        if (Rando_is_attainable("_JUMP", "_GLOVE"))
                        {
                            return 1;
                        }
                    }
                }
            }
        }
        break;
    case "_PalcE_0F01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (!KeyLocations_WILL_RANDOMIZE && Rando_is_attainable("_JUMP"))
                {
                    return 1;
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 1)
                    {
                        if (Rando_is_attainable("_JUMP"))
                        {
                            return 1;
                        }
                    }
                }
            }
        }
        break;
    case "_PalcE_1301":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (!KeyLocations_WILL_RANDOMIZE && Rando_is_attainable("_JUMP"))
                {
                    return 1;
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 1)
                    {
                        if (Rando_is_attainable("_JUMP"))
                        {
                            return 1;
                        }
                    }
                }
            }
        }
        break;
    case "_PalcE_1D01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Palace_On_The_SeaA"), "_Palace_On_The_Sea")))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY"))
                    {
                        return 1;
                    }
                    if (Rando_is_attainable("_JUMP", "_GLOVE") && Rando_is_attainable("_JUMP"))
                    {
                        return 1;
                    }
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Palace_On_The_Sea"), 5)) >= 4)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcF_0102":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_BRACELET") && Rando_are_attainable("_STABUP", "_GLOVE"))
            {
                if (_ITEM_ID != "_RFAIRY")
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_0201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_are_attainable("_STABUP", "_GLOVE") && Rando_is_attainable("_JUMP"))
            {
                return 1;
            }
        }
        break;
    case "_PalcF_0801":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 5)
            {
                if (Rando_is_attainable("_GLOVE") && Rando_is_attainable("_JUMP") && Rando_is_attainable("_STABDOWN"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_0601":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 5)
            {
                if (Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_0A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 5)
            {
                return 1;
            }
        }
        break;
    case "_PalcF_0C01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 1)
            {
                return 1;
            }
        }
        break;
    case "_PalcF_1201":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 6)
            {
                if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_1302":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 1)
            {
                return 1;
            }
        }
        break;
    case "_PalcF_1702":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 4)
            {
                if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_1A01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 6)
            {
                if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_1C01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 6)
            {
                if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_STABDOWN") && Rando_is_attainable("_GLOVE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_0101":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_are_attainable("_BRACELET", "_STABUP", "_GLOVE"))
            {
                if (_ITEM_ID != "_RFAIRY")
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_0901":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_are_attainable("_BRACELET", "_STABUP", "_GLOVE"))
                {
                    return 1;
                }
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 1)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_0B01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (!KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY"))
                {
                    return 1;
                }
                if (Rando_are_attainable("_BRACELET", "_STABUP", "_GLOVE") && Rando_are_attainable("_FAIRY", "_JUMP"))
                {
                    return 1;
                }
            }
            if (KeyLocations_WILL_RANDOMIZE)
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 5)
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcF_1301":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (string_pos("_KEY", _ITEM_ID) || string_pos("_PBAG", _ITEM_ID))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_are_attainable("_BRACELET", "_STABUP", "_GLOVE"))
                    {
                        return 1;
                    }
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 1)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcF_1701":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_GLOVE"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_are_attainable("_BRACELET", "_STABUP", "_GLOVE"))
                    {
                        return 1;
                    }
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 4)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcF_1F01":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
        {
            if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                if (!KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_are_attainable("_BRACELET", "_STABUP", "_GLOVE"))
                    {
                        return 1;
                    }
                }
                if (KeyLocations_WILL_RANDOMIZE)
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 4)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_PalcG_0401":
        if (Rando_can_get_inside_P7())
        {
            return 1;
        }
        break;
    case "_PalcG_0B01":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_2901":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_2903":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_2902":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_JUMP"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABUP"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcG_2D01":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_GLOVE") && Rando_are_attainable("_FAIRY", "_JUMP"))
            {
                return 1;
            }
            if (Rando_is_attainable("_ALLKEY"))
            {
                if (Rando_is_attainable("_JUMP"))
                {
                    return 1;
                }
                if (Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABUP"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_PalcG_2D02":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_2F01":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_3001":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_3A01":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_PalcG_3C01":
        var _dungeon_name1 = val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Great_PalaceA"), "_Great_Palace");
        if (Rando_is_qual_location(_dungeon_name1))
        {
            if (_dungeon_name1 == "_Island_Palace")
            {
                if (Rando_is_attainable("_JUMP"))
                {
                    return 1;
                }
            }
            else
            {
                return 1;
            }
        }
        break;
    case "_PalcG_4201":
        if (Rando_can_get_inside_P7())
        {
            if (Rando_is_attainable("_ALLKEY") && Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        break;
    case "_Parapa_Palace":
        return 1;
        break;
    case "_Midoro_Palace":
        if (Rando_can_reach_MidoroField())
        {
            return 1;
        }
        break;
    case "_Island_Palace":
        if (Rando_can_reach_RoyalCemetery())
        {
            if (Rando_are_attainable("_FAIRY", "_JUMP"))
            {
                if (ItemLocations_DARKROOM_DIFFICULTY >= 1 || Rando_is_attainable("_CANDLE", "_FIRE"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_Maze_Island_Palace":
        if (Rando_can_reach_MazeIsl())
        {
            return 1;
        }
        break;
    case "_Palace_On_The_Sea":
        if (Rando_can_reach_East() && Rando_is_attainable("_BOOTS"))
        {
            return 1;
        }
        break;
    case "_Three_Eye_Rock_Palace":
        if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_FLUTE"))
        {
            return 1;
        }
        break;
    case "_Great_Palace":
        if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_CROSS") && Rando_is_attainable("_JUMP", "_FAIRY"))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                return 1;
            }
        }
        break;
    case "_Dragmire_Tower":
        if (Rando_is_qual_location("_Bulblin") && Rando_is_attainable("_MASK"))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (Rando_is_attainable("_JUMP") && Rando_is_attainable("_STABDOWN"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_TownA_60_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_RauruA"), "_Rauru")))
        {
            return 1;
        }
        break;
    case "_TownA_61_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_RutoA"), "_Ruto")) && Rando_is_attainable("_TROPHY"))
        {
            return 1;
        }
        break;
    case "_TownA_62_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_SariaA"), "_Saria")) && Rando_is_attainable("_MIRROR"))
        {
            return 1;
        }
        break;
    case "_TownA_63_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_MidoA"), "_Mido")) && Rando_is_attainable("_FLOWER"))
        {
            return 1;
        }
        break;
    case "_TownA_65_Spell":
        if (Rando_is_qual_location("_Nabooru") && Rando_can_traverse_Nabooru_town())
        {
            if (Rando_can_get_in_NabooruWell() && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN") && Rando_is_attainable("_JUMP"))
            {
                if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_NabooruA"), "_Nabooru")))
                {
                    return 1;
                }
            }
        }
        break;
    case "_TownA_66_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_DaruniaA"), "_Darunia")) && Rando_is_attainable("_CHILD"))
        {
            return 1;
        }
        break;
    case "_TownA_69_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_New_KasutoA"), "_New_Kasuto")))
        {
            return 1;
        }
        break;
    case "_TownA_6B_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_Old_KasutoA"), "_Old_Kasuto")) && Rando_is_attainable("_CROSS"))
        {
            return 1;
        }
        break;
    case "_TownB_60_Spell":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_BulblinA"), "_Bulblin")) && Rando_is_attainable("_MASK"))
        {
            return 1;
        }
        break;
    case "_Rauru":
        return 1;
        break;
    case "_Ruto":
        return 1;
        break;
    case "_Saria":
        var _can_reach_Midoro_area = 0;
        switch (global.Rando_RauruPass_VER)
        {
            case 1:
                if (Rando_can_traverse_RauruPass() || Rando_can_traverse_RauruToMidoroCave() || Rando_can_traverse_JUMPCave())
                {
                    _can_reach_Midoro_area = 1;
                }
                break;
            case 2:
                if (Rando_can_traverse_RauruPass() || Rando_can_traverse_RauruToMidoroCave() || Rando_can_traverse_JUMPCave())
                {
                    _can_reach_Midoro_area = 1;
                }
                break;
            case 3:
                if (Rando_can_traverse_RauruPass() || Rando_can_traverse_JUMPCave())
                {
                    _can_reach_Midoro_area = 1;
                }
                break;
        }
        if (_can_reach_Midoro_area)
        {
            return 1;
        }
        if (Rando_is_attainable("_FIRE") || (Rando_is_attainable("_RAFT") && Rando_can_traverse_NIslMtnPass()))
        {
            if (Rando_can_traverse_Mido_town() && Rando_can_fast_travel_MidoToSaria())
            {
                return 1;
            }
            if (Rando_is_attainable("_HAMMER"))
            {
                return 1;
            }
            if (Rando_can_get_from_RoyalCemeteryToZ1Area() && Rando_can_traverse_DeathMtn() && Rando_can_cross_SariaBridge())
            {
                return 1;
            }
        }
        break;
    case "_Mido":
        var _can_reach_Midoro_area = 0;
        switch (global.Rando_RauruPass_VER)
        {
            case 1:
                if (Rando_can_traverse_RauruPass() || Rando_can_traverse_RauruToMidoroCave() || Rando_can_traverse_JUMPCave())
                {
                    _can_reach_Midoro_area = 1;
                }
                break;
            case 2:
                if (Rando_can_traverse_RauruPass() || Rando_can_traverse_RauruToMidoroCave() || Rando_can_traverse_JUMPCave())
                {
                    _can_reach_Midoro_area = 1;
                }
                break;
            case 3:
                if (Rando_can_traverse_RauruPass() || Rando_can_traverse_JUMPCave())
                {
                    _can_reach_Midoro_area = 1;
                }
                break;
        }
        if (_can_reach_Midoro_area)
        {
            if (Rando_is_attainable("_HAMMER"))
            {
                return 1;
            }
            if (Rando_can_traverse_Saria_town() && Rando_can_cross_SariaBridge() && Rando_can_traverse_DeathMtn())
            {
                return 1;
            }
        }
        if (Rando_is_attainable("_FIRE") || (Rando_is_attainable("_RAFT") && Rando_can_traverse_NIslMtnPass()))
        {
            return 1;
        }
        break;
    case "_Nabooru":
        if (Rando_can_reach_East())
        {
            return 1;
        }
        break;
    case "_Darunia":
        if (Rando_can_reach_DaruniaField())
        {
            return 1;
        }
        break;
    case "_New_Kasuto":
        if (Rando_can_reach_East())
        {
            if (Rando_are_attainable("_BOOTS", "_BRACELET"))
            {
                if (Rando_is_attainable("_HAMMER"))
                {
                    return 1;
                }
            }
            if (Rando_is_attainable("_FLUTE"))
            {
                if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
                {
                    if (Rando_is_attainable("_HAMMER"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_Old_Kasuto":
        if (Rando_can_reach_KasutoArea())
        {
            return 1;
        }
        break;
    case "_Bulblin":
        if (Rando_can_reach_Dragmire())
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (Rando_is_attainable("_JUMP") && Rando_is_attainable("_BRACELET"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_STABDOWN":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_MidoA"), "_Mido")) && Rando_is_attainable("_JUMP", "_FAIRY"))
        {
            if (QUEST_NUM == 1 || Rando_is_attainable("_GLOVE"))
            {
                return 1;
            }
        }
        if (Rando_is_qual_location("_Great_Palace"))
        {
            return 1;
        }
        break;
    case "_STABUP":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_DaruniaA"), "_Darunia")))
        {
            if (Rando_is_attainable("_JUMP") || Rando_is_attainable("_STABDOWN"))
            {
                return 1;
            }
        }
        break;
}
return 0;
