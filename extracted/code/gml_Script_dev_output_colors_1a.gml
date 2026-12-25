repeat (4)
{
    sdm("");
}
var _count = ds_list_size(p.dl_COLOR);
for (var _i = 0; _i < _count; _i++)
{
    var _str = color_str(ds_list_find_value(p.dl_COLOR, _i));
    _str = "dl_COLOR[|$" + hex_str(_i) + "] = $" + _str + ", ";
    _str += ("Luminosity: $" + hex_str(colour_get_value(ds_list_find_value(p.dl_COLOR, _i))));
    _str += (", Brightness $" + hex_str(get_color_brightness(ds_list_find_value(p.dl_COLOR, _i))));
    _str += ";      // ";
    if (!(_i & 15))
    {
        sdm("");
    }
    sdm(_str);
}
repeat (4)
{
    sdm("");
}
_count = ds_list_size(global.dl_COLOR01);
for (var _i = 0; _i < _count; _i++)
{
    var _str = color_str(ds_list_find_value(global.dl_COLOR01, _i));
    _str = "global.dl_COLOR01[|$" + hex_str(_i) + "] = $" + _str + ", ";
    _str += ("Luminosity: $" + hex_str(colour_get_value(ds_list_find_value(global.dl_COLOR01, _i))));
    _str += (", Brightness $" + hex_str(get_color_brightness(ds_list_find_value(global.dl_COLOR01, _i))));
    _str += ";      // ";
    if (!(_i & 15))
    {
        sdm("");
    }
    sdm(_str);
}
repeat (4)
{
    sdm("");
}
