if (isVal(state, STATE_IDLE, STATE_GOTO))
{
    exit;
}
var _VIEW_XL = viewXL();
var _VIEW_YT = viewYT();
var _VIEW_YC = viewYC();
var _DRAWAREA_W = viewW() - (TEXT_DRAWAREA_PAD_X << 1);
var _DRAWAREA_H = viewH() - (TEXT_DRAWAREA_PAD_Y << 1);
var _DRAWAREA_X = _VIEW_XL + TEXT_DRAWAREA_PAD_X;
var _DRAWAREA_Y = _VIEW_YT + TEXT_DRAWAREA_PAD_Y;
var _PI1 = global.PI_GUI1;
var _PI2 = add_pi_permut(_PI1, "BWRGKYMC", "Dev_RmWarper_Draw() pi-2");
var _PI3 = add_pi_permut(_PI1, "RBWGMKYC", "Dev_RmWarper_Draw() pi-3");
var _pi = _PI1;
var _alpha = 1;
draw_rect_(0, viewXL(), viewYT(), viewW(), viewH(), 0.75);
var _x = _VIEW_XL + (ExitName_CLM << 3);
var _y = viewYT() + (ExitName_ROW << 3);
draw_text_(_x, _y, ExitName_goto);
_x = viewXL() + AreaID_DrawArea_X;
var _DrawArea_yc = viewYC();
var _DrawArea_yt = _DrawArea_yc - AreaID_DrawArea_H_;
for (_i = 0; _i < AREA_COUNT; _i++)
{
    _y = _DrawArea_yt + (_i * TEXT_DIST_Y);
    if (!hINh(_y, 8, _DRAWAREA_Y, _DRAWAREA_H))
    {
        continue;
    }
    var _idx = (area_idx + AREA_COUNT) - (AREA_COUNT >> 1);
    _idx = (_idx + _i) % AREA_COUNT;
    if (_idx == area_idx)
    {
        _pi = _PI1;
    }
    else
    {
        _pi = _PI2;
    }
    var _text = ds_list_find_value(dl_area, _idx);
    draw_text_(_x, _y, _text, -1, _pi);
}
_x = viewXL() + RmID_DrawArea_X;
_DrawArea_yc = viewYC();
_DrawArea_yt = _DrawArea_yc - RmID_DrawArea_H_;
for (_i = 0; _i < RmID_COUNT; _i++)
{
    _y = _DrawArea_yt + (_i * TEXT_DIST_Y);
    if (!hINh(_y, 8, _DRAWAREA_Y, _DRAWAREA_H))
    {
        continue;
    }
    var _idx = (rm_id + RmID_COUNT) - (RmID_COUNT >> 1);
    _idx = (_idx + _i) % RmID_COUNT;
    if (_idx == rm_id)
    {
        _pi = _PI1;
    }
    else
    {
        _pi = _PI2;
    }
    _mapkey = ds_list_find_value(dl_area, area_idx) + hex_str(_idx);
    if (is_undefined(ds_map_find_value(g.dm_rm, _mapkey + "_Rm" + "_Num" + "_Game")))
    {
        _pi = _PI3;
    }
    draw_text_(_x, _y, hex_str(_idx), -1, _pi);
}
_x = viewXL() + ExitID_DrawArea_X;
_DrawArea_yc = viewYC();
_DrawArea_yt = _DrawArea_yc - ExitID_DrawArea_H_;
for (_i = 0; _i < ExitID_COUNT; _i++)
{
    _y = _DrawArea_yt + (_i * TEXT_DIST_Y);
    if (!hINh(_y, 8, _DRAWAREA_Y, _DRAWAREA_H))
    {
        continue;
    }
    var _idx = ds_list_find_index(dl_ExitID, ExitID);
    _idx = (_idx + ExitID_COUNT) - (ExitID_COUNT >> 1);
    _idx = (_idx + _i) % ExitID_COUNT;
    _idx = ds_list_find_value(dl_ExitID, _idx);
    if (_idx == ExitID)
    {
        _pi = _PI1;
    }
    else
    {
        _pi = _PI2;
    }
    _mapkey = ds_list_find_value(dl_area, area_idx) + hex_str(rm_id) + hex_str(_idx);
    if (is_undefined(ds_map_find_value(g.dm_rm, _mapkey + "_Num")))
    {
        _pi = _PI3;
    }
    draw_text_(_x, _y, hex_str(_idx), -1, _pi);
}
var _val = 4;
_dg_INFO = ds_grid_create(3, 4);
ds_grid_set(_dg_INFO, 0, 0, STATE_AREA);
ds_grid_set(_dg_INFO, 0, 1, AreaID_DrawArea_W);
ds_grid_set(_dg_INFO, 0, 2, AreaID_DrawArea_X);
ds_grid_set(_dg_INFO, 1, 0, STATE_RM1);
ds_grid_set(_dg_INFO, 1, 1, RmID_DrawArea_W);
ds_grid_set(_dg_INFO, 1, 2, RmID_DrawArea_X);
ds_grid_set(_dg_INFO, 2, 0, STATE_EXIT);
ds_grid_set(_dg_INFO, 2, 1, ExitID_DrawArea_W);
ds_grid_set(_dg_INFO, 2, 2, ExitID_DrawArea_X);
var _PAD = 2;
var _h = viewH();
_y = viewYT();
var _i = ds_grid_width(_dg_INFO) - 1;
while (_i >= 0)
{
    if (state == ds_grid_get(_dg_INFO, _i, 0))
    {
    }
    else
    {
        var _w = ds_grid_get(_dg_INFO, _i, 1) + (_PAD << 1);
        _x = (viewXL() + ds_grid_get(_dg_INFO, _i, 2)) - _PAD;
        draw_rect_(0, _x, _y, _w, _h, 0.7, 0);
    }
    _i--;
}
ds_grid_destroy(_dg_INFO);
_dg_INFO = undefined;
