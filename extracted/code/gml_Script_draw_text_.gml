var _i = 0;
var _XL = argument[_i++];
var _YT = argument[_i++];
var _TEXT = string_upper(argument[_i++]);
var _LEN = string_length(_TEXT);
if (!_LEN)
{
    exit;
}
var _TEXT_SPRITE = ds_list_find_value(global.dl_game_font, global.game_font_idx);
if (argument_count > _i && argument[_i++])
{
    _TEXT_SPRITE = argument[_i - 1];
}
var _TEXT_PI = global.PI_GUI1;
if (argument_count > _i)
{
    _TEXT_PI = argument[_i++];
}
var _TEXT_COLOR = -1;
if (argument_count > _i)
{
    _TEXT_COLOR = argument[_i++];
    _TEXT_PI = -1;
}
var _text_sprite = _TEXT_SPRITE;
var _xscale = 1;
var _yscale = 1;
var _char = "";
var _char_w = sprite_get_width(_text_sprite);
var _char_h = sprite_get_height(_text_sprite);
var _x_off = 0;
var _y_off = 0;
if (_TEXT_PI >= 0)
{
    pal_swap_set(global.palette_image, _TEXT_PI);
}
for (_i = 1; _i <= _LEN; _i++)
{
    _char = string_char_at(_TEXT, _i);
    var _sub_image = string_pos(_char, " _/\()*+-.,:'%&!?0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ") - 1;
    if (g._YxY_)
    {
        var _j = (g._UxU_ + _i) % ds_grid_width(g.dg_YxY_);
        _text_sprite = ds_grid_get(g.dg_YxY_, _j, 0);
        _char_w = sprite_get_width(_text_sprite);
        _char_h = sprite_get_height(_text_sprite);
        _yscale = ds_grid_get(g.dg_YxY_, _i - 1, 2);
    }
    if (_char != " ")
    {
        if (_char == "" || !_sub_image)
        {
            _text_sprite = 664;
            _sub_image = 0;
        }
        var _x = _XL + _x_off;
        if (!_xscale)
        {
            _x += _char_w;
        }
        var _y = _YT + _y_off;
        if (!_yscale)
        {
            _y += _char_h;
        }
        if (_TEXT_COLOR >= 0)
        {
            draw_sprite_(_text_sprite, _sub_image, _x, _y, -1, _xscale, _yscale, _TEXT_COLOR);
        }
        else
        {
            draw_sprite_(_text_sprite, _sub_image, _x, _y, -1, _xscale, _yscale);
        }
    }
    _x_off += _char_w;
    if (_char == "#")
    {
        _x_off = 0;
        _y_off += (_char_h << 1);
    }
}
if (_TEXT_PI >= 0)
{
    pal_swap_reset();
}
