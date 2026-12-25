ds_map_set(dm_options, argument0 + "_Count", argument1);
for (var _i = 0; _i < argument1; _i++)
{
    var _dk = argument0 + hex_str(_i);
    var _j = 0;
    while (1)
    {
        var _text = ds_map_find_value(dm_options, _dk + "_State" + hex_str(_j) + "_Text");
        if (is_undefined(_text))
        {
            break;
        }
        ds_map_set(dm_options, _dk + "_State" + "_Count", ++_j);
    }
    _j = 0;
    while (1)
    {
        var _text = ds_map_find_value(dm_options, _dk + "_Description" + hex_str(_j));
        if (is_undefined(_text))
        {
            break;
        }
        ds_map_set(dm_options, _dk + "_Description" + "_Count", ++_j);
    }
}
