var _x = 0;
var _y = 0;
var _state = 0;
var _pi = -1;
var _ver = 0;
var _init = 0;
var _inst = -4;
var _i = ds_list_size(g.dl_niao) - 1;
for (; _i >= 0; _i--)
{
    if (!is_undefined(ds_list_find_value(g.dl_niao, _i)) && instance_exists(ds_list_find_value(g.dl_niao, _i)))
    {
        instance_destroy(ds_list_find_value(g.dl_niao, _i));
    }
    ds_list_set(g.dl_niao, _i, -4);
    var _dk = g.rm_name + "_NIAO" + string(_i);
    var _data = ds_map_find_value(g.dm_rm, _dk + "_xy");
    if (!is_undefined(_data))
    {
        _x = ((_data >> 0) & 255) << 3;
        _y = (_data >> 8) & 255;
        if (g.view_lock_rm & 12)
        {
            _y = (g.rm_rows - 32) + _y;
        }
        _y = _y << 3;
        _ver = ds_map_find_value(g.dm_rm, _dk + "_version");
        _init = ds_map_find_value(g.dm_rm, _dk + "_init");
        _pi = ds_map_find_value(g.dm_rm, _dk + "_pal_idx");
        _state = 1;
    }
    else
    {
        continue;
    }
    _inst = NIAO_create(_x, _y, _ver, _init, _dk);
    if (!is_undefined(_inst) && _inst != -4 && instance_exists(_inst))
    {
        with (_inst)
        {
            state = _state;
            ds_list_set(g.dl_niao, _i, id);
            if (state && !is_undefined(_pi) && _pi + 1)
            {
                GO_init_palidx(_pi);
            }
        }
    }
}
