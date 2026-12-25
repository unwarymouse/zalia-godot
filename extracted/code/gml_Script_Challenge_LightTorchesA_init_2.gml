var _dl_torches = ds_list_create();
var _count1 = 1;
var _dk = dk_spawn + "_Data" + hex_str(_count1++);
while (!is_undefined(ds_map_find_value(g.dm_spawn, _dk)))
{
    var _obj = ds_map_find_value(g.dm_spawn, _dk);
    _dk = dk_spawn + "_Data" + hex_str(_count1++);
    var _data = ds_map_find_value(g.dm_spawn, _dk);
    var _count2 = string_length(_data) div 6;
    for (var j = 0; j < _count2; j++)
    {
        var _ver = str_hex(string_copy(_data, (j * 6) + 1, 2));
        var _x = str_hex(string_copy(_data, (j * 6) + 5, 2)) << 3;
        var _y = str_hex(string_copy(_data, (j * 6) + 3, 2)) << 3;
        ds_list_add(_dl_torches, GameObject_create(_x, _y, _obj, _ver));
    }
    _dk = dk_spawn + "_Data" + hex_str(_count1++);
}
_count1 = ds_list_size(_dl_torches);
ds_grid_resize(dg_torches, _count1, ds_grid_height(dg_torches));
ds_grid_clear(dg_torches, 0);
for (var i = 0; i < _count1; i++)
{
    ds_grid_set(dg_torches, i, 0, ds_list_find_value(_dl_torches, i));
}
ds_list_destroy(_dl_torches);
_dl_torches = undefined;
switch (ver)
{
    case 1:
        if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
        {
            var i = ds_grid_width(dg_torches) - 1;
            while (i >= 0)
            {
                ds_grid_set(dg_torches, i, 1, 1);
                ds_grid_get(dg_torches, i, 0).is_lit = ds_grid_get(dg_torches, i, 1);
                i--;
            }
            sub_state = SUB_STATE_CMPL_1;
        }
        else
        {
            with (GameObject_create(x, y, 198, 3))
            {
                other.locked_door = id;
            }
        }
        break;
    case 2:
        break;
    case 3:
        break;
}
