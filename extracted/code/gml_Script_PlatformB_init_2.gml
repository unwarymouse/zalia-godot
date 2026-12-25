if (!is_undefined(dk_spawn))
{
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx")))
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx");
        if (_val + 1)
        {
            GO_init_palidx(_val);
        }
        palidx_permut = 4;
    }
    hspd_dir = sign(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction")));
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Path")))
    {
        _path = ds_map_find_value(g.dm_spawn, dk_spawn + "_Path");
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Start")))
    {
        _start = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Start"));
    }
}
hspd1 = 8;
hspd = (hspd1 * hspd_dir) & 255;
switch (ver)
{
    case 1:
        GO_depth_init(-177);
        GO_sprite_init(619);
        GO_init_palidx(global.PI_CLOUD_1);
        palidx_permut = 2;
        break;
    case 2:
        break;
}
