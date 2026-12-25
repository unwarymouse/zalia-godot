var _STR1 = "TOWN RANDO ";
var _z1 = 0;
var _z2 = 0;
var _z3 = 0;
var _Z1 = 0;
var _Z2 = 0;
var _Z3 = 0;
if (DEBUG)
{
    repeat (3)
    {
        show_debug_message("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "--- TOWN LOCATION RANDO ---";
    show_debug_message(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
}
random_set_seed(Rando_SEED);
ds_list_clear(dl_list1);
ds_list_add(dl_list1, "_Rauru");
ds_list_add(dl_list1, "_Ruto");
ds_list_add(dl_list1, "_Saria");
ds_list_add(dl_list1, "_Mido");
ds_list_add(dl_list1, "_Nabooru");
ds_list_add(dl_list1, "_Darunia");
ds_list_add(dl_list1, "_New_Kasuto");
ds_list_add(dl_list1, "_Old_Kasuto");
ds_list_copy(dl_list2, dl_list1);
ds_list_shuffle(dl_list2);
if (_Z3)
{
    show_debug_message("g.OWRC_TOWN_RAUR1 $" + hex_str(g.OWRC_TOWN_RAUR1));
    show_debug_message("g.OWRC_TOWN_RUTO1 $" + hex_str(g.OWRC_TOWN_RUTO1));
    show_debug_message("g.OWRC_TOWN_SARI1 $" + hex_str(g.OWRC_TOWN_SARI1));
    show_debug_message("g.OWRC_TOWN_MIDO1 $" + hex_str(g.OWRC_TOWN_MIDO1));
    show_debug_message("g.OWRC_TOWN_NABO1 $" + hex_str(g.OWRC_TOWN_NABO1));
    show_debug_message("g.OWRC_TOWN_DARU1 $" + hex_str(g.OWRC_TOWN_DARU1));
    show_debug_message("g.OWRC_TOWN_NEWK1 $" + hex_str(g.OWRC_TOWN_NEWK1));
    show_debug_message("g.OWRC_TOWN_OLDK1 $" + hex_str(g.OWRC_TOWN_OLDK1));
    show_debug_message("g.OWRC_TOWN_BULB1 $" + hex_str(g.OWRC_TOWN_BULB1));
}
var _dl_list1_COUNT = ds_list_size(dl_list1);
for (var _i = 0; _i < _dl_list1_COUNT; _i++)
{
    var _town_name1 = ds_list_find_value(dl_list1, _i);
    var _town_name2 = ds_list_find_value(dl_list2, _i);
    ds_map_set(dm_save_data, "_Town_Rando" + _town_name2 + "A", _town_name1);
    ds_map_set(dm_save_data, "_Town_Rando" + _town_name1 + "B", _town_name2);
    if (_town_name1 != _town_name2)
    {
        var _owrc1;
        switch (_town_name1)
        {
            default:
                _owrc1 = 32896;
                break;
            case "_Rauru":
                _owrc1 = g.OWRC_TOWN_RAUR1;
                break;
            case "_Ruto":
                _owrc1 = g.OWRC_TOWN_RUTO1;
                break;
            case "_Saria":
                _owrc1 = g.OWRC_TOWN_SARI1;
                break;
            case "_Mido":
                _owrc1 = g.OWRC_TOWN_MIDO1;
                break;
            case "_Nabooru":
                _owrc1 = g.OWRC_TOWN_NABO1;
                break;
            case "_Darunia":
                _owrc1 = g.OWRC_TOWN_DARU1;
                break;
            case "_New_Kasuto":
                _owrc1 = g.OWRC_TOWN_NEWK1;
                break;
            case "_Old_Kasuto":
                _owrc1 = g.OWRC_TOWN_OLDK1;
                break;
            case "_Bulblin":
                _owrc1 = g.OWRC_TOWN_BULB1;
                break;
        }
        var _owrc2;
        switch (_town_name2)
        {
            default:
                _owrc2 = 32896;
                break;
            case "_Rauru":
                _owrc2 = g.OWRC_TOWN_RAUR1;
                break;
            case "_Ruto":
                _owrc2 = g.OWRC_TOWN_RUTO1;
                break;
            case "_Saria":
                _owrc2 = g.OWRC_TOWN_SARI1;
                break;
            case "_Mido":
                _owrc2 = g.OWRC_TOWN_MIDO1;
                break;
            case "_Nabooru":
                _owrc2 = g.OWRC_TOWN_NABO1;
                break;
            case "_Darunia":
                _owrc2 = g.OWRC_TOWN_DARU1;
                break;
            case "_New_Kasuto":
                _owrc2 = g.OWRC_TOWN_NEWK1;
                break;
            case "_Old_Kasuto":
                _owrc2 = g.OWRC_TOWN_OLDK1;
                break;
            case "_Bulblin":
                _owrc2 = g.OWRC_TOWN_BULB1;
                break;
        }
        if (_Z3)
        {
            show_debug_message(_town_name1 + " _owrc1 $" + hex_str(_owrc1) + ",  " + _town_name2 + " _owrc2 $" + hex_str(_owrc2));
        }
        var _map_area_name1 = val(ds_map_find_value(g.dm_town, _town_name1 + "_Map_Area_Name"), "???");
        var _map_area_name2 = val(ds_map_find_value(g.dm_town, _town_name2 + "_Map_Area_Name"), "???");
        var _datakey1 = "_FastTravel_Exit";
        var _datakey = _town_name1 + _datakey1 + "A";
        var _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1a" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name1a = _exit_name;
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name1a: " + string(val(_exit_name)));
        }
        _datakey = _town_name1 + _datakey1 + "B";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1b" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name1b = _exit_name;
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name1b: " + string(val(_exit_name)));
        }
        _datakey = _town_name2 + _datakey1 + "A";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2a" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name2a = _exit_name;
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name2a: " + string(val(_exit_name)));
        }
        _datakey = _town_name2 + _datakey1 + "B";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2b" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name2b = _exit_name;
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name2b: " + string(val(_exit_name)));
        }
        var _exit_name1 = _exit_name1b;
        var _exit_name2 = _exit_name2a;
        if (!is_undefined(_exit_name2a))
        {
            if (!is_undefined(_exit_name1b))
            {
                ds_map_set(dm_save_data, _exit_name2a + "_goto_reen", _exit_name1b);
                ds_map_set(dm_save_data, _exit_name1b + "_goto_reen", _exit_name2a);
                ds_map_set(dm_save_data, _exit_name2a + "_Open", 1);
            }
            if (is_undefined(_exit_name1b))
            {
                ds_map_set(dm_save_data, _exit_name2a + "_Open", 0);
            }
        }
        _z2 = 0;
        _datakey1 = "_Backside_Exit";
        _datakey = _town_name1 + _datakey1 + "A";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1a" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name1a = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name1a: " + string(val(_exit_name)));
        }
        _datakey = _town_name1 + _datakey1 + "B";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1b" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name1b = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name1b: " + string(val(_exit_name)));
        }
        _datakey = _town_name1 + _datakey1 + "C";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1c" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name1c = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name1c: " + string(val(_exit_name)));
        }
        _datakey = _town_name1 + _datakey1 + "D";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1d" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name1d = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name1d: " + string(val(_exit_name)));
        }
        _datakey = _town_name2 + _datakey1 + "A";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2a" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name2a = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name2a: " + string(val(_exit_name)));
        }
        _datakey = _town_name2 + _datakey1 + "B";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2b" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name2b = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name2b: " + string(val(_exit_name)));
        }
        _datakey = _town_name2 + _datakey1 + "C";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2c" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name2c = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name2c: " + string(val(_exit_name)));
        }
        _datakey = _town_name2 + _datakey1 + "D";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2d" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _exit_name2d = _exit_name;
        if (_z2)
        {
            show_debug_message(_datakey1 + " _exit_name2d: " + string(val(_exit_name)));
        }
        if (!is_undefined(_exit_name1a) && !is_undefined(_exit_name1b) && !is_undefined(_exit_name1c) && !is_undefined(_exit_name1d) && !is_undefined(_exit_name2a) && !is_undefined(_exit_name2b) && !is_undefined(_exit_name2c) && !is_undefined(_exit_name2d))
        {
            var _val1 = !isVal(_exit_name1d, _exit_name1b, _exit_name1c);
            var _val2 = !isVal(_exit_name2d, _exit_name2b, _exit_name2c);
            if (_val1 != _val2)
            {
                var _rm_name2 = string_copy(_exit_name2b, 1, string_length("_WestA_") + 2);
                _datakey2 = _rm_name2 + "_FileName" + "_Quest";
                _datakey3 = _datakey2 + hex_str(QUEST_NUM);
                var _file_name2 = ds_map_find_value(g.dm_rm, _datakey2 + "01");
                _file_name2 = val(ds_map_find_value(g.dm_rm, _datakey3), _file_name2);
                var _file_name = undefined;
                if (!is_undefined(_file_name2))
                {
                    if (_val1)
                    {
                        _file_name = "TownA_086";
                    }
                    else
                    {
                        _file_name = "TownA_066";
                    }
                    switch (_file_name2)
                    {
                        case "TownA_064":
                            if (_val1)
                            {
                                _file_name = "TownA_065";
                            }
                            break;
                        case "TownA_065":
                            if (!_val1)
                            {
                                _file_name = "TownA_064";
                            }
                            break;
                        case "TownA_089":
                            if (_val1)
                            {
                                _file_name = "TownA_086";
                            }
                            break;
                        case "TownA_086":
                            if (!_val1)
                            {
                                _file_name = "TownA_069";
                            }
                            break;
                        case "TownA_066":
                            if (_val1)
                            {
                                _file_name = "TownA_086";
                            }
                            break;
                        case "TownA_069":
                            if (_val1)
                            {
                                _file_name = "TownA_086";
                            }
                            break;
                    }
                    if (!is_undefined(_file_name))
                    {
                        ds_map_set(dm_save_data, _datakey3, _file_name);
                    }
                }
            }
            if (_val1)
            {
                var _dir1 = str_hex(string_char_at(_exit_name1d, string_length(_exit_name1d) - 1));
                var _dir2 = str_hex(string_char_at(_exit_name2c, string_length(_exit_name2c) - 1));
                if (_dir1 & 3 && _dir1 == _dir2)
                {
                    ds_map_set(dm_save_data, _exit_name2a + "_goto_reen", _exit_name2c);
                    ds_map_set(dm_save_data, _exit_name2c + "_goto_reen", _exit_name2a);
                    ds_map_set(dm_save_data, _exit_name2b + "_goto_reen", _exit_name1d);
                    ds_map_set(dm_save_data, _exit_name1d + "_goto_reen", _exit_name2b);
                }
                else
                {
                    ds_map_set(dm_save_data, _exit_name2c + "_goto_reen", _exit_name1d);
                    ds_map_set(dm_save_data, _exit_name1d + "_goto_reen", _exit_name2c);
                }
                ds_map_set(dm_save_data, _exit_name2a + "_Open", 1);
            }
        }
        _z2 = 0;
        _datakey1 = "_Rando_Town_End_Exit";
        _datakey = _town_name1 + _datakey1 + "_Right";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1a" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name1a = _exit_name;
        _datakey = string(val(_exit_name1a)) + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1b" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name1b = _exit_name;
        _datakey = _town_name1 + _datakey1 + "_Left";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1c" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name1c = _exit_name;
        _datakey = string(val(_exit_name1c)) + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name1d" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name1d = _exit_name;
        _datakey = _town_name2 + _datakey1 + "_Right";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2a" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name2a = _exit_name;
        _datakey = string(val(_exit_name2a)) + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2b" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name2b = _exit_name;
        _datakey = _town_name2 + _datakey1 + "_Left";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2c" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name2c = _exit_name;
        _datakey = string(val(_exit_name2c)) + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name) && _Z1)
        {
            show_debug_message("!!! WARNING !!!  " + _STR1 + _datakey1 + ". " + "_exit_name2d" + " - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        _exit_name2d = _exit_name;
        var _datakey2 = "_FileName_Quest" + hex_str(QUEST_NUM);
        switch (_town_name2)
        {
            case "_New_Kasuto":
                if (!is_undefined(_exit_name2a))
                {
                    ds_map_set(dm_save_data, string_copy(_exit_name2a, 1, string_length("_WestA_") + 2) + _datakey2, "TownA_028");
                }
                break;
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name1a: " + string(val(_exit_name1a)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name1b: " + string(val(_exit_name1b)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name1c: " + string(val(_exit_name1c)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name1d: " + string(val(_exit_name1d)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name2a: " + string(val(_exit_name2a)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name2b: " + string(val(_exit_name2b)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name2c: " + string(val(_exit_name2c)));
        }
        if (_Z2)
        {
            show_debug_message(_datakey1 + " _exit_name2d: " + string(val(_exit_name2d)));
        }
        for (_j = 0; _j < 4; _j++)
        {
            var _dir = 1 << _j;
            _datakey1 = hex_str(_owrc1) + hex_str(_dir) + "_Exit";
            if (_dir == 1 || _dir == 4)
            {
                if (!is_undefined(_exit_name2c) && (is_undefined(_exit_name1d) || string_pos("_OvrwA_", _exit_name1d)))
                {
                    ds_map_set(dm_save_data, _datakey1, _exit_name2c);
                    continue;
                }
                if (!is_undefined(_exit_name2a) && (is_undefined(_exit_name1b) || string_pos("_OvrwA_", _exit_name1b)))
                {
                    ds_map_set(dm_save_data, _datakey1, _exit_name2a);
                    continue;
                }
            }
            else if (!is_undefined(_exit_name2a) && (is_undefined(_exit_name1b) || string_pos("_OvrwA_", _exit_name1b)))
            {
                ds_map_set(dm_save_data, _datakey1, _exit_name2a);
            }
            else if (!is_undefined(_exit_name2c) && (is_undefined(_exit_name1d) || string_pos("_OvrwA_", _exit_name1d)))
            {
                ds_map_set(dm_save_data, _datakey1, _exit_name2c);
            }
            else
            {
            }
        }
        ds_grid_resize(dg_1, 2, 2);
        ds_grid_clear(dg_1, 0);
        ds_grid_set(dg_1, 0, 0, _exit_name1b);
        ds_grid_set(dg_1, 0, 1, _exit_name2a);
        ds_grid_set(dg_1, 1, 0, _exit_name1d);
        ds_grid_set(dg_1, 1, 1, _exit_name2c);
        var _j = ds_grid_width(dg_1) - 1;
        while (_j >= 0)
        {
            _exit_name1 = ds_grid_get(dg_1, _j, 0);
            _exit_name2 = ds_grid_get(dg_1, _j, 1);
            if (!is_undefined(_exit_name2))
            {
                if (!is_undefined(_exit_name1))
                {
                    if (!string_pos("_OvrwA_", _exit_name1))
                    {
                        ds_map_set(dm_save_data, _exit_name1 + "_goto_reen", _exit_name2);
                    }
                    ds_map_set(dm_save_data, _exit_name2 + "_goto_reen", _exit_name1);
                }
                if (is_undefined(_exit_name1) || string_pos("_OvrwA_", _exit_name1))
                {
                    ds_map_set(dm_save_data, _exit_name2 + "_OWRC", _owrc1);
                }
            }
            _j--;
        }
        for (_j = 0; _j < 256; _j++)
        {
            var _rm_name2 = "_TownA_" + hex_str(_j);
            if (!is_undefined(ds_map_find_value(g.dm_rm, _rm_name2 + "_Rm" + "_Num" + "_Game")))
            {
                var _town_name = ds_map_find_value(g.dm_rm, _rm_name2 + "_Town" + "_Name");
                if (!is_undefined(_town_name) && _town_name == _town_name2 && !val(ds_map_find_value(g.dm_rm, _rm_name2 + "_Rando" + "_LandLocked")))
                {
                    ds_map_set(dm_save_data, _rm_name2 + "_OWRC", _owrc1);
                    ds_map_set(dm_save_data, _rm_name2 + "_Overworld" + "_Town" + "_Name", _town_name1);
                }
            }
        }
    }
    if (DEBUG)
    {
        debug_str = _town_name1;
        debug_str += string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name1));
        debug_str += (" - " + _town_name2);
        debug_str += string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name2));
        debug_str += (" (" + _town_name2);
        debug_str += string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name2));
        debug_str += " inhabits ";
        debug_str += _town_name1;
        debug_str += string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name1));
        debug_str += " vanilla overworld location)";
        show_debug_message(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        repeat (1)
        {
            show_debug_message("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
    }
}
