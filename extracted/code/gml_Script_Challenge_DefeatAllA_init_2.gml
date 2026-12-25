var _COMPLETE = val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete"));
var _dl_inst = ds_list_create();
var _count1 = 1;
var _dk = dk_spawn + "_Data" + hex_str(_count1++);
while (!is_undefined(ds_map_find_value(g.dm_spawn, _dk)))
{
    var _obj = ds_map_find_value(g.dm_spawn, _dk);
    _dk = dk_spawn + "_Data" + hex_str(_count1++);
    var _data = ds_map_find_value(g.dm_spawn, _dk);
    var _count2 = string_length(_data) div 6;
    for (var _j = 0; _j < _count2; _j++)
    {
        var _ver = str_hex(string_copy(_data, (_j * 6) + 1, 2));
        if (!_COMPLETE || isVal(ds_map_find_value(g.dm_go_prop, object_get_name(_obj) + hex_str(_ver) + "_Respawn"), 1, 3, 4))
        {
            var _x = str_hex(string_copy(_data, (_j * 6) + 5, 2)) << 3;
            var _y = str_hex(string_copy(_data, (_j * 6) + 3, 2)) << 3;
            ds_list_add(_dl_inst, GameObject_create(_x, _y, _obj, _ver));
        }
    }
    _dk = dk_spawn + "_Data" + hex_str(_count1++);
}
_count1 = ds_list_size(_dl_inst);
ds_grid_resize(dg_status, _count1, ds_grid_height(dg_status));
ds_grid_clear(dg_status, 0);
for (var _i = 0; _i < _count1; _i++)
{
    ds_grid_set(dg_status, _i, 0, ds_list_find_value(_dl_inst, _i));
    ds_grid_set(dg_status, _i, 1, 1);
}
ds_list_destroy(_dl_inst);
_dl_inst = undefined;
switch (ver)
{
    case 1:
        if (_COMPLETE)
        {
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
