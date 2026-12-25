var _base_hue = argument[0];
if (_base_hue < 0)
{
    _base_hue = irandom(255);
}
_base_hue &= 255;
var _hue = _base_hue;
var _sat;
if (argument[0] == -2)
{
    _sat = 0;
}
else
{
    _low = 48;
    _mid = 80;
    _high = 112;
    _min = choose(_low, _low, _mid, _mid, _mid, _mid, _mid, _high, _high, _high, _high, _high, _high, _high);
    _max = 232;
    _sat = _min + irandom(_max - _min);
}
var _low = 27;
var _mid = 48;
var _high = 67;
var _min = choose(_low, _low, _mid, _mid, _mid, _mid, _mid, _mid, _high, _high, _high, _high, _high);
var _max = 119;
var _lum = _min + irandom(_max - _min);
var _color_mid = make_colour_hsv(_hue, _sat, _lum);
switch (_color_mid)
{
    case p.C_WHT0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (13 * p.ColorGrid_CLMS) + 4);
        break;
    case p.C_RED0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (12 * p.ColorGrid_CLMS) + 1);
        break;
    case p.C_BLU0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (3 * p.ColorGrid_CLMS) + 2);
        break;
    case p.C_GRN0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (7 * p.ColorGrid_CLMS) + 1);
        break;
    case p.C_YLW0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (9 * p.ColorGrid_CLMS) + 2);
        break;
    case p.C_MGN0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (0 * p.ColorGrid_CLMS) + 1);
        break;
    case p.C_BLK0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (13 * p.ColorGrid_CLMS) + 2);
        break;
    case p.C_CYN0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (5 * p.ColorGrid_CLMS) + 2);
        break;
    case global.C_ALPHA0:
        _color_mid = ds_list_find_value(global.dl_COLOR01, (13 * p.ColorGrid_CLMS) + 5);
        break;
}
_hue = _base_hue + 256;
_hue += (irandom(31) * choose(1, -1));
_hue = _hue % 256;
if (argument[0] == -2)
{
    _sat = 0;
}
else
{
    var _val = 160;
    _min = max(24, colour_get_saturation(_color_mid) - _val);
    _max = min(240, colour_get_saturation(_color_mid) + _val);
    _sat = _min + irandom(_max - _min);
    _sat = clamp(_sat, 0, 255);
}
_lum = colour_get_value(_color_mid);
_lum += (48 + irandom(48));
_lum = clamp(_lum, 0, 255);
var _color_hgh = make_colour_hsv(_hue, _sat, _lum);
switch (_color_hgh)
{
    case p.C_WHT0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (13 * p.ColorGrid_CLMS) + 9);
        break;
    case p.C_RED0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (12 * p.ColorGrid_CLMS) + 3);
        break;
    case p.C_BLU0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (3 * p.ColorGrid_CLMS) + 3);
        break;
    case p.C_GRN0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (7 * p.ColorGrid_CLMS) + 2);
        break;
    case p.C_YLW0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (9 * p.ColorGrid_CLMS) + 3);
        break;
    case p.C_MGN0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (0 * p.ColorGrid_CLMS) + 3);
        break;
    case p.C_BLK0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (13 * p.ColorGrid_CLMS) + 7);
        break;
    case p.C_CYN0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (5 * p.ColorGrid_CLMS) + 3);
        break;
    case global.C_ALPHA0:
        _color_hgh = ds_list_find_value(global.dl_COLOR01, (13 * p.ColorGrid_CLMS) + 7);
        break;
}
_hue = _base_hue + 256;
_hue += (irandom(31) * choose(1, -1));
_hue = _hue % 256;
if (argument[0] == -2)
{
    _sat = 0;
}
else
{
    var _val = 160;
    _min = max(24, colour_get_saturation(_color_mid) - _val);
    _max = min(240, colour_get_saturation(_color_mid) + _val);
    _sat = _min + irandom(_max - _min);
}
_lum = colour_get_value(_color_mid);
_lum = floor(_lum * 0.33);
_lum = clamp(_lum, 0, 255);
var _color_shd = make_colour_hsv(_hue, _sat, _lum);
switch (_color_shd)
{
    case p.C_WHT0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_RED0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_BLU0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_GRN0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_YLW0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_MGN0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_BLK0:
        _color_shd = p.C_BLK1;
        break;
    case p.C_CYN0:
        _color_shd = p.C_BLK1;
        break;
    case global.C_ALPHA0:
        _color_shd = p.C_BLK1;
        break;
}
return build_pal(_color_hgh, _color_mid, _color_shd, p.C_BLK1, _color_hgh, _color_mid, _color_shd, p.C_BLK1);
