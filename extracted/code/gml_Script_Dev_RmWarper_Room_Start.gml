state = STATE_IDLE;
timer = 0;
area_idx = 0;
rm_id = 0;
ExitID = 0;
exit_idx = 0;
if (g.room_type == "A")
{
    var _SCENE_NAME = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Scene" + "_Name"), g.rm_name);
    var _AREA_NAME = string_copy(_SCENE_NAME, 1, string_length("_WestA_"));
    var _RM_NUM = str_hex(string_copy(_SCENE_NAME, string_length("_WestA_") + 1, 2));
    area_idx = ds_list_find_index(g.dl_AREA_NAME, _AREA_NAME);
    rm_id = _RM_NUM;
    if (!is_undefined(g.exit_enter) && instance_exists(g.exit_enter))
    {
        ExitID = g.exit_enter.exitNum;
    }
    else
    {
        with (Exit)
        {
            ExitID = exitNum;
            break;
        }
    }
    exit_idx = bitNum((ExitID & 255) >> 4);
    exit_idx = (exit_idx << 4) | (ExitID & 15);
}
