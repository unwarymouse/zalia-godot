if (!draw_rows_count)
{
    exit;
}
switch (3)
{
    default:
        draw_sprite_(525, 0, drawX, drawY, -1, MenuWindow_w, MenuWindow_h, 0);
        break;
    case 2:
        for (var _i = 0; _i < draw_rows_count; _i++)
        {
            var _j = draw_clms_count - 1;
            while (_j >= 0)
            {
                var _ts_x = 104;
                var _ts_y = 120;
                var _x = drawX + (_j << 3);
                _y = drawY + (_i << 3);
                draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
                _j--;
            }
        }
        break;
    case 3:
        var _PAD = 2;
        draw_sprite_(525, 0, drawX + _PAD, drawY + _PAD, -1, MenuWindow_w - (_PAD << 1), MenuWindow_h - (_PAD << 1), 0, 0.9);
        break;
}
pal_swap_set(global.palette_image, PI_MENU1);
for (var _i = 0; _i < draw_rows_count; _i++)
{
    var _j = draw_clms_count - 1;
    while (_j >= 0)
    {
        var _tsrc = -1;
        if (Info_Divider_can_draw && Info_Divider_row == _i && _j > 0 && _j < (draw_clms_count - 1))
        {
            _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, 0);
        }
        else if (_i == 0 || _i == (draw_rows_max - 1) || _j == 0 || _j == (draw_clms_count - 1))
        {
            if (_i > 0 && _i < (draw_rows_max - 1))
            {
                _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, 1);
            }
            else if (_j > 0 && _j < (draw_clms_count - 1))
            {
                _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, 0);
            }
            else
            {
                _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, 2);
            }
        }
        if (_tsrc != -1)
        {
            var _ts_x = ((_tsrc >> 0) & 15) << 3;
            var _ts_y = ((_tsrc >> 4) & 15) << 3;
            var _x = drawX + (_j << 3);
            _y = drawY + (_i << 3);
            draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
        }
        _j--;
    }
}
pal_swap_reset();
var _font = FONT1;
var _font_w = sprite_get_width(_font);
var _font_h = sprite_get_height(_font);
var _y = drawY + (YOFF_HEAD * _font_h);
pal_swap_set(global.palette_image, PI_MENU1);
if ((_y + _font_h) < (MenuWindow_yb - 8))
{
    switch (menu_state)
    {
        default:
            _text = "OPTIONS";
            break;
        case menu_state_INPUT_CONFIG:
            _text = ds_grid_get(MainOptions_dg, MainOption_INPUT_CONFIG, 0);
            break;
        case menu_state_AUDIO_CUSTOM:
            _text = "CUSTOMIZE RANDOM AUDIO";
            break;
        case menu_state_DEV_TOOLS:
            _text = ds_grid_get(MainOptions_dg, MainOption_DEV_TOOLS, 0);
            break;
        case menu_state_RANDO:
            _text = "RANDO OPTIONS";
            break;
        case menu_state_OTHER:
            _text = "OTHER";
            break;
    }
    var _text = "-" + _text + "-";
    var _x = drawX + (MenuWindow_w >> 1);
    _x -= ((string_length(_text) * _font_w) >> 1);
    draw_text_(_x, _y, _text, _font);
}
pal_swap_reset();
_y += _font_h;
switch (menu_state)
{
    case menu_state_MAIN:
        OptionsMenu_Draw_Main(_y + 6);
        break;
    case menu_state_AUDIO_CUSTOM:
        OptionsMenu_Draw_AudioCustom(_y + 8);
        break;
    case menu_state_INPUT_CONFIG:
        OptionsMenu_Draw_InputConfig(_y + 8);
        break;
    case menu_state_DEV_TOOLS:
        OptionsMenu_Draw_DevTools(_y + 4);
        break;
    case menu_state_RANDO:
        OptionsMenu_Draw_RandoOptions(_y + 4);
        break;
    case menu_state_OTHER:
        OptionsMenu_Draw_Other(_y + 4);
        break;
}
draw_rows_count = 0;
