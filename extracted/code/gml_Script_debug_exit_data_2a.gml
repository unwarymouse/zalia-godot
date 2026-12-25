for (var i = 0; i < ds_list_size(g.dl_AREA_NAME); i++)
{
    var _area = ds_list_find_value(g.dl_AREA_NAME, i);
    show_debug_message("");
    show_debug_message("");
    show_debug_message("");
    show_debug_message(_area + " ----------------------------------------------");
    for (var j = 0; j < 256; j++)
    {
        var _rm_name = _area + hex_str(j);
        for (var k = 0; k < ds_list_size(g.dl_exit_dirs); k++)
        {
            for (var m = 0; m < 16; m++)
            {
                var _exit_name = hex_str(ds_list_find_value(g.dl_exit_dirs, k) + m);
                _exit_name = _rm_name + _exit_name;
                if (_area == "_EastA_" && inRange(j, 8, 16) && m < 3)
                {
                }
                if (!is_undefined(ds_map_find_value(g.dm_rm, _exit_name + "_Open")))
                {
                    var _goto_name = ds_map_find_value(g.dm_rm, _exit_name + "_goto_reen");
                    if (!area_is_ow(string_copy(_goto_name, 1, string_length("_WestA_"))))
                    {
                        if (is_undefined(ds_map_find_value(g.dm_rm, _goto_name + "_Open")))
                        {
                            var _str = "";
                            _str += (_exit_name + ":   " + _goto_name + ", ");
                            show_debug_message(_str);
                            show_debug_message("");
                        }
                    }
                }
            }
        }
    }
}
show_debug_message("");
show_debug_message("");
show_debug_message("");
show_debug_message("");
for (var i = 0; i < 256; i++)
{
    for (var j = 0; j < 256; j++)
    {
        var _clm = j;
        var _row = i;
        var _rc = _clm + (_row << 8);
        var _exit_name = hex_str(_rc);
        var _data = ds_map_find_value(global.OVERWORLD.dm, _exit_name + "_AccessData");
        if (!is_undefined(_data))
        {
            var _rm_name = ds_map_find_value(global.OVERWORLD.dm, _exit_name + "_RmName");
            for (var k = 0; k < 4; k++)
            {
                var _str_exit_num = string_copy(_data, (k << 1) + 1, 2);
                if (_str_exit_num != "FF")
                {
                    var _goto_name = _rm_name + _str_exit_num;
                    if (is_undefined(ds_map_find_value(g.dm_rm, _goto_name + "_Open")))
                    {
                        var _str = "";
                        _str += (_rm_name + ":   ");
                        _str += (_exit_name + "  -  " + _goto_name + ", ");
                        show_debug_message(_str);
                        show_debug_message("");
                    }
                }
            }
        }
    }
}
