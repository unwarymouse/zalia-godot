scr_draw = 1351;
scr_inst_end = 1323;
can_draw_self = 1;
sprite = 0;
depth = 129;
var _xy_data = undefined;
if (!is_undefined(dk_spawn))
{
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01")))
    {
        sprite = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01");
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "02")))
    {
        palidx_permut = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "02");
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "03")))
    {
        depth = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "03");
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "04")))
    {
        _xy_data = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "04");
    }
}
if (depth == 128 || depth == 144 || depth == 160 || depth == 176 || depth == 224 || depth == 240 || depth == 256 || depth == 272)
{
    depth += 1;
}
GO_depth_init(depth);
palidx_permut = clamp(palidx_permut, 0, 5);
palidx_LIT = palidx_def + p.PI_LIT1;
palidx_DARK = palidx_def + p.PI_DRK1;
if (palidx_permut)
{
    var _order = global.PAL_BASE_COLOR_ORDER;
    switch (palidx_permut)
    {
        case 1:
            _order = "WBRGYKMC";
            break;
        case 2:
            _order = "RWBGMYKC";
            break;
        case 3:
            _order = "RBWGMKYC";
            break;
        case 4:
            _order = "BWRGKYMC";
            break;
        case 5:
            _order = "BRWGKMYC";
            break;
    }
    palidx_LIT = add_pi_permut(palidx_LIT, _order, "AdditionalBGGraphics");
    palidx_DARK = val(ds_map_find_value(global.dm_pi, hex_str(palidx_LIT) + "_Dark" + "1"), palidx_LIT);
}
if (is_undefined(_xy_data))
{
    _xy_data = "00000000";
}
var _len = string_length(_xy_data);
if (_len & 7)
{
    _xy_data = string_copy(_xy_data, 1, _len - (_len & 7));
}
dg_xy = ds_grid_create(0, 2);
var _count = _len >> 3;
for (var _i = 0; _i < _count; _i++)
{
    var _data = string_copy(_xy_data, (_i << 3) + 1, 8);
    var _val = string_copy(_data, 1, 4);
    _val = str_hex(_val);
    var _x = _val;
    _val = string_copy(_data, 5, 4);
    _val = str_hex(_val);
    var _y = _val;
    ds_grid_resize(dg_xy, _i + 1, ds_grid_height(dg_xy));
    ds_grid_add(dg_xy, _i, 0, _x);
    ds_grid_add(dg_xy, _i, 1, _y);
}
Sprite_COUNT = ds_grid_width(dg_xy);
if (global.Halloween1_enabled && sprite == g.SPR_ITEM_TROPHY)
{
    can_draw_self = 0;
    state = 0;
    var _i = ds_list_size(g.dl_niao) - 1;
    while (_i >= 0)
    {
        if (!is_undefined(ds_list_find_value(g.dl_niao, _i)) && ds_list_find_value(g.dl_niao, _i) == id)
        {
            ds_list_set(g.dl_niao, _i, -4);
            break;
        }
        _i--;
    }
    NIAO_create2(ds_grid_get(dg_xy, 0, 0) - 8, ds_grid_get(dg_xy, 0, 1) - 8, 1, 1344);
    instance_destroy();
}
