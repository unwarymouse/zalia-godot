var _double_space_tokens = 0;
var _palette_str = undefined;
var _arg = 0;
var _LINE_OLD = argument[_arg++];
var _RM_NAME = argument[_arg++];
var _line_new = undefined;
var _LEN = string_length(_LINE_OLD);
var _STR_A1 = "data_spawn(";
var _STR_A2 = "data_spawn_1a(";
var _STR_B1 = _STR_A1;
var _is_last_data = 0;
var _is_dlg_data = 0;
var _a = string_pos(_STR_A1, _LINE_OLD);
var _b = string_pos(_STR_A2, _LINE_OLD);
if (_a || _b)
{
    var _count = 0;
    var _str = "";
    var _str1 = "";
    var _str2 = "";
    var _str3 = undefined;
    var _obj_name = "";
    var _ver = 1;
    _is_last_data = 0;
    _is_dlg_data = 0;
    var _c;
    if (_a)
    {
        _c = _a;
    }
    else
    {
        _c = _b;
    }
    var _len1;
    if (_a)
    {
        _len1 = string_length(_STR_A1);
    }
    else
    {
        _len1 = string_length(_STR_A2);
    }
    _line_new = "";
    if (_c > 1)
    {
        _line_new += string_copy(_LINE_OLD, 1, _c - 1);
    }
    _line_new += _STR_B1;
    var _i = _c + _len1;
    while (_i <= _LEN)
    {
        var _char = string_char_at(_LINE_OLD, _i);
        _str1 += _char;
        _is_last_data = _char == ")" && string_char_at(_LINE_OLD, _i + 1) == ";";
        _is_dlg_data = _b && _count == 6;
        if (_is_last_data || _char == ",")
        {
            _count++;
            switch (_count)
            {
                case 1:
                    _line_new += (_str + ",");
                    break;
                case 2:
                    _obj_name = _str;
                    _line_new += (_str + ",");
                    break;
                case 3:
                    _ver = string_lettersdigits(_str);
                    _ver = str_hex(_ver);
                    _ver = max(1, _ver);
                    _str2 = hex_str(_ver);
                    if (string_char_at(_str2, 1) == "0")
                    {
                        _str2 = string_char_at(_str2, 2);
                    }
                    _str = "$" + _str2;
                    _line_new += (_str + ",");
                    _double_space_tokens++;
                    if (_double_space_tokens)
                    {
                        _double_space_tokens--;
                        _line_new += "  ";
                    }
                    break;
                case 4:
                    _line_new += (_str + ",");
                    break;
                case 5:
                    _line_new += _str;
                    _double_space_tokens++;
                    break;
            }
            _str3 = undefined;
            if ((string_pos("STR_Qualified", _str) && string_pos("STR_Quest", _str)) || (string_pos("STR_Encounter", _str) && string_pos("STR_Strong", _str)) || (string_pos("STR_Treasure", _str) && string_pos("STR_Map", _str)))
            {
                _str3 = _str;
            }
            else if (_count == 6)
            {
                if (!string_pos("-1", _str))
                {
                    _str3 = "STR_Palette+hex_str(" + _str + ")";
                }
            }
            else if (_count >= 7)
            {
                if (isVal(_obj_name, "Horsehead01", "Helmethead01", "Rebonack01A", "Carock01", "Gooma01", "Barba01", "Thunderbird01", "ShadowLonk01", "Ganon1", "Ganon3") && _count == 8)
                {
                    _str3 = "STR_Arena+'_x'+hex_str(" + _str + ")";
                }
                else if (string_pos("NPC_", _obj_name))
                {
                    if (string_pos("STR_Dialogue", _str))
                    {
                        _str3 = string_delete(_str, string_pos("STR_Datakey", _str), string_length("STR_Datakey+"));
                    }
                    else if (string_pos("STR_Sprite", _str))
                    {
                        _str3 = string_delete(_str, string_pos("STR_Datakey", _str), string_length("STR_Datakey+"));
                    }
                    else if (string_pos("STR_Spawn+STR_Depth", _str))
                    {
                        _str3 = string_delete(_str, string_pos("STR_Spawn", _str), string_length("STR_Spawn+"));
                    }
                    else if (string_pos("STR_Quest+STR_ID", _str))
                    {
                        _str3 = _str;
                    }
                }
                else if (string_pos("Kakusu", _obj_name))
                {
                    switch (_obj_name)
                    {
                        case "Kakusu003":
                            if (_count == 8)
                            {
                                _str3 = "STR_Distance+hex_str(" + _str + ")";
                            }
                            break;
                        case "Kakusu009":
                            if (_count == 8)
                            {
                                _str3 = "STR_Locations" + _str;
                            }
                            break;
                    }
                }
                else if (!_is_dlg_data)
                {
                    switch (_obj_name)
                    {
                        default:
                            _str3 = _str;
                            break;
                        case "Bagin01":
                            if (_count == 8)
                            {
                                _str3 = "STR_Depth+string(" + _str + ")";
                            }
                            break;
                        case "Blaze01":
                            if (_ver == 6 && _count == 8)
                            {
                                _str3 = "STR_Size+hex_str(" + _str + ")";
                            }
                            break;
                        case "BubbA":
                            if (_ver & 32)
                            {
                                if (_count == 8)
                                {
                                    _str3 = "STR_Direction+hex_str(" + _str + ")";
                                }
                            }
                            else if (_ver & 16)
                            {
                                if (_count == 10)
                                {
                                    _str3 = "STR_Qualified+STR_Quest+STR_Nums+hex_str(" + _str + ")";
                                }
                            }
                            else if (_count == 8)
                            {
                                _str3 = "STR_Direction+hex_str(" + _str + ")";
                            }
                            break;
                        case "DeelA":
                            if (_b && _count == 8)
                            {
                                if (string_pos("STR_", _str))
                                {
                                    _str3 = _str;
                                }
                                else
                                {
                                    _str3 = "STR_Distance+hex_str(" + _str + ")";
                                }
                            }
                            break;
                        case "GeruB":
                            if (_ver == 2 && _count == 8)
                            {
                                _str3 = "STR_Clms+hex_str(" + _str + ")";
                            }
                            break;
                        case "GiruA":
                            if (_count == 8)
                            {
                                _str3 = "STR_Depth+string(" + _str + ")";
                            }
                            break;
                        case "Moa_B":
                            if (_count == 7)
                            {
                                _str3 = "STR_Reset+'_y'+hex_str(" + _str + ")";
                            }
                            break;
                        case "Tyell":
                            if (_count == 8)
                            {
                                _str3 = "STR_Depth+string(" + _str + ")";
                            }
                            break;
                        case "Stallakk":
                            if (_count == 8)
                            {
                                _str3 = "STR_Direction+string(" + _str + ")";
                            }
                            break;
                        case "WosuA":
                            if (_count == 8)
                            {
                                _str3 = "STR_Direction+string(" + _str + ")";
                            }
                            break;
                        case "SpDrA":
                            if (_a && _count == 7)
                            {
                                _str3 = "STR_Type+hex_str(" + _str + ")";
                            }
                            else if (_b)
                            {
                                if (_count == 8)
                                {
                                    if (!string_pos("-1", _str))
                                    {
                                        _str3 = "STR_Type+hex_str(" + _str + ")";
                                    }
                                }
                                else if (_count == 10)
                                {
                                    _str3 = "STR_Luck+hex_str(" + _str + ")";
                                }
                            }
                            break;
                        case "SpRoA":
                            break;
                        case "LoDoA":
                            if (_a && _count == 7)
                            {
                                _str3 = "STR_Side+hex_str(" + _str + ")";
                            }
                            else if (_b && _count == 8)
                            {
                                _str3 = "STR_Side+hex_str(" + _str + ")";
                            }
                            break;
                        case "SpTrA":
                            if (isVal(_count, 8, 9))
                            {
                                _str3 = _str;
                            }
                            break;
                        case "SpTrB":
                            if (_count == 8)
                            {
                                _str3 = "STR_Speed+hex_str(" + _str + ")";
                            }
                            else if (_count == 9)
                            {
                                _str3 = "STR_Direction+string(" + _str + ")";
                            }
                            break;
                        case "TorchA":
                            if (!string_pos("TorchBrightness_Cave", _str))
                            {
                                var _char1 = string_char_at(_str, string_length(_str));
                                if (_count == (7 + (_b != 0)))
                                {
                                    if (real(_char1) > 0)
                                    {
                                        _str3 = "STR_Lit";
                                    }
                                }
                                else if (_count == (8 + (_b != 0)))
                                {
                                    if (real(_char1) > 1)
                                    {
                                        _str3 = "STR_Brightness+'" + _char1 + "'";
                                    }
                                }
                            }
                            break;
                        case "Blooby":
                            if (inRange(_count, 8, 11))
                            {
                                _str3 = _str;
                            }
                            break;
                        case "Ganon3":
                            if (_count == 9)
                            {
                                _str3 = _str;
                            }
                            break;
                    }
                }
            }
            if (!is_undefined(_str3))
            {
                _line_new += ",";
                if (_double_space_tokens)
                {
                    _double_space_tokens--;
                    _line_new += "  ";
                }
                _line_new += _str3;
            }
            if (_is_last_data)
            {
                if (_b && strong_encounter_spawns)
                {
                    _line_new += ",STR_Strong+STR_Encounter";
                }
                _line_new += strR(_LINE_OLD, _i);
                break;
            }
            _str = "";
            _str1 = "";
        }
        else if (_char != " ")
        {
            _str += _char;
        }
        _i++;
    }
}
if (is_undefined(_line_new))
{
    _line_new = _LINE_OLD;
}
if (!is_undefined(_line_new))
{
    sdm(_line_new);
}
return _line_new;
