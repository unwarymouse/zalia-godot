var _DUNGEON_COUNT = 6;
var _CLMS = 14;
var _XL0 = viewXL() + 48;
var _XL1 = _XL0 + 8;
var _xl = _XL0;
var _YDIST1 = 12;
var _YT0 = viewYT() + 48;
var _YT1 = _YT0 + 8;
var _YT2 = _YT1 + 16;
var _yt = _YT0;
var _H = 32 + (_DUNGEON_COUNT * _YDIST1);
_H += (sign(_H & 7) << 3);
var _ROWS = _H >> 3;
draw_sprite_(525, 0, _XL0, _YT0, -1, _CLMS << 3, _H, 0);
for (var _i = 0; _i < _ROWS; _i++)
{
    for (var _j = 0; _j < _CLMS; _j++)
    {
        var _type = !_i || _i == (_ROWS - 1);
        _type |= ((!_j || _j == (_CLMS - 1)) << 1);
        if (!_type)
        {
            continue;
        }
        _xl = _XL0 + (_j << 3);
        _yt = _YT0 + (_i << 3);
        draw_background_part_ext_(global.PI_GUI1, 31, (_type - 1) << 3, 16, 8, 8, _xl, _yt, 1, 1);
    }
}
var _text = "--- KEYS ---";
_xl = _XL1;
_yt = _YT1;
draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
_xl = _XL1;
_yt = _YT2;
for (var _i = 1; _i <= _DUNGEON_COUNT; _i++)
{
    _xl = _XL1;
    _text = "P" + string(_i);
    draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    _xl += (string_length(_text) << 3);
    _xl += 16;
    _text = string(get_key_count_acquired(_i));
    draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    _xl += (string_length(_text) << 3);
    draw_sprite_(662, 0, _xl, _yt, global.PI_GUI1);
    _xl += 8;
    var _count = val(ds_map_find_value(g.dm_spawn, "_Dungeon" + hex_str(_i) + "_Key" + "_Count"));
    _text = string(_count);
    draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    _xl += (string_length(_text) << 3);
    _xl += 16;
    draw_sprite_(673, 0, _xl + 4, _yt + 4, global.PI_GUI1);
    _xl += 8;
    draw_text_(_xl, _yt, "*", -1, global.PI_GUI1);
    _xl += 8;
    _text = string(get_key_count(_i));
    draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    _yt += _YDIST1;
}
