var _DUNGEON_NAME = argument0;
switch (_DUNGEON_NAME)
{
    case "_Parapa_Palace":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _DUNGEON_NAME + "A"), _DUNGEON_NAME)))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _DUNGEON_NAME), 1)) >= 3)
                {
                    return 1;
                }
            }
        }
        break;
    case "_Midoro_Palace":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _DUNGEON_NAME + "A"), _DUNGEON_NAME)))
        {
            if (Rando_is_attainable("_GLOVE"))
            {
                if (ItemLocations_DARKROOM_DIFFICULTY >= 2 || Rando_is_attainable("_CANDLE", "_FIRE"))
                {
                    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _DUNGEON_NAME), 2)) >= 4)
                    {
                        return 1;
                    }
                }
            }
        }
        break;
    case "_Island_Palace":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _DUNGEON_NAME + "A"), _DUNGEON_NAME)))
        {
            if (Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _DUNGEON_NAME), 3)) >= 4)
                {
                    return 1;
                }
            }
        }
        break;
    case "_Maze_Island_Palace":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _DUNGEON_NAME + "A"), _DUNGEON_NAME)))
        {
            if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _DUNGEON_NAME), 4)) >= 6)
            {
                if (Rando_is_attainable("_REFLECT"))
                {
                    return 1;
                }
            }
        }
        break;
    case "_Palace_On_The_Sea":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _DUNGEON_NAME + "A"), _DUNGEON_NAME)))
        {
            if (Rando_is_attainable("_FAIRY"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _DUNGEON_NAME), 5)) >= 5)
                {
                    return 1;
                }
            }
        }
        break;
    case "_Three_Eye_Rock_Palace":
        if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _DUNGEON_NAME + "A"), _DUNGEON_NAME)))
        {
            if (Rando_is_attainable("_GLOVE") && Rando_are_attainable("_JUMP", "_STABDOWN"))
            {
                if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _DUNGEON_NAME), 6)) >= 6)
                {
                    if (Rando_is_attainable("_FAIRY"))
                    {
                        return 1;
                    }
                }
            }
        }
        break;
}
return 0;
