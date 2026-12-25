var _str = "";
var _val = 0;
var _w = ds_grid_width(global.OVERWORLD.dg_solid);
var _h = ds_grid_height(global.OVERWORLD.dg_solid);
_str = "";
for (var i = 0; i < _h; i++)
{
    if (i && !(i & 15))
    {
        _str += string_repeat("-", _w);
        show_debug_message(_str);
        _str = "";
    }
    for (var j = 0; j < _w; j++)
    {
        _val = ds_grid_get(global.OVERWORLD.dg_solid, j, i);
        if (_val)
        {
            _str += (" " + hex_str(_val));
        }
        else
        {
            _str += " __";
        }
        if (j && (j & 15) == 15 && (j + 1) != _w)
        {
            _str += " |";
        }
    }
    show_debug_message(_str);
    _str = "";
}
