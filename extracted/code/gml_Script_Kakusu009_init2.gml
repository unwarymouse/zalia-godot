abilities = 0;
body_type = 2;
eyes_type = 0;
sequence_idx = 0;
dg_sequence = ds_grid_create(0, 3);
var _DATA = undefined;
if (!is_undefined(dk_spawn))
{
    _DATA = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01");
    for (var _i = 1; _i <= 15; _i++)
    {
        _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            _pos = string_pos("_Locations", _val);
            if (_pos)
            {
                _pos += string_length("_Locations");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                _DATA = _val;
                break;
            }
        }
    }
}
if (!is_undefined(_DATA))
{
    var _rc = 0;
    var _COUNT = string_length(_DATA) >> 2;
    ds_grid_resize(dg_sequence, _COUNT, ds_grid_height(dg_sequence));
    for (var _i = 0; _i < _COUNT; _i++)
    {
        _rc = str_hex(string_copy(_DATA, (_i << 2) + 1, 4));
        ds_grid_set(dg_sequence, _i, 1, ((_rc >> 0) & 255) << 3);
        ds_grid_set(dg_sequence, _i, 2, ((_rc >> 8) & 255) << 3);
    }
}
else
{
    ds_grid_resize(dg_sequence, 1, ds_grid_height(dg_sequence));
    ds_grid_set(dg_sequence, 0, 1, (g.rm_w_ >> 3) << 3);
    ds_grid_set(dg_sequence, 0, 2, (g.rm_h_ >> 3) << 3);
}
spawn_xl = ds_grid_get(dg_sequence, 0, 1);
spawn_yt = ds_grid_get(dg_sequence, 0, 2);
set_xy(id, spawn_xl, spawn_yt);
Kakusu_init2();
