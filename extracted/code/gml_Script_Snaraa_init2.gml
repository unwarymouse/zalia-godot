if ((ds_grid_get(global.dg_solid, (xl >> 3) - 1, yt >> 3) & 255) == 1)
{
    facing_dir = 1;
}
else
{
    facing_dir = -1;
}
if (facing_dir)
{
    path_dir = 1;
}
else
{
    path_dir = 2;
}
path_dist = Snaraa_update_1(x >> 3);
Snaraa_update_2();
timer = 64;
if (!is_undefined(dk_spawn))
{
    for (var _i = 1; _i <= 16; _i++)
    {
        var _data = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (is_undefined(_data))
        {
            break;
        }
        var _datakey = "_AgroDistance";
        var _pos = string_pos(_datakey, _data);
        if (_pos)
        {
            _pos += string_length(_datakey);
            agro_distance = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
            break;
        }
    }
}
