var _i = 1;
STATE_IDLE = _i++;
STATE_CHANGING1 = _i++;
STATE_CHANGING2 = _i++;
STATE_CHANGING3 = _i++;
STATE_INCOMPLETE = _i++;
STATE_COMPLETE1 = _i++;
STATE_COMPLETE2 = _i++;
STATE_COMPLETE = _i++;
sub_state = STATE_IDLE;
DUR_DELAY1 = 64;
DUR_DELAY2 = 32;
DUR_DELAY3 = 16;
var _DEPTH = -26;
with (SwchB)
{
    _DEPTH = depth;
    break;
}
with (PushA)
{
    _DEPTH = depth;
    break;
}
with (SwchB)
{
    GO_depth_init(_DEPTH + 1);
}
complete = 0;
switch (ver)
{
    case 1:
        locked_door = -4;
        if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
        {
            complete = 1;
            with (SwchB)
            {
                complete = 1;
            }
            sub_state = STATE_COMPLETE;
        }
        else
        {
            complete = 0;
            locked_door = GameObject_create(x, y, 198, 3);
        }
        break;
    case 2:
        complete = 0;
        Blocks_COUNT_X = 2;
        Blocks_COUNT_Y = 2;
        Blocks_DEPTH = 176;
        Blocks_TSRC = "EEEFFEFF";
        Blocks_SND_CHANGE = get_audio_theme_track("_BlockBreak");
        Challenge_SwitchB_update_1a(!complete);
        break;
    case 3:
        break;
    case 4:
        Water_TSRC1 = 240;
        Water_TSRC2 = 248;
        Water_surf1 = -1;
        Water_dm = ds_map_create();
        _i = ds_list_size(g.dl_TILE_DEPTH_NAMES) - 1;
        while (_i >= 0)
        {
            var _datakey0 = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i);
            _depth = ds_map_find_value(g.dm_TILE_DEPTH, _datakey0);
            var _layer_name = ds_map_find_value(g.dm_tile_file, _datakey0 + "_Depth" + "_Layer" + "_Name");
            if (!is_undefined(_depth) && !is_undefined(_layer_name) && string_pos("LIQUID_03", _layer_name))
            {
                GO_depth_init(_depth - 1);
                ds_map_set(Water_dm, "_Depth", _depth);
                break;
            }
            _i--;
        }
        var _depth = ds_map_find_value(Water_dm, "_Depth");
        if (!is_undefined(_depth))
        {
            var _XL = 0;
            var _CLMS0 = g.rm_clms;
            var _ROWS0, _YT;
            if (g.view_lock_rm & 12 && g.view_y_page_min == g.view_y_page_max)
            {
                _ROWS0 = 32;
                _YT = (g.view_y_page_max * 32) << 3;
            }
            else
            {
                _ROWS0 = g.rm_rows;
                _YT = 0;
            }
            for (_i = 0; _i < _CLMS0; _i++)
            {
                var _num = 0;
                var _datakey0, _k;
                for (var _j = 0; _j < _ROWS0; _j++)
                {
                    var _x = _XL + (_i << 3);
                    var _y = _YT + (_j << 3);
                    var _tile_id = tile_layer_find(_depth, _x, _y);
                    if (_tile_id != -1)
                    {
                        if (!_num)
                        {
                            _datakey0 = "_Waterfall_Count";
                            _num = val(ds_map_find_value(Water_dm, _datakey0)) + 1;
                            ds_map_set(Water_dm, _datakey0, _num);
                            _datakey0 = "_Waterfall" + hex_str(_num);
                            ds_map_set(Water_dm, _datakey0 + "_Surface", -1);
                            ds_map_set(Water_dm, _datakey0 + "_XL", _x);
                            ds_map_set(Water_dm, _datakey0 + "_YT", _y);
                            ds_map_set(Water_dm, _datakey0 + "_Clms", 1);
                            _k = _i + 1;
                            while (_k < _CLMS0)
                            {
                                _x = _XL + (_k << 3);
                                _tile_id = tile_layer_find(_depth, _x, _y);
                                if (_tile_id == -1)
                                {
                                    ds_map_set(Water_dm, _datakey0 + "_Clms", _k - _i);
                                    break;
                                }
                                _k++;
                            }
                        }
                        ds_map_set(Water_dm, _datakey0 + "_Rows", val(ds_map_find_value(Water_dm, _datakey0 + "_Rows")) + 1);
                    }
                }
                if (_num)
                {
                    ds_map_set(Water_dm, _datakey0 + "_Active", 1);
                    ds_map_set(Water_dm, _datakey0 + "_Width", val(ds_map_find_value(Water_dm, _datakey0 + "_Clms")) << 3);
                    ds_map_set(Water_dm, _datakey0 + "_Height", val(ds_map_find_value(Water_dm, _datakey0 + "_Rows")) << 3);
                    ds_map_set(Water_dm, _datakey0 + "_Current" + "_Width", val(ds_map_find_value(Water_dm, _datakey0 + "_Width")));
                    ds_map_set(Water_dm, _datakey0 + "_Current" + "_Height", val(ds_map_find_value(Water_dm, _datakey0 + "_Height")));
                    ds_map_set(Water_dm, _datakey0 + "_Current" + "_XL", val(ds_map_find_value(Water_dm, _datakey0 + "_XL")));
                    ds_map_set(Water_dm, _datakey0 + "_Current" + "_YT", val(ds_map_find_value(Water_dm, _datakey0 + "_YT")));
                    _i = _k;
                }
            }
            tile_layer_delete(_depth);
        }
        break;
}
