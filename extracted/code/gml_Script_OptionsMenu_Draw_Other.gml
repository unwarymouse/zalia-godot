var _YT0 = argument[0];
var _DIST1 = 6;
var _STR_UNDEFINED = "UNDEFINED";
var _DK0 = "Other";
var _yt1 = _YT0;
_yt1 += _DIST1;
var _font = FONT2;
var _font_w = sprite_get_width(_font);
var _font_h = sprite_get_height(_font);
var _COUNT0 = val(ds_map_find_value(dm_options, _DK0 + "_Count"));
for (var _i = 0; _i < _COUNT0; _i++)
{
    if (!OptionsMenu_option_is_avail(menu_state_OTHER, _i))
    {
        continue;
    }
    switch (_i)
    {
        case Other_BACK:
            _yt1 += 6;
            break;
    }
    if ((_yt1 + _font_h) >= MenuWindow_yb)
    {
        break;
    }
    _font = FONT2;
    _font_w = sprite_get_width(_font);
    _font_h = sprite_get_height(_font);
    var _text = val(ds_map_find_value(dm_options, _DK0 + hex_str(_i) + "_Option" + "_Text"));
    var _xl = TextArea1_xl;
    var _yt = _yt1;
    var _pi;
    if (_i == Other_cursor)
    {
        _pi = PI_MENU1;
    }
    else
    {
        _pi = PI_MENU2;
    }
    draw_text_(_xl, _yt, _text, _font, _pi);
    _pi = PI_MENU1;
    _text = 0;
    var _dk = _DK0 + hex_str(_i) + "_State";
    switch (_i)
    {
        case Other_FLASHING:
            _xl = drawX + MenuWindow_w;
            _xl -= 8;
            _xl -= 4;
            if (!p.BackgroundFlash_setting)
            {
                _text = "NONE";
                _xl -= (string_length(_text) * _font_w);
                _yt = _yt1;
                draw_text_(_xl, _yt, _text, _font, PI_MENU1);
            }
            else
            {
                _xl -= BackgroundFlash_W;
                _yt = _yt1;
                _yt += (_font_h >> 1);
                _yt -= (BackgroundFlash_H >> 1);
                if (p.BackgroundFlash_setting == 1)
                {
                    _color = ds_grid_get(p.dg_color_seq, 0, g.counter0 & 3);
                }
                else
                {
                    _color = ds_list_find_value(p.dl_BackgroundFlash_COLORS, p.BackgroundFlash_setting);
                }
                draw_sprite_(525, 0, _xl, _yt, -1, BackgroundFlash_W, BackgroundFlash_H, _color);
            }
            break;
        case Other_DIALOGUE_SPEED:
            _text = string(g.mod_DLG_SPEED + 1);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_GAME_FONT:
            _text = "FONT " + string(global.game_font_idx) + " EXAMPLE TEXT";
            _font = ds_list_find_value(global.dl_game_font, global.game_font_idx);
            _font_w = sprite_get_width(_font);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_HIDDEN_OW_EXITS:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.HiddenExitIndicator_enabled) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!g.HiddenExitIndicator_enabled)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_HUD:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(global.HUD_state) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_QUEST_TIMER:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(global.QuestTimer_show) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_TORCH_LIGHTING:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.torch_lighting_method) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_SCREEN_SHAKE:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.ScreenShake_user_pref) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!g.ScreenShake_user_pref)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_BLACK_BGR:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.all_bg_black_only) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!g.all_bg_black_only)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_STAB_FRENZY:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.mod_StabFrenzy) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!g.mod_StabFrenzy)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_ANARKHYA_OW:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.anarkhyaOverworld_enabled) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!g.anarkhyaOverworld_enabled)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_HALLOWEEN1:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(global.Halloween1_enabled) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!global.Halloween1_enabled)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Other_DOUBLE_JUMP:
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(g.DoubleJump_state) + "_Text"), _STR_UNDEFINED);
            if (_i == Other_cursor)
            {
                _pi = PI_MENU1;
            }
            else if (!g.DoubleJump_state)
            {
                _pi = PI_DARK1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
    }
    if (_text != 0)
    {
        _xl = TextArea2_xr;
        _xl -= (string_length(_text) * _font_w);
        _yt = _yt1;
        draw_text_(_xl, _yt, _text, _font, _pi);
    }
    if (_i == Other_cursor)
    {
        var _x = Cursor_xl + (Cursor_W >> 1);
        var _y = _yt1 + (_font_h >> 1);
        draw_sprite_(Cursor_SPRITE, 0, _x, _y, PI_MENU1);
    }
    _yt1 += _font_h;
    _yt1 += _DIST1;
}
_yt1 = Info_yt;
if ((_yt1 + Info_FONT_H) < MenuWindow_yb)
{
    var _dk = _DK0 + hex_str(Other_cursor) + "_Description";
    var _count = val(ds_map_find_value(dm_options, _dk + "_Count"));
    if (_count)
    {
        var _xl = TextArea1_xl;
        var _yt = _yt1;
        pal_swap_set(global.palette_image, PI_MENU1);
        for (var _i = 0; _i < _count; _i++)
        {
            if ((_yt1 + Info_FONT_H) >= MenuWindow_yb)
            {
                break;
            }
            var _text = val(ds_map_find_value(dm_options, _dk + hex_str(_i)));
            if (!is_string(_text))
            {
                break;
            }
            _yt = _yt1;
            _yt1 = draw_text_plus(_xl, Info_xr, _yt, _text, Info_FONT);
            _yt1 += Info_PAD1;
        }
        pal_swap_reset();
    }
}
