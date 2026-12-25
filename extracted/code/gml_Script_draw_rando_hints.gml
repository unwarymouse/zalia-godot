var _FOUND_NUMS = val(ds_map_find_value(g.dm_RandoHintsRecorder, "_Found_Hint_Num"), "");
var _pi = global.PI_GUI2;
var _PI_FOUND1 = add_pi_permut(_pi, "RBWGMKYC", "draw_rando_hints() dark text 1");
var _PI_FOUND2 = _pi;
var _FOUND_COUNT = string_length(_FOUND_NUMS) >> 1;
var _HEADER_TEXT = "--- HINTS ---";
var _CLMS = g.RandoHintsRecorder_W >> 3;
var _XL0 = get_menu_x() - 8 - g.RandoHintsRecorder_W;
_XL0 = max(_XL0, viewXL() + 8);
_XL0 = (_XL0 >> 3) << 3;
var _XL1 = _XL0 + 8 + 2;
var _xl = _XL0;
var _YT0 = viewYT() + g.PAUSE_MENU.Y_BASE;
var _YT1 = _YT0 + 8;
var _YT2 = _YT1 + 8 + 3;
var _yt = _YT0;
var _DIST1 = g.RandoHintsRecorder_Font_CHAR_SIZE + 2;
var _count = max(_FOUND_COUNT, 1);
var _H = 16;
_H += 8;
_H += 4;
_H += (_count * g.RandoHintsRecorder_Font_CHAR_SIZE);
_H += ((_count - 1) * 2);
_H = ((_H div 8) << 3) + (sign(_H % 8) << 3);
var _ROWS = _H >> 3;
draw_sprite_(525, 0, _XL0, _YT0, -1, g.RandoHintsRecorder_W, _H, 0);
_count = string_length(_HEADER_TEXT);
_count += (_count & 1);
for (var _i = 0; _i < _ROWS; _i++)
{
    for (var _j = 0; _j < _CLMS; _j++)
    {
        var _type = !_i || _i == (_ROWS - 1);
        _type |= ((!_j || _j == (_CLMS - 1)) << 1);
        if (_type)
        {
            _xl = _XL0 + (_j << 3);
            _yt = _YT0 + (_i << 3);
            draw_background_part_ext_(global.PI_GUI1, 31, (_type - 1) << 3, 16, 8, 8, _xl, _yt, 1, 1);
        }
    }
}
_xl = _XL0 + ((_CLMS << 3) >> 1);
_xl -= ((string_length(_HEADER_TEXT) << 3) >> 1);
_yt = _YT1;
draw_text_(_xl, _yt, _HEADER_TEXT, ds_list_find_value(global.dl_game_font, global.game_font_idx), global.PI_GUI1);
if (!_FOUND_COUNT)
{
    _xl = _XL1;
    _yt = _YT2;
    draw_text_(_xl, _yt, "NO HINTS FOUND YET!", g.RandoHintsRecorder_Font_SPRITE, global.PI_GUI1);
    exit;
}
_xl = _XL1;
_yt = _YT2;
for (var _i = 0; _i < _FOUND_COUNT; _i++)
{
    var _num_ = string_copy(_FOUND_NUMS, (_i << 1) + 1, 2);
    var _item = ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + _num_ + "_Item");
    if (!is_undefined(_item))
    {
        var _item_found = val(ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + _num_ + "_Item" + "_Found"));
        _xl = _XL1;
        var _text = val(ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + _num_ + "_Text" + "01"), "UNDEFINED");
        var _color;
        if (_item_found)
        {
            _color = p.C_GRY3;
        }
        else
        {
            _color = p.C_WHT1;
        }
        draw_text_(_xl, _yt, _text, g.RandoHintsRecorder_Font_SPRITE, -1, _color);
        _xl += (string_length(_text) * g.RandoHintsRecorder_Font_CHAR_SIZE);
        _text = val(ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + _num_ + "_Item"), "UNDEFINED");
        _text = string_letters(_text);
        if (_item_found)
        {
            _color = p.C_GRY2;
        }
        else
        {
            _color = p.C_GRN2;
        }
        draw_text_(_xl, _yt, _text, g.RandoHintsRecorder_Font_SPRITE, -1, _color);
        _xl += (string_length(_text) * g.RandoHintsRecorder_Font_CHAR_SIZE);
        _text = val(ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + _num_ + "_Text" + "02"), "UNDEFINED");
        if (_item_found)
        {
            _color = p.C_GRY3;
        }
        else
        {
            _color = p.C_WHT1;
        }
        draw_text_(_xl, _yt, _text, g.RandoHintsRecorder_Font_SPRITE, -1, _color);
        _yt += _DIST1;
    }
}
