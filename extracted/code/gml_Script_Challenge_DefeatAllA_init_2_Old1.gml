var _dl_dk_spawn = ds_list_create();
var _PRXM_CNT = val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(g.rm_name, "_PRXM", -1)));
var _PRIO_CNT = val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(g.rm_name, "_PRIO", -1)));
var i = (_PRXM_CNT + _PRIO_CNT) - 1;
while (i >= 0)
{
    for (var j = 0; j < 2; j++)
    {
        var _dk;
        if (j)
        {
            _dk = get_spawn_datakey(g.rm_name, "_PRIO", i);
        }
        else
        {
            _dk = get_spawn_datakey(g.rm_name, "_PRXM", i);
        }
        _obj = ds_map_find_value(g.dm_spawn, _dk + "_obj_idx");
        if (!is_undefined(_obj) && is_ancestor(_obj, 23))
        {
            ds_list_add(_dl_dk_spawn, _dk);
        }
    }
    i--;
}
ds_grid_resize(dg_status, ds_list_size(_dl_dk_spawn), ds_grid_height(dg_status));
ds_grid_clear(dg_status, 0);
i = ds_grid_width(dg_status) - 1;
while (i >= 0)
{
    var _dk = ds_list_find_value(_dl_dk_spawn, i);
    ds_grid_set(dg_status, i, 1, _dk);
    ds_grid_set(dg_status, i, 3, val(ds_map_find_value(f.dm_quests, "_Defeated_" + _dk)));
    with (GOB1)
    {
        if (dk_spawn == _dk)
        {
            ds_grid_set(other.dg_status, i, 2, 1);
            ds_grid_set(other.dg_status, i, 0, id);
            break;
        }
    }
    i--;
}
ds_list_destroy(_dl_dk_spawn);
_dl_dk_spawn = undefined;
switch (ver)
{
    case 1:
        if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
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
