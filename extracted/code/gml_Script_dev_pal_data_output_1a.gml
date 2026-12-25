var _rm_num_max = 63;
var _case = 0;
for (var i = 0; i <= (ds_list_size(g.dl_AREA_NAME) - 1); i++)
{
    show_debug_message("");
    show_debug_message("");
    var _area = ds_list_find_value(g.dl_AREA_NAME, i);
    if (_area == "_TownA_")
    {
        _rm_num_max = 127;
    }
    for (var j = 0; j <= _rm_num_max; j++)
    {
        if (!(j & 15))
        {
            show_debug_message("");
        }
        var _rm_name = _area + hex_str(j);
        if (!is_undefined(ds_map_find_value(g.dm_rm, _rm_name + "_Rm" + "_Num" + "_Game")))
        {
            var _str_show1 = " " + _rm_name + ":   ";
            var _str_show2 = " " + _rm_name + ":   ";
            var _str_show3 = " " + _rm_name + ":   ";
            var _data = ds_map_find_value(p.dm_pal_data, _rm_name);
            if (!is_undefined(_data))
            {
                var _str1 = "";
                var _str2 = "";
                var _str3 = "";
                var _count = string_length(_data) div global.PAL_CHAR_PER_PAL;
                for (var k = 0; k < _count; k++)
                {
                    var _str0 = "";
                    if (k == (_count >> 1))
                    {
                        _str0 += " - ";
                    }
                    else if (k)
                    {
                        _str0 += " ";
                    }
                    _str1 += _str0;
                    _str2 += _str0;
                    _str3 += _str0;
                    var _str_pal = string_copy(_data, (k * _count) + 1, _count);
                    _str1 += _str_pal;
                    _str2 += strR(_str_pal, 3);
                    if (k & 3)
                    {
                        _str3 += strR(_str_pal, 3);
                    }
                }
                if (string_length(_data) > string_length(_str1))
                {
                    _str1 += (" - " + strR(_data, string_length(_str1) + 1));
                }
                _str_show1 += _str1;
                _str_show2 += _str2;
                _str_show3 += _str3;
            }
            _case = 1;
            switch (_case)
            {
                case 0:
                    show_debug_message(_str_show1);
                    break;
                case 1:
                    show_debug_message(_str_show2);
                    break;
                case 2:
                    show_debug_message(_str_show3);
                    break;
                case 3:
                    if (is_undefined(_data))
                    {
                        show_debug_message(_str_show1);
                    }
                    break;
            }
        }
    }
}
