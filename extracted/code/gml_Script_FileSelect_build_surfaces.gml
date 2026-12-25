if (!surface_exists(MAIN_surf))
{
    MAIN_surf = surface_create(MAIN_surf_W, MAIN_surf_H);
    surface_set_target(MAIN_surf);
    draw_clear_alpha(c_black, 0);
    var _X1 = MAIN_surf_CLMS;
    _X1 -= 2;
    _X1 -= 12;
    _X1 = MAIN_surf_DrawArea_XL + (_X1 << 3);
    var _Y1 = MAIN_surf_DrawArea_YT + 8;
    var _Y2 = _Y1 + 16;
    var _Y3 = _Y2 + 16;
    pal_swap_set(global.palette_image, PI_MENU1);
    var _text = "S E L E C T";
    var _x = MAIN_surf_W >> 1;
    _x -= ((string_length(_text) << 3) >> 1);
    var _y = MAIN_surf_DrawArea_YT;
    draw_text_(_x, _y, _text);
    _text = "-NAME-     -LEVEL-";
    _x = MAIN_surf_DrawArea_XL + 40;
    _y = _Y2;
    draw_text_(_x, _y, _text);
    for (var _i = 0; _i < 3; _i++)
    {
        _y = _Y3;
        _y += (_i * 24);
        for (var _j = 0; _j < 3; _j++)
        {
            _x = _X1;
            _x += (_j * 32);
            _spr = ds_list_find_value(dl_spr_statIcon, _j);
            draw_sprite_(_spr, 0, _x + 4, _y + 4);
            _x += 8;
            draw_text_(_x, _y, "-");
        }
    }
    _x = MAIN_surf_DrawArea_XL + 32;
    _y = _Y3;
    _y += 72;
    _y += 8;
    draw_text_(_x, _y, "REGISTER YOUR NAME");
    _y += 24;
    draw_text_(_x, _y, "ELIMINATION MODE");
    var _ROWS = Frame_ROWS;
    for (var _i = 0; _i < _ROWS; _i++)
    {
        for (var _j = 0; _j < MAIN_surf_CLMS; _j++)
        {
            var _idx;
            if (_i == 0 || _i == (_ROWS - 1))
            {
                if (_j > 0 && _j < (MAIN_surf_CLMS - 1))
                {
                    _idx = 0;
                }
                else
                {
                    _idx = 2;
                }
            }
            else if (_j == 0 || _j == (MAIN_surf_CLMS - 1))
            {
                _idx = 1;
            }
            else
            {
                continue;
            }
            var _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, _idx);
            _tsrc = clamp(_tsrc, 0, 255);
            var _ts_x = ((_tsrc >> 0) & 15) << 3;
            var _ts_y = ((_tsrc >> 4) & 15) << 3;
            _x = MAIN_surf_DrawArea_XL + (_j << 3);
            _y = _Y1;
            _y += (_i << 3);
            draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
        }
    }
    pal_swap_reset();
    surface_reset_target();
    if (surface_exists(MAIN_surf))
    {
        show_debug_message("FileSelect_build_surfaces(). `MAIN_surf` created!");
    }
}
FileSelect_build_surfaces_1("_Register");
FileSelect_build_surfaces_1("_Eliminate");
FileSelect_build_surfaces_2();
