if (!surface_exists(val(ds_map_find_value(global.FallScene_dm, "1_Image"), -1)) || !surface_exists(val(ds_map_find_value(global.FallScene_dm, "2_Image"), -1)))
{
    var _STRIPE_W = val(ds_map_find_value(global.FallScene_dm, "_Stripe_Width"), 8);
    var _TS = 1;
    var _dl_COLORS = ds_list_create();
    ds_list_add(_dl_COLORS, C_WHT0, C_RED0, C_BLU0);
    var _dl_COLORS_SIZE = ds_list_size(_dl_COLORS);
    var _surf = -1;
    var _type_ = "1";
    if (!surface_exists(val(ds_map_find_value(global.FallScene_dm, _type_ + "_Image"), -1)))
    {
        var _w1 = val(ds_map_find_value(global.FallScene_dm, _type_ + "_Image" + "_Width"));
        var _h1 = val(ds_map_find_value(global.FallScene_dm, _type_ + "_Image" + "_Height"));
        _surf = surface_create(_w1, _h1);
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        draw_sprite_(525, 0, 0, 0, -1, _w1, _h1, global.FallScene_BACKGROUND_COLOR);
        var _ts_xl = 104;
        var _ts_yt = 120;
        var _w = viewW();
        _w -= (_w div 3);
        _w -= 32;
        var _x = (_w1 >> 1) - (_w >> 1);
        var _i = (_h1 div _STRIPE_W) - 1;
        while (_i >= 0)
        {
            var _y = _STRIPE_W * _i;
            var _color = ds_list_find_value(_dl_COLORS, _i % _dl_COLORS_SIZE);
            draw_sprite_(525, 0, _x, _y, -1, _w, _STRIPE_W, _color);
            draw_background_part_ext(_TS, _ts_xl, _ts_yt, 8, 8, _x, _y, -1, 1, _color, 1);
            draw_background_part_ext(_TS, _ts_xl, _ts_yt, 8, 8, _x + _w, _y, 1, 1, _color, 1);
            _i--;
        }
        ds_map_set(global.FallScene_dm, _type_ + "_Image", surface_create(_w1, _h1));
        surface_copy(ds_map_find_value(global.FallScene_dm, _type_ + "_Image"), 0, 0, _surf);
        surface_reset_target();
        surface_free(_surf);
    }
    _type_ = "2";
    if (!surface_exists(val(ds_map_find_value(global.FallScene_dm, _type_ + "_Image"), -1)))
    {
        var _w1 = val(ds_map_find_value(global.FallScene_dm, _type_ + "_Image" + "_Width"));
        var _h1 = val(ds_map_find_value(global.FallScene_dm, _type_ + "_Image" + "_Height"));
        _surf = surface_create(_w1, _h1);
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        draw_sprite_(525, 0, 0, 0, -1, _w1, _h1, global.FallScene_BACKGROUND_COLOR);
        var _ts_xl = 120;
        var _ts_yt = 96;
        var _h = viewH();
        _h -= (_h div 3);
        _h -= 32;
        var _y = (_h1 >> 1) - (_h >> 1);
        var _i = (_w1 div _STRIPE_W) - 1;
        while (_i >= 0)
        {
            var _x = _STRIPE_W * _i;
            var _color = ds_list_find_value(_dl_COLORS, _i % _dl_COLORS_SIZE);
            draw_sprite_(525, 0, _x, _y, -1, _STRIPE_W, _h, _color);
            draw_background_part_ext(_TS, _ts_xl, _ts_yt, 8, 8, _x, _y - 8, 1, 1, _color, 1);
            draw_background_part_ext(_TS, _ts_xl, _ts_yt, 8, 8, _x, _y + _h + 8, 1, -1, _color, 1);
            _i--;
        }
        ds_map_set(global.FallScene_dm, _type_ + "_Image", surface_create(_w1, _h1));
        surface_copy(ds_map_find_value(global.FallScene_dm, _type_ + "_Image"), 0, 0, _surf);
        surface_reset_target();
        surface_free(_surf);
    }
    ds_list_destroy(_dl_COLORS);
    _dl_COLORS = undefined;
}
if (!global.App_frame_count)
{
    var _surf = -1;
    with (global.pc)
    {
        var _c_wht = p.C_WHT0_;
        var _c_red = p.C_RED0_;
        var _c_blu = p.C_BLU0_;
        _surf = surface_create(Spritesheet_W, Spritesheet_H);
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        var _count = val(ds_map_find_value(dm_skins, "_Set_Count"));
        for (var _i = 0; _i < _count; _i++)
        {
            var _datakey = val(ds_map_find_value(dm_skins, hex_str(_i) + "_Datakey"), "undefined");
            var _sprite = ds_map_find_value(dm_skins, _datakey + "_Sprite");
            if (is_undefined(ds_map_find_value(dm_skins, _datakey + "_Palette")) && is_undefined(ds_map_find_value(dm_skins, hex_str(_i) + "_Palette")))
            {
                if (val(ds_map_find_value(dm_skins, hex_str(_i) + "_source_is_file")))
                {
                    if (is_undefined(_sprite))
                    {
                        continue;
                    }
                    draw_sprite_part(_sprite, 0, 15 * Spritesheet_W, 15 * Spritesheet_H, Spritesheet_W, Spritesheet_H, 0, 0);
                }
                else
                {
                    draw_sprite_(_sprite, 63, Spritesheet_W >> 1, Spritesheet_H >> 1);
                }
                var _palette = "";
                for (var _j = 0; _j < 3; _j++)
                {
                    _c_wht = p.C_WHT0_;
                    _c_red = p.C_RED0_;
                    _c_blu = p.C_BLU0_;
                    var _y = _j * 5;
                    for (var _k = 0; _k < 3; _k++)
                    {
                        var _x = _k * 4;
                        var _val = surface_getpixel(_surf, _x, _y);
                        _val = color_str(_val);
                        switch (_k)
                        {
                            case 0:
                                _c_wht = _val;
                                break;
                            case 1:
                                _c_red = _val;
                                break;
                            case 2:
                                _c_blu = _val;
                                break;
                        }
                    }
                    _palette += build_pal(_c_wht, _c_red, _c_blu, p.C_BLK1, p.C_SWDH, -2, -2, -2);
                }
                ds_map_set(dm_skins, _datakey + "_Palette", _palette);
            }
        }
        surface_reset_target();
        surface_free(_surf);
    }
}
if (!global.palette_image_IS_SURFACE && !global.App_frame_count)
{
    var _surf = -1;
    var _w1 = string_length(pal_rm_def) div global.PAL_CHAR_PER_PAL;
    var _h1 = global.COLORS_PER_PALETTE;
    _surf = surface_create(_w1, _h1);
    surface_set_target(_surf);
    draw_clear_alpha(c_black, 0);
    draw_clear(C_BLK1);
    global.palette_image = sprite_create_from_surface(_surf, 0, 0, _w1, _h1, false, false, 0, 0);
    surface_reset_target();
    surface_free(_surf);
}
