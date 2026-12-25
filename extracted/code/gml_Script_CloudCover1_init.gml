scr_update = 1330;
scr_draw = 1331;
scr_inst_end = 1328;
var _depth = g.DEPTH_CLOUD;
if (!is_undefined(dk_spawn))
{
    var _datakey = dk_spawn + "_Data";
    var _i = 1;
    palidx_permut = val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + hex_str(_i++)), palidx_permut);
    _depth = val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + hex_str(_i++)), _depth);
    DRAW_YOFF += val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + hex_str(_i++)));
}
GO_init_palidx(global.PI_CLOUD_1, palidx_permut);
GO_depth_init(_depth);
CloudSpr1 = g.CloudLarge1_SPR1;
CloudSpr1_W = sprite_get_width(CloudSpr1);
CloudSpr1_W_ = CloudSpr1_W >> 1;
CloudSpr1_CLMS = CloudSpr1_W >> 3;
CloudSpr1_H = sprite_get_height(CloudSpr1);
CloudSpr1_H_ = CloudSpr1_H >> 1;
CloudSpr1_ROWS = CloudSpr1_H >> 3;
CloudSpr1_COUNT_X = (g.rm_w div CloudSpr1_W) + 2;
Clouds_DIR = -1;
var _SPEED = 32;
dg_CloudLayers = ds_grid_create(0, 8);
switch (ver)
{
    case 1:
        ds_grid_resize(dg_CloudLayers, 3, ds_grid_height(dg_CloudLayers));
        _SPEED = 24;
        break;
    case 2:
        ds_grid_resize(dg_CloudLayers, 3, ds_grid_height(dg_CloudLayers));
        _SPEED = 32;
        break;
}
CloudLayers_COUNT = ds_grid_width(dg_CloudLayers);
var _XOFF = xl;
var _YOFF = yt;
if (g.view_lock_rm & 12)
{
    _YOFF -= (g.rm_row0 << 3);
}
var _X1 = CloudSpr1_W_ * Clouds_DIR;
_X1 += _XOFF;
var _a = 9;
var _Y1 = cam_yt_min() + _a;
if (ver == 2)
{
    _Y1 = cam_yb_max() - _a;
}
var _y = _Y1;
_y += _YOFF;
var _DISTX = 5;
var _DISTY = CloudSpr1_H_ - 2;
var _disty = _DISTY;
for (var _i = 0; _i < CloudLayers_COUNT; _i++)
{
    ds_grid_set(dg_CloudLayers, _i, 0, _X1 + (_DISTX * _i));
    ds_grid_set(dg_CloudLayers, _i, 1, _y);
    ds_grid_set(dg_CloudLayers, _i, 2, ds_grid_get(dg_CloudLayers, _i, 0));
    ds_grid_set(dg_CloudLayers, _i, 3, ds_grid_get(dg_CloudLayers, _i, 1));
    ds_grid_set(dg_CloudLayers, _i, 4, Clouds_DIR);
    ds_grid_set(dg_CloudLayers, _i, 5, max(_SPEED - (_i << 3), 1));
    ds_grid_set(dg_CloudLayers, _i, 6, 0);
    ds_grid_set(dg_CloudLayers, _i, 7, palidx_def);
    _y += (_disty * sign_(ver == 1));
    _disty -= ((_disty >> 1) - 4);
}
