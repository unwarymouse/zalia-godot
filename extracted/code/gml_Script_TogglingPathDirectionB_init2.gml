path_dir = ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction");
set_xlyt(id, spawn_xl - (ww >> 1), spawn_yt - (hh >> 1));
ds_grid_set(dg_a, 0, 1, x);
ds_grid_set(dg_a, 0, 2, y - RADIUS);
ds_grid_set(dg_a, 1, 1, x + RADIUS);
ds_grid_set(dg_a, 1, 2, y);
ds_grid_set(dg_a, 2, 1, x);
ds_grid_set(dg_a, 2, 2, y + RADIUS);
ds_grid_set(dg_a, 3, 1, x - RADIUS);
ds_grid_set(dg_a, 3, 2, y);
switch (g.exit_enter.side & 15)
{
    case 1:
        location_a = LOC_RGT;
        break;
    case 2:
        location_a = LOC_LFT;
        break;
    case 4:
        location_a = LOC_BTM;
        break;
    case 8:
        location_a = LOC_TOP;
        break;
}
location_b = (((location_a - 1) + path_dir) & 3) + 1;
var _OFFSET = 16;
var _WW = 24;
var _XX, _YY;
switch (location_a)
{
    case LOC_TOP:
        _XX = x - (_WW >> 1);
        _YY = cam_yt_min() - _OFFSET;
        break;
    case LOC_RGT:
        _XX = (cam_xr_max() + _OFFSET) - _WW;
        _YY = y - ((sprite_get_height(spr_Placement_16x32) + 16) >> 1);
        break;
    case LOC_BTM:
        _XX = x - (_WW >> 1);
        _YY = (cam_yb_max() + _OFFSET) - (sprite_get_height(spr_Placement_16x32) + 16);
        break;
    case LOC_LFT:
        _XX = cam_xl_min() - _OFFSET;
        _YY = y - ((sprite_get_height(spr_Placement_16x32) + 16) >> 1);
        break;
}
elev = GameObject_create(_XX, _YY, 197, 1);
with (elev)
{
    spawn_xl = _XX;
    spawn_yt = _YY;
    set_xlyt(id, spawn_xl, spawn_yt);
    ds_list_add(dl_exit, g.exit_enter);
    scr_step = undefined;
}
var _QUAR_CNT = ARROW_CNT >> 2;
for (var i = 0; i < _QUAR_CNT; i++)
{
    var _y = -(((i + 1) << 3) + 4);
    var _x = ((_QUAR_CNT - i) << 3) + 4;
    var _idx = (0 * _QUAR_CNT) + i;
    ds_grid_set(dg_arrows, _idx, 1, x + _x);
    ds_grid_set(dg_arrows, _idx, 2, y + _y);
    _idx = (1 * _QUAR_CNT) + i;
    ds_grid_set(dg_arrows, _idx, 1, x + _y);
    ds_grid_set(dg_arrows, _idx, 2, y + -_x);
    _idx = (2 * _QUAR_CNT) + i;
    ds_grid_set(dg_arrows, _idx, 1, x + -_x);
    ds_grid_set(dg_arrows, _idx, 2, y + -_y);
    _idx = (3 * _QUAR_CNT) + i;
    ds_grid_set(dg_arrows, _idx, 1, x + -_y);
    ds_grid_set(dg_arrows, _idx, 2, y + _x);
}
