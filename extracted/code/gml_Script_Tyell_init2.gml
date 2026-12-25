with (TyellManager)
{
    other.AGRO_DIST = AGRO_DIST;
}
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
if (!is_undefined(_spawn_datakey))
{
    var _dk = "_Data01";
    for (_i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos(_dk, _val);
            if (_pos)
            {
                _pos += string_length(_dk);
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                DEPTH_BG = real(_val);
                break;
            }
        }
    }
}
var _ts = 7;
ds_grid_set(dg_anim, 0, 0, 1);
ds_grid_set(dg_anim, 0, 1, _ts);
ds_grid_set(dg_anim, 0, 2, "90919293");
ds_grid_set(dg_anim, 1, 0, 8);
ds_grid_set(dg_anim, 1, 1, _ts);
ds_grid_set(dg_anim, 1, 2, "94959697");
ds_grid_set(dg_anim, 2, 0, 8);
ds_grid_set(dg_anim, 2, 1, _ts);
ds_grid_set(dg_anim, 2, 2, "4F4F5F5F");
ds_grid_set(dg_anim, 3, 0, 1);
ds_grid_set(dg_anim, 3, 1, 0);
ds_grid_set(dg_anim, 3, 2, 0);
var _i = ds_grid_width(dg_anim) - 1;
while (_i >= 0)
{
    if (ds_grid_get(dg_anim, _i, 2) == 0)
    {
    }
    else
    {
        var _data = ds_grid_get(dg_anim, _i, 2);
        ds_grid_set(dg_anim, _i, 2, 0);
        var _j = (string_length(_data) >> 1) - 1;
        while (_j >= 0)
        {
            ds_grid_set(dg_anim, _i, 2, ds_grid_get(dg_anim, _i, 2) | (str_hex(string_copy(_data, (_j << 1) + 1, 2)) << (_j << 3)));
            _j--;
        }
    }
    _i--;
}
_ts = 7;
var _tsrc = 0;
var _x = 0;
var _y = 0;
var _HIDDEN = 1;
for (_i = 0; _i < 4; _i++)
{
    _tsrc = (ds_grid_get(dg_anim, 0, 2) >> (_i << 3)) & 255;
    _x = xl + ((_i & 1) << 3);
    _y = yt + ((_i > 1) << 3);
    tile_change_1a(DEPTH_BG, _x, _y, _ts, _tsrc, 1, UNIQUE, _HIDDEN);
}
timer = IDL1_DUR;
