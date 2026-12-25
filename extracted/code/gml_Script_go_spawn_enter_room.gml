var _str = "go_spawn_enter_room(),  ";
_str += "gob spawn count: _PRXM $";
_str += hex_str(val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(g.rm_name, "_PRXM", -1))));
_str += ", _PRIO $";
_str += hex_str(val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(g.rm_name, "_PRIO", -1))));
show_debug_message(_str);
global.pc.state = global.pc.state_SPAWN;
go_spawn_priorities();
update_go_spawn_1b(1);
if (g.mod_SAFE_ENCOUNTER_ENEMIES && irandom(1))
{
    var _ENC_TYPES = rm_get_encounter_types(g.rm_name);
    if (!_ENC_TYPES || _ENC_TYPES & g.ENC_FARY)
    {
        exit;
    }
    with (GOB1)
    {
        if (state == state_NORMAL)
        {
            exit;
        }
    }
    if (!is_safe_encounter_rm())
    {
        exit;
    }
    var _DIR = sign_(global.pc.x < g.rm_w_);
    var _DIST1 = abs(global.pc.x - g.rm_w_) + g.rm_w_;
    var _DIST2 = 24;
    var _COUNT = irandom(1) + 1;
    for (var _i = 0; _i < _COUNT; _i++)
    {
        var _x = max(irandom(_DIST1 >> 3), 8);
        _x = global.pc.x + ((_x << 3) * _DIR);
        _x = clamp(_x, _DIST2, g.rm_w - _DIST2);
        var _y = g.rm_rows - 32;
        _y += 16;
        _y = _y << 3;
        _y = get_ground_y(_x, _y, 1, _y);
        _y -= 16;
        with (GameObject_create(_x, _y, 52, irandom(1) + 1))
        {
            var _clm = x >> 3;
            var _row = (yb - 4) >> 3;
            if ((ds_grid_get(global.dg_solid, _clm, _row) & 255) == 1)
            {
                _y = _row << 3;
                _y = get_ground_y(x, _y, -1, _y);
                set_xy(id, x, _y - hh_);
            }
        }
    }
}
