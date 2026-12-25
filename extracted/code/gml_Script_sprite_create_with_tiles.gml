var _arg = 0;
var _TSIDX_DATA = argument[_arg++];
var _TSRC_DATA = argument[_arg++];
var _return_spr = 0;
var _Char_COUNT = string_length(_TSRC_DATA);
if (_Char_COUNT < 2)
{
    return _return_spr;
}
if (_Char_COUNT & 1)
{
    _Char_COUNT--;
    _TSRC_DATA = string_copy(_TSRC_DATA, 1, _Char_COUNT);
}
var _Tile_COUNT = _Char_COUNT >> 1;
var _count = string_length(_TSIDX_DATA);
if (_count < _Char_COUNT)
{
    _TSIDX_DATA += string_repeat("F", max(0, _Char_COUNT - _count));
}
else if (_count > _Char_COUNT)
{
    _TSIDX_DATA = string_copy(_TSIDX_DATA, 1, _Char_COUNT);
}
var _RCOFF_DATA = string_repeat("0", _Char_COUNT);
if (argument_count > _arg)
{
    _RCOFF_DATA = argument[_arg++];
    _count = string_length(_RCOFF_DATA);
    if (_count < _Char_COUNT)
    {
        _RCOFF_DATA += string_repeat("F", max(0, _Char_COUNT - _count));
    }
    else if (_count > _Char_COUNT)
    {
        _RCOFF_DATA = string_copy(_RCOFF_DATA, 1, _Char_COUNT);
    }
}
var _FLIP_DATA = string_repeat("0", _Char_COUNT);
if (argument_count > _arg)
{
    _FLIP_DATA = argument[_arg++];
    _count = string_length(_FLIP_DATA);
    if (_count < _Char_COUNT)
    {
        _FLIP_DATA += string_repeat("0", _Char_COUNT - _count);
    }
    else if (_count > _Char_COUNT)
    {
        _FLIP_DATA = string_copy(_FLIP_DATA, 1, _Char_COUNT);
    }
}
var _CLMS = 1;
var _ROWS = 1;
for (var _i = 0; _i < _Tile_COUNT; _i++)
{
    var _rcoff = str_hex(_RCOFF_DATA, _i);
    var _clm = (_rcoff >> 0) & 15;
    var _row = (_rcoff >> 4) & 15;
    if ((_clm + 1) > _CLMS)
    {
        _CLMS = _clm + 1;
    }
    if ((_row + 1) > _ROWS)
    {
        _ROWS = _row + 1;
    }
}
var _flip = 0;
var _SPR_W = _CLMS << 3;
var _SPR_H = _ROWS << 3;
var _SURF_W = _SPR_W;
var _SURF_H = _SPR_H;
var _SURF = surface_create(_SURF_W, _SURF_H);
surface_set_target(_SURF);
draw_clear_alpha(c_white, 0);
for (var _i = 0; _i < _Tile_COUNT; _i++)
{
    var _tileset = str_hex(_TSIDX_DATA, _i);
    _tileset = ds_list_find_value(g.dl_tileset, _tileset);
    _flip = str_hex(_FLIP_DATA, _i);
    var _xscale = (_flip >> 0) & 15;
    _xscale = -sign_(_xscale);
    var _yscale = (_flip >> 4) & 15;
    _yscale = -sign_(_yscale);
    var _rcoff = str_hex(_RCOFF_DATA, _i);
    var _clm = (_rcoff >> 0) & 15;
    var _row = (_rcoff >> 4) & 15;
    _clm += !_xscale;
    _row += !_yscale;
    var _x = _clm << 3;
    var _y = _row << 3;
    var _tsrc = str_hex(_TSRC_DATA, _i);
    var _tsx = ((_tsrc >> 0) & 15) << 3;
    var _tsy = ((_tsrc >> 4) & 15) << 3;
    draw_background_part_ext(_tileset, _tsx, _tsy, 8, 8, _x, _y, _xscale, _yscale, c_white, 1);
}
_return_spr = sprite_create_from_surface(_SURF, 0, 0, _SPR_W, _SPR_H, false, false, _SPR_W >> 1, _SPR_H >> 1);
sprite_set_offset(_return_spr, sprite_get_width(_return_spr) >> 1, sprite_get_height(_return_spr) >> 1);
draw_clear_alpha(c_white, 0);
surface_reset_target();
surface_free(_SURF);
return _return_spr;
