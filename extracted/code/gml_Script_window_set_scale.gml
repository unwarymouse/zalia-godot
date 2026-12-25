var _scale = max(g.WindowScale_MIN, abs(round(argument0)));
if ((480 * _scale) > (display_get_width() - g.WINDOW_PAD) || (270 * _scale) > (display_get_height() - g.WINDOW_PAD))
{
    _scale = max(g.WindowScale_MIN, _scale - 1);
}
if (window_get_scale() != _scale)
{
    g.WindowScale_scale = _scale;
    window_set_size(480 * _scale, 270 * _scale);
    return 1;
}
return 0;
