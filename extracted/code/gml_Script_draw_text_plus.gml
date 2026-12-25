var _i = 0;
var _XL = argument[_i++];
var _XR = argument[_i++];
var _YT = argument[_i++];
var _text = argument[_i++];
var _FONT = argument[_i++];
var _PI = 0;
if (argument_count > _i)
{
    _PI = argument[_i++];
}
var _FONT_W = sprite_get_width(_FONT);
var _FONT_H = sprite_get_height(_FONT);
var _DIST1 = _FONT_H;
_DIST1 += 2;
if (argument_count > _i)
{
    _DIST1 += argument[_i++];
}
var _xl = _XL;
var _yt = _YT;
if (_PI)
{
    pal_swap_set(global.palette_image, _PI);
}
while (1)
{
    var _len = string_length(_text);
    if (!_len)
    {
        break;
    }
    var _pos_space = string_pos(" ", _text);
    var _pos_end_line = string_pos(g.CHAR_END_LINE3, _text);
    var _pos;
    if (_pos_space && _pos_end_line)
    {
        _pos = min(_pos_space, _pos_end_line);
    }
    else if (_pos_space || _pos_end_line)
    {
        _pos = max(_pos_space, _pos_end_line);
    }
    else
    {
        _pos = 0;
    }
    if (_pos != 1)
    {
        var _word;
        if (!_pos)
        {
            _word = _text;
        }
        else
        {
            _word = string_copy(_text, 1, _pos - 1);
        }
        var _dist1 = string_length(_word) * _FONT_W;
        if ((_xl + _dist1) >= _XR)
        {
            _xl = _XL;
            _yt += _DIST1;
        }
        draw_text_(_xl, _yt, _word, _FONT);
        _xl += _dist1;
    }
    _xl += _FONT_W;
    if (_pos && _pos < _len)
    {
        _text = string_copy(_text, _pos + 1, _len - _pos);
        if (_pos == _pos_end_line || _xl >= _XR)
        {
            _xl = _XL;
            _yt += _DIST1;
        }
    }
    else
    {
        break;
    }
}
if (_PI)
{
    pal_swap_reset();
}
_yt += _FONT_H;
return _yt;
