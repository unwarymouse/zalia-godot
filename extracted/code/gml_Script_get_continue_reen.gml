with (g)
{
    if (mod_ContinueFrom)
    {
        if (mod_ContinueFrom & mod_ContinueFrom_DNGN && coming_from != coming_from_FILE)
        {
            var _DATAKEY = val(ds_map_find_value(dm_room_history, "_Last_RmA_Datakey"), "undefined");
            var _RM_NAME = val(ds_map_find_value(dm_room_history, _DATAKEY + "_RmName"), "_WestA_00");
            var _dungeon_num = get_dungeon_num(_RM_NAME);
            if (_dungeon_num)
            {
                var _exit_name = val(ds_map_find_value(dm_rm, get_dk_dungeon_entrance(_dungeon_num)), "_WestA_0000");
                _exit_name = val(ds_map_find_value(f.dm_rando, _RM_NAME + "_Dungeon" + "_Entrance"), _exit_name);
                return _exit_name;
            }
        }
        if (mod_ContinueFrom & (mod_ContinueFrom_TWN1 | mod_ContinueFrom_TWN2))
        {
            return val(ds_map_find_value(dm_town, "_Continue_Exit_Town_Num" + hex_str(f.cont_run_town_num)), "_WestA_0000");
        }
    }
}
return "_WestA_0000";
