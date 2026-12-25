if (state == state_CLOSED)
{
    exit;
}
var _cursor_XOFF = -8;
var _dg = ds_grid_create(1, 1);
var _SURF = surface_create(480, 270);
surface_set_target(_SURF);
draw_clear_alpha(c_black, 0);
var _x = 0;
var _y = YT0;
var _Main_COUNT = ds_grid_width(dg_Main);
for (var _i = 0; _i < _Main_COUNT; _i++)
{
    _x = ds_grid_get(dg_Main, _i, 0);
    var _text = ds_grid_get(dg_Main, _i, 2);
    var _font_sprite = ds_grid_get(dg_Main, _i, 3);
    var _char_w = sprite_get_width(_font_sprite);
    var _char_h = sprite_get_height(_font_sprite);
    var _pi = PI_DARK1;
    if (ds_grid_get(dg_Main, _i, 4))
    {
        if (ds_grid_get(dg_Main, Main_ENABLE, 5) || _i == Main_ENABLE || _i == Main_DEFAULT)
        {
            _pi = PI_MENU1;
        }
    }
    draw_text_(_x, _y, _text, _font_sprite, _pi);
    if (_i == Main_cursor)
    {
        var _sprite;
        if (menu_state && menu_state == ds_grid_get(dg_Main, _i, 9))
        {
            _sprite = 704;
            _pi = PI_DARK1;
        }
        else
        {
            _sprite = 702;
            _pi = PI_MENU1;
        }
        _x += _cursor_XOFF;
        draw_sprite_(_sprite, 0, _x, _y + (_char_h >> 1), _pi);
    }
    _text = ds_grid_get(dg_Main, _i, 10);
    if (is_string(_text) && (menu_state == menu_focus_Main || !menu_state || menu_state != ds_grid_get(dg_Main, _i, 9)))
    {
        _x = Values_XR - (string_length(_text) * _char_w);
        if (ds_grid_get(dg_Main, Main_ENABLE, 5) && ds_grid_get(dg_Main, _i, 4) && ds_grid_get(dg_Main, _i, 5))
        {
            _pi = PI_MENU1;
        }
        else
        {
            _pi = PI_DARK1;
        }
        draw_text_(_x, _y, _text, _font_sprite, _pi);
    }
    _y += (_char_h + LEADING1);
    if (menu_state && menu_state == ds_grid_get(dg_Main, _i, 9))
    {
        var _cursor = -1;
        switch (ds_grid_get(dg_Main, _i, 9))
        {
            case menu_focus_Brightness:
                ds_grid_copy(_dg, dg_Brightness);
                _cursor = Brightness_cursor;
                break;
            case menu_focus_Saturation:
                ds_grid_copy(_dg, dg_Saturation);
                _cursor = Saturation_cursor;
                break;
            case menu_focus_Scanlines:
                ds_grid_copy(_dg, dg_Scanlines);
                _cursor = Scanlines_cursor;
                break;
            case menu_focus_Bloom:
                ds_grid_copy(_dg, dg_Bloom);
                _cursor = Bloom_cursor;
                break;
            case menu_focus_Blur:
                ds_grid_copy(_dg, dg_Blur);
                _cursor = Blur_cursor;
                break;
        }
        if (_cursor != -1)
        {
            var _count1 = ds_grid_width(_dg);
            for (var _j = 0; _j < _count1; _j++)
            {
                _x = ds_grid_get(_dg, _j, 0);
                _text = ds_grid_get(_dg, _j, 2);
                _font_sprite = ds_grid_get(_dg, _j, 3);
                _char_w = sprite_get_width(_font_sprite);
                _char_h = sprite_get_height(_font_sprite);
                var _c1 = ds_grid_get(dg_Main, Main_ENABLE, 5) && ds_grid_get(_dg, 0, 5) && ds_grid_get(_dg, _j, 4);
                if (_c1)
                {
                    _pi = PI_MENU1;
                }
                else
                {
                    _pi = PI_DARK1;
                }
                draw_text_(_x, _y, _text, _font_sprite, _pi);
                if (_j == _cursor)
                {
                    _x += _cursor_XOFF;
                    draw_sprite_(702, 0, _x, _y + (_char_h >> 1), PI_MENU1);
                }
                _text = ds_grid_get(_dg, _j, 10);
                if (is_string(_text))
                {
                    _x = Values_XR - (string_length(_text) * _char_w);
                    if (_c1)
                    {
                        _pi = PI_MENU1;
                    }
                    else
                    {
                        _pi = PI_DARK1;
                    }
                    draw_text_(_x, _y, _text, _font_sprite, _pi);
                }
                _y += (_char_h + LEADING1);
            }
        }
    }
}
surface_reset_target();
var _val;
if (global.RetroShaders_enabled)
{
    _val = global.RetroShaders_surface_scale;
}
else
{
    _val = 1;
}
draw_surface_stretched(_SURF, 0, 0, surface_get_width(_SURF) * _val, surface_get_height(_SURF) * _val);
surface_free(_SURF);
ds_grid_destroy(_dg);
_dg = undefined;
