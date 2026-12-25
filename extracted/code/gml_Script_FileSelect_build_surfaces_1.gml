switch (argument[0])
{
    default:
        exit;
    case "_Register":
        if (surface_exists(REGISTER_surf))
        {
            exit;
        }
        break;
    case "_Eliminate":
        if (surface_exists(ELIMINATE_surf))
        {
            exit;
        }
        break;
}
var _idx = 0;
var _DrawArea_XC, _DrawArea_XL, _DrawArea_YT;
switch (argument[0])
{
    case "_Register":
        _DrawArea_XL = REGISTER_surf_DrawArea_XL;
        _DrawArea_XC = REGISTER_surf_DrawArea_XC;
        _DrawArea_YT = REGISTER_surf_DrawArea_YT;
        break;
    case "_Eliminate":
        _DrawArea_XL = ELIMINATE_surf_DrawArea_XL;
        _DrawArea_XC = ELIMINATE_surf_DrawArea_XC;
        _DrawArea_YT = ELIMINATE_surf_DrawArea_YT;
        break;
}
var _DrawArea_W = (_DrawArea_XC - _DrawArea_XL) << 1;
var _Y1 = 24;
_Y1 += 72;
_Y1 += 8;
_Y1 += _DrawArea_YT;
var _Y2;
switch (argument[0])
{
    case "_Register":
        _Y2 = _Y1 + 16;
        break;
    case "_Eliminate":
        _Y2 = _Y1;
        break;
}
var _Y3 = _Y2;
_Y3 += 16;
switch (argument[0])
{
    case "_Register":
        REGISTER_surf = surface_create(REGISTER_surf_W, REGISTER_surf_H);
        surface_set_target(REGISTER_surf);
        draw_clear_alpha(c_black, 0);
        break;
    case "_Eliminate":
        ELIMINATE_surf = surface_create(ELIMINATE_surf_W, ELIMINATE_surf_H);
        surface_set_target(ELIMINATE_surf);
        draw_clear_alpha(c_black, 0);
        break;
}
pal_swap_set(global.palette_image, PI_MENU1);
var _text;
switch (argument[0])
{
    case "_Register":
        _text = " REGISTER YOUR NAME ";
        break;
    case "_Eliminate":
        _text = " ELIMINATION MODE ";
        break;
}
var _char_w = 8;
var _len = string_length(_text);
var _dist1 = _len * _char_w;
var _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, 0);
var _ts_x = ((_tsrc >> 0) & 15) << 3;
var _ts_y = ((_tsrc >> 4) & 15) << 3;
var _dist2 = _DrawArea_W >> 1;
_dist2 -= (_dist1 >> 1);
var _clms = _dist2 >> 3;
_clms -= (_clms & 1);
_dist2 = _DrawArea_W >> 1;
var _x1 = _DrawArea_XC - _dist2;
var _x = _x1;
var _y = _DrawArea_YT;
repeat (2)
{
    for (_i = 0; _i < _clms; _i++)
    {
        draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x + (_i << 3), _y);
    }
    _x = _DrawArea_XC + _dist2;
    _x -= (_clms << 3);
}
_x = _DrawArea_XC - (_dist1 >> 1);
draw_text_(_x, _y, _text);
_x = SAVE_NAME_X2;
_y = REGISTER_RANDO_TEXT_YT;
if (argument[0] == "_Register")
{
    draw_text_(_x, _y, "RANDO");
}
_y = _Y2;
_y += RandoOptions_YOFF1;
draw_text_(_x, _y, "DONE");
_clms = CharTable_Window_CLMS;
_dist2 = (_clms << 3) >> 1;
_x1 = _DrawArea_XC - _dist2;
_x1 = (_x1 >> 3) << 3;
_x = _x1;
_x += 8;
_x += 8;
var _y1 = _Y3;
_y1 += 8;
_y1 += 8;
var _i = ds_list_size(CharTable_dl) - 1;
while (_i >= 0)
{
    _y = _y1;
    _y += (16 * _i);
    draw_text_(_x, _y, ds_list_find_value(CharTable_dl, _i));
    _i--;
}
_idx = 2;
_y1 = _Y3;
var _rows = ds_list_size(CharTable_dl);
_rows += (_rows + 1);
_rows += 2;
for (_i = 0; _i < _rows; _i++)
{
    for (var _j = 0; _j < _clms; _j++)
    {
        if (_i == 0 || _i == (_rows - 1))
        {
            if (_j == 0 || _j == (_clms - 1))
            {
                _idx = 2;
            }
            else
            {
                _idx = 0;
            }
        }
        else if (_j == 0 || _j == (_clms - 1))
        {
            _idx = 1;
        }
        else
        {
            continue;
        }
        _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, _idx);
        _ts_x = ((_tsrc >> 0) & 15) << 3;
        _ts_y = ((_tsrc >> 4) & 15) << 3;
        _x = _x1 + (_j << 3);
        _y = _y1 + (_i << 3);
        draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
    }
}
pal_swap_reset();
surface_reset_target();
switch (argument[0])
{
    case "_Register":
        if (surface_exists(REGISTER_surf))
        {
            show_debug_message("FileSelect_build_surfaces(). `REGISTER_surf` created!");
        }
        break;
    case "_Eliminate":
        if (surface_exists(ELIMINATE_surf))
        {
            show_debug_message("FileSelect_build_surfaces(). `ELIMINATE_surf` created!");
        }
        break;
}
