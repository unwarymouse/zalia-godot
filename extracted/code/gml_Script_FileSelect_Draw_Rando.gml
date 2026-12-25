var _char_w = 8;
var _char_h = 8;
var _state = 0;
var _FONT_SPRITE1 = ds_list_find_value(global.dl_game_font, global.game_font_idx);
var _FONT_SPRITE2 = 651;
var _FONT_SPRITE3 = 654;
var _RANDO_ACTIVE = FileSelect_Rando_is_on(-1);
var _ITEM_LOC_STATE = ds_grid_get(dg_RandoITEM_Options, RandoITEM_LOCS, 2);
var _YT0 = Area1_YT;
_YT0 -= 6;
_YT0 += RANDO_YOFF1;
var _text = "RANDO SETTINGS";
var _len = string_length(_text);
var _xl = viewXC();
_xl -= ((_len << 3) >> 1);
var _yt = _YT0;
draw_text_(_xl, _yt, _text, -1, PI_MENU1);
var _count = Area1_W - (_len << 3);
_count = _count >> 1 >> 3;
_count--;
_xl = Area1_XL;
_yt = _YT0;
pal_swap_set(global.palette_image, PI_MENU1);
var _i;
for (_i = 0; _i < _count; _i++)
{
    draw_background_part(ts_Menu01, 0, 16, 8, 8, _xl + (_i << 3), _yt);
}
_xl = Area1_XR - 8;
for (_i = 0; _i < _count; _i++)
{
    draw_background_part(ts_Menu01, 0, 16, 8, 8, _xl - (_i << 3), _yt);
}
pal_swap_reset();
switch (RandoState)
{
    case RandoState_MAIN:
        _FONT_SPRITE = RandoMAIN_FONT_SPRITE;
        _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, _i, 0);
        var _xr = viewXC() + _dist1;
        for (_i = 0; _i < RandoMAIN_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoMAIN_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoMAIN_Options, _i, 1);
            _text = ds_grid_get(dg_RandoMAIN_Options, _i, 3);
            var _pi1;
            if (ds_grid_get(dg_RandoMAIN_Options, _i, 2) < 0)
            {
                _pi1 = PI_DARK3;
            }
            else if (_i == RandoMAIN_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            switch (_i)
            {
                default:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    _state = FileSelect_Rando_is_on(_i);
                    if (_state)
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    var _pi2;
                    if (!_state)
                    {
                        _pi2 = PI_DARK3;
                    }
                    else if (_i == RandoMAIN_cursor)
                    {
                        _pi2 = PI_MENU1;
                    }
                    else
                    {
                        _pi2 = PI_MENU2;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoMAIN_SEED:
                    var _QUEST_NUM = ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor_QUEST, 2);
                    Rando_draw_seed(_x + 40, _y + RandoSeedY_ADJ1, FileSelect_get_file_seed(Register_file_num, 1));
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
                case RandoMAIN_OTHER:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
                case RandoMAIN_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoState_ITEM:
        _FONT_SPRITE = RandoITEM_FONT_SPRITE;
        _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, _i, 0);
        var _xr = viewXC() + _dist1;
        for (_i = 0; _i < RandoITEM_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoITEM_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoITEM_Options, _i, 1);
            _text = ds_grid_get(dg_RandoITEM_Options, _i, 3);
            var _pi1;
            if (_i == RandoITEM_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoITEM_Options, _i, 2) < 1 || !_ITEM_LOC_STATE)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            var _pi3;
            if (ds_grid_get(dg_RandoITEM_Options, _i, 2) < 0 || !_ITEM_LOC_STATE)
            {
                _pi3 = PI_DARK3;
            }
            else
            {
                _pi3 = _pi1;
            }
            var _pi4;
            if (ds_grid_get(dg_RandoITEM_Options, _i, 2) < 1)
            {
                _pi4 = PI_DARK3;
            }
            else
            {
                _pi4 = _pi1;
            }
            switch (_i)
            {
                case RandoITEM_LOCS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    if (ds_grid_get(dg_RandoITEM_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi4);
                    break;
                case RandoITEM_PBAG:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    if (ds_grid_get(dg_RandoITEM_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoITEM_KEYS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    if (ds_grid_get(dg_RandoITEM_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoITEM_OBSCURE_LOCS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    if (ds_grid_get(dg_RandoITEM_Options, _i, 2))
                    {
                        _text = "YES";
                    }
                    else
                    {
                        _text = "NO";
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoITEM_DARKROOM:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    _text = string(ds_grid_get(dg_RandoITEM_Options, _i, 2));
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    break;
                case RandoITEM_HINTS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    if (ds_grid_get(dg_RandoITEM_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoITEM_ZELDA_HINT:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    switch (ds_grid_get(dg_RandoITEM_Options, _i, 2))
                    {
                        case 0:
                            _text = "OFF";
                            break;
                        case 1:
                            _text = "FLUTE";
                            break;
                        case 2:
                            _text = "ALLKEY";
                            break;
                        case 3:
                            _text = "JUMP TOWN";
                            break;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoITEM_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoState_SPELL:
        _FONT_SPRITE = RandoSPELL_FONT_SPRITE;
        _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, _i, 0);
        var _xr = viewXC() + _dist1;
        for (_i = 0; _i < RandoSPELL_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoSPELL_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoSPELL_Options, _i, 1);
            _text = ds_grid_get(dg_RandoSPELL_Options, _i, 3);
            var _pi1;
            if (_i == RandoSPELL_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoSPELL_Options, _i, 2) < 1)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            switch (_i)
            {
                default:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    if (ds_grid_get(dg_RandoSPELL_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoSPELL_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoState_DUNGEON:
        _FONT_SPRITE = RandoDUNGEON_FONT_SPRITE;
        _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, _i, 0);
        var _xr = viewXC() + _dist1;
        for (_i = 0; _i < RandoDUNGEON_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoDUNGEON_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoDUNGEON_Options, _i, 1);
            _text = ds_grid_get(dg_RandoDUNGEON_Options, _i, 3);
            var _pi1;
            if (_i == RandoDUNGEON_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoDUNGEON_Options, _i, 2) < 0)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            var _pi3;
            if (ds_grid_get(dg_RandoDUNGEON_Options, _i, 2) < 1)
            {
                _pi3 = PI_DARK3;
            }
            else
            {
                _pi3 = _pi1;
            }
            switch (_i)
            {
                default:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    if (ds_grid_get(dg_RandoDUNGEON_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    break;
                case RandoDUNGEON_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoState_ENEMY:
        var _ENEMY_RANDO_STATE = ds_grid_get(dg_RandoENEMY_Options, RandoENEMY_CHAR, 2) || ds_grid_get(dg_RandoENEMY_Options, RandoENEMY_SPAWNERS, 2) || ds_grid_get(dg_RandoENEMY_Options, RandoENEMY_ENIGMA, 2);
        _FONT_SPRITE = RandoENEMY_FONT_SPRITE;
        _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, _i, 0);
        var _xr = viewXC() + _dist1;
        for (_i = 0; _i < RandoENEMY_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoENEMY_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoENEMY_Options, _i, 1);
            _text = ds_grid_get(dg_RandoENEMY_Options, _i, 3);
            var _pi1;
            if (_i == RandoENEMY_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoENEMY_Options, _i, 2) < 0)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            var _pi3;
            if (ds_grid_get(dg_RandoENEMY_Options, _i, 2) < 1)
            {
                _pi3 = PI_DARK3;
            }
            else
            {
                _pi3 = _pi1;
            }
            var _pi4;
            if (ds_grid_get(dg_RandoENEMY_Options, _i, 2) < 0 || !_ENEMY_RANDO_STATE)
            {
                _pi4 = PI_DARK3;
            }
            else
            {
                _pi4 = _pi1;
            }
            var _pi5;
            if (ds_grid_get(dg_RandoENEMY_Options, _i, 2) < 1 || !_ENEMY_RANDO_STATE)
            {
                _pi5 = PI_DARK3;
            }
            else
            {
                _pi5 = _pi1;
            }
            switch (_i)
            {
                default:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    if (ds_grid_get(dg_RandoENEMY_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    break;
                case RandoENEMY_DIFF:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi4);
                    _text = string(ds_grid_get(dg_RandoENEMY_Options, _i, 2));
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi4);
                    break;
                case RandoENEMY_CHAR:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    switch (ds_grid_get(dg_RandoENEMY_Options, _i, 2))
                    {
                        default:
                            _text = Text_OFF;
                            break;
                        case 1:
                            _text = "SPAWNS";
                            break;
                        case 2:
                            _text = "TYPES";
                            break;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi5);
                    break;
                case RandoENEMY_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoState_OTHER:
        FileSelect_Draw_RandoState_OTHER();
        break;
    case RandoState_SEED:
        _FONT_SPRITE = RandoSEED_FONT_SPRITE;
        _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, _i, 0);
        var _xr = viewXC() + _dist1;
        for (_i = 0; _i < RandoSEED_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoSEED_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoSEED_Options, _i, 1);
            _text = ds_grid_get(dg_RandoSEED_Options, _i, 3);
            var _pi1;
            if (RandoSEED_EDIT_state == 1 && _i != RandoSEED_EDIT)
            {
                _pi1 = PI_DARK3;
            }
            else if (_i == RandoSEED_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
        }
        _text = ds_grid_get(dg_RandoSEED_Options, RandoSEED_EDIT, 3);
        var _X1 = ds_grid_get(dg_RandoSEED_Options, RandoSEED_EDIT, 0);
        _X1 += ((string_length(_text) + 1) << 3);
        _X1 += 4;
        var _Y1 = ds_grid_get(dg_RandoSEED_Options, RandoSEED_EDIT, 1);
        _Y1 += 2;
        Rando_draw_seed(_X1, _Y1 + RandoSeedY_ADJ1, FileSelect_get_file_seed(Register_file_num, 1));
        if (RandoSEED_EDIT_state == 1)
        {
            var _x = _X1;
            _x += (12 * RandoSeedChar_cursor);
            var _y = _Y1;
            _y += 16;
            _y += 6;
            _y -= 4;
            draw_sprite_(705, 0, _x, _y, PI_MENU1);
        }
        break;
}
var _FONT_SPRITE = 651;
_char_w = sprite_get_width(_FONT_SPRITE);
_char_h = sprite_get_height(_FONT_SPRITE);
var _PAD1 = 2;
var _PAD2 = 2;
var _DIST1 = _char_h + _PAD2;
var _XL1 = Area0_XL + _PAD1;
var _XR1 = (Area0_XL + Area0_W) - _PAD1;
var _YT1 = viewYT();
_YT1 += _DIST1;
_YT1 += _PAD1;
var _COUNT1 = (_XR1 - _XL1) div _char_w;
var _pos_end_line = 0;
var _pos_space = 0;
_text = ds_grid_get(dg_RandoMAIN_Options, RandoMAIN_cursor, 3);
_xl = _XL1;
_yt = _YT1;
_yt = draw_text_plus(_xl, _XR1, _yt, _text, 652, PI_MENU1);
_yt += _PAD2;
draw_text_(_xl, _yt, string_repeat("-", _COUNT1), _FONT_SPRITE, PI_MENU1);
_yt += _DIST1;
_text = "";
switch (RandoState)
{
    case RandoState_ITEM:
        _text = ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 3);
        break;
    case RandoState_SPELL:
        _text = ds_grid_get(dg_RandoSPELL_Options, RandoSPELL_cursor, 3);
        break;
    case RandoState_DUNGEON:
        _text = ds_grid_get(dg_RandoDUNGEON_Options, RandoDUNGEON_cursor, 3);
        break;
    case RandoState_ENEMY:
        _text = ds_grid_get(dg_RandoENEMY_Options, RandoENEMY_cursor, 3);
        break;
    case RandoState_OTHER:
        _text = ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor, 3);
        break;
    case RandoState_SEED:
        _text = ds_grid_get(dg_RandoSEED_Options, RandoSEED_cursor, 3);
        break;
}
if (string_length(_text))
{
    _xl = _XL1;
    _yt = draw_text_plus(_xl, _XR1, _yt, _text, 652, PI_MENU1);
    _yt += _PAD2;
    _yt += _DIST1;
}
var _IDX0 = 4;
for (_i = _IDX0; _i < RandoGrid_H; _i++)
{
    if (RandoState == RandoState_OTHER && RandoOTHER_state == RandoOTHER_state_ITEMS)
    {
        _text = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor, _i);
    }
    else
    {
        switch (RandoState)
        {
            default:
                _text = ds_grid_get(dg_RandoMAIN_Options, RandoMAIN_cursor, _i);
                break;
            case RandoState_MAIN:
                _text = ds_grid_get(dg_RandoMAIN_Options, RandoMAIN_cursor, _i);
                break;
            case RandoState_ITEM:
                _text = ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, _i);
                break;
            case RandoState_SPELL:
                _text = ds_grid_get(dg_RandoSPELL_Options, RandoSPELL_cursor, _i);
                break;
            case RandoState_DUNGEON:
                _text = ds_grid_get(dg_RandoDUNGEON_Options, RandoDUNGEON_cursor, _i);
                break;
            case RandoState_ENEMY:
                _text = ds_grid_get(dg_RandoENEMY_Options, RandoENEMY_cursor, _i);
                break;
            case RandoState_OTHER:
                _text = ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor, _i);
                break;
            case RandoState_SEED:
                _text = ds_grid_get(dg_RandoSEED_Options, RandoSEED_cursor, _i);
                break;
        }
    }
    if (is_string(_text))
    {
        _yt = draw_text_plus(_XL1, _XR1, _yt, _text, _FONT_SPRITE, PI_MENU1);
        _yt += _PAD2;
        _yt += _DIST1;
    }
    else
    {
        break;
    }
}
