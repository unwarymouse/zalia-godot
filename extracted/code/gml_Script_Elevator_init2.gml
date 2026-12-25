var _exit_data = 0;
if (!is_undefined(dk_spawn))
{
    spawn_xl = (val(ds_map_find_value(g.dm_spawn, dk_spawn + "_x"), g.rm_clms >> 1) << 3) - ww_;
    spawn_yt = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_y"), g.rm_rows >> 1) << 3;
    set_xlyt(id, spawn_xl, spawn_yt);
    _exit_data = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_ExitData"));
}
facing_dir = 1;
dl_exit = ds_list_create();
ds_list_add(dl_exit, 0);
exit_dirs = 0;
if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_ExitData")))
{
    if (_exit_data == 0)
    {
        var _yt;
        if (global.pc.y < y)
        {
            _yt = find_row_solid(1, (x >> 3) << 3, y >> 3, -1, -1, yt >> 3);
            _yt = _yt << 3;
        }
        else
        {
            _yt = get_ground_y(x, yb, 1, yt);
            _yt -= hh;
        }
        spawn_yt = _yt;
        set_xlyt(id, spawn_xl, spawn_yt);
    }
    else
    {
        var _COUNT = string_length(_exit_data) >> 1;
        for (var _i = 0; _i < _COUNT; _i++)
        {
            var _exit = 0;
            var _exit_num = str_hex(string_copy(_exit_data, (_i << 1) + 1, 2));
            with (Exit)
            {
                if (exitNum != _exit_num)
                {
                    continue;
                }
                _exit = id;
                break;
            }
            if (!_exit)
            {
                continue;
            }
            exit_dirs |= (_exit.side & 15);
            ds_list_add(dl_exit, _exit);
            if (_exit == g.exit_enter)
            {
                var _xl = xl;
                var _yt = yt;
                var _OFFSET = 8;
                _OFFSET = 16;
                switch (_exit.side & 15)
                {
                    case 1:
                        _xl = (cam_xr_max() + _OFFSET) - ww;
                        break;
                    case 2:
                        _xl = cam_xl_min() - _OFFSET;
                        break;
                    case 4:
                        _yt = (cam_yb_max() + _OFFSET) - hh;
                        break;
                    case 8:
                        _yt = cam_yt_min() - _OFFSET;
                        break;
                }
                spawn_xl = _xl;
                spawn_yt = _yt;
                set_xlyt(id, spawn_xl, spawn_yt);
            }
        }
    }
}
if (g.exit_enter && !is_undefined(dk_spawn) && _exit_data == 0)
{
    var _i = 1;
    while (1)
    {
        var _exit_num_ = ds_map_find_value(g.dm_spawn, dk_spawn + "_Elevator" + "_Spawn" + "_Row" + "_Exit" + hex_str(_i++));
        if (is_undefined(_exit_num_))
        {
            break;
        }
        if (hex_str(g.exit_enter.exitNum) == _exit_num_)
        {
            var _spawn_row = ds_map_find_value(g.dm_spawn, dk_spawn + "_Elevator" + "_Spawn" + "_Row" + _exit_num_);
            if (!is_undefined(_spawn_row))
            {
                spawn_yt = _spawn_row << 3;
                set_xlyt(id, xl, spawn_yt);
                break;
            }
        }
    }
}
