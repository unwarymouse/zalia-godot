var _YT0 = argument[0];
var _DIST1 = 6;
var _option_is_avail = 0;
var _option_state = 0;
var _DK0 = "Rando";
var _yt1 = _YT0;
_yt1 += _DIST1;
var _COUNT0 = val(ds_map_find_value(dm_options, _DK0 + "_Count"));
for (var _i = 0; _i < _COUNT0; _i++)
{
    var _font = val(ds_map_find_value(dm_options, _DK0 + hex_str(_i) + "_Font"), FONT2);
    var _font_w = sprite_get_width(_font);
    var _font_h = sprite_get_height(_font);
    switch (_i)
    {
        case Rando_BACK:
            _yt1 += 6;
            break;
    }
    if ((_yt1 + _font_h) >= MenuWindow_yb)
    {
        break;
    }
    _option_is_avail = OptionsMenu_option_is_avail(menu_state_RANDO, _i);
    var _text = val(ds_map_find_value(dm_options, _DK0 + hex_str(_i) + "_Option" + "_Text"), "undefined");
    var _pi;
    if (!_option_is_avail)
    {
        _pi = PI_DARK2;
    }
    else if (_i == Rando_cursor)
    {
        _pi = PI_MENU1;
    }
    else
    {
        _pi = PI_MENU2;
    }
    draw_text_(TextArea1_xl, _yt1, _text, _font, _pi);
    var _dk = _DK0 + hex_str(_i) + "_State";
    _option_state = -1;
    _text = 0;
    switch (_i)
    {
        case Rando_MARK_ACQUIRED:
            _option_state = global.MarkItemLocations_state;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_HINTS:
            _option_state = global.RandoHints_enabled;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_MAPS_SHOW_KEYS:
            _option_state = g.RandoKeys_MAP_items_show_keys;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_ENEMY_RANDO:
            _option_state = global.EnemyRando_enabled;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_DUNGEON_TILESETS:
            _option_state = global.RandoDungeonTilesets_enabled;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_OW_BIOMES:
            _option_state = global.can_rando_ow_tsrc;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_SCENES:
            _option_state = global.SceneRando_enabled;
            _text = val(ds_map_find_value(dm_options, _dk + hex_str(_option_state) + "_Text"), "undefined");
            break;
        case Rando_PALETTE:
            _text = string(g.RandoPalette_state);
            if (!_option_is_avail)
            {
                _pi = PI_DARK2;
            }
            else if (_i == Rando_cursor)
            {
                _pi = PI_MENU1;
            }
            else
            {
                _pi = PI_MENU2;
            }
            break;
        case Rando_DUNGEONS_REQUIREMENT:
            _text = string(val(ds_map_find_value(global.dm_save_file_settings, "_Crystal_Required_Count"), global.RandoDungeonRequirement_MAX));
            break;
    }
    if (_option_state != -1)
    {
        if (!_option_is_avail)
        {
            _pi = PI_DARK2;
        }
        else if (_i == Rando_cursor)
        {
            _pi = PI_MENU1;
        }
        else if (!_option_state)
        {
            _pi = PI_DARK1;
        }
        else
        {
            _pi = PI_MENU2;
        }
    }
    if (_text != 0)
    {
        var _xl = TextArea2_xr;
        _xl -= (string_length(_text) * _font_w);
        draw_text_(_xl, _yt1, _text, _font, _pi);
    }
    if (_i == Rando_cursor)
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
    var _dk = _DK0 + hex_str(Rando_cursor) + "_Description";
    var _count = val(ds_map_find_value(dm_options, _dk + "_Count"));
    if (_count)
    {
        var _xl = TextArea1_xl;
        var _yt = _yt1;
        if (Rando_cursor == Rando_MAPS_SHOW_KEYS)
        {
            var _x = drawX;
            _x += 8;
            _x += 1;
            _x += 4;
            var _y = _yt;
            _y += 8;
            draw_sprite_(447, 0, _x, _y, global.PI_MOB_ORG);
            _x += 8;
            _x += 2;
            draw_sprite_(448, 0, _x, _y, global.PI_MOB_ORG);
            _xl = _x;
            _xl += 4;
            _xl += 3;
            _xl = max(_xl, TextArea1_xl);
        }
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
