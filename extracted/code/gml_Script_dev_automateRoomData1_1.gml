var _arg = 0;
var _LINE_OLD = argument[_arg++];
var _RM_NAME = argument[_arg++];
var _AREA = string_copy(_RM_NAME, 1, string_length("_WestA_"));
var _IS_DNGN = _AREA == "_PalcA_" || _AREA == "_PalcB_" || _AREA == "_PalcC_" || _AREA == "_PalcD_" || _AREA == "_PalcE_" || _AREA == "_PalcF_" || _AREA == "_PalcG_" || _AREA == "_PalcH_";
var _IS_TOWN = string_pos("Town", _RM_NAME) != 0;
var _line_new = undefined;
var _LEN = string_length(_LINE_OLD);
var _STR_A1 = "rm_data_init_1a(";
var _STR_A2 = "data_rm_1a(";
var _STR_B1 = "set_rm_data(area+hex_str(rm_num)";
var _tile_file = undefined;
var _music = undefined;
var _color = undefined;
var _axis = undefined;
var _show_pos = undefined;
var _owrc = undefined;
var _dark = undefined;
var _encounter = undefined;
var _view = undefined;
var _town = undefined;
var _dungeon = undefined;
var _a = string_pos(_STR_A1, _LINE_OLD);
var _b = string_pos(_STR_A2, _LINE_OLD);
if (_a || _b)
{
    var _count = 0;
    var _str = "";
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
    var _i = _c + _len1;
    while (_i <= _LEN)
    {
        var _char = string_char_at(_LINE_OLD, _i);
        if (_char == " ")
        {
        }
        else if (_char == "," || (_char == ")" && string_char_at(_LINE_OLD, _i + 1) == ";"))
        {
            if (_a)
            {
                switch (_count)
                {
                    case 2:
                        _tile_file = _str;
                        break;
                    case 3:
                        _music = _str;
                        break;
                    case 4:
                        _color = _str;
                        break;
                    case 5:
                        _show_pos = _str;
                        break;
                    case 6:
                        _axis = _str;
                        break;
                    case 7:
                        _owrc = _str;
                        break;
                    case 8:
                        _dark = _str;
                        break;
                    case 9:
                        _encounter = _str;
                        break;
                    case 10:
                        _view = _str;
                        break;
                    case 11:
                        _town = _str;
                        break;
                    case 12:
                        _dungeon = _str;
                        break;
                }
            }
            else
            {
                switch (_count)
                {
                    case 0:
                        _tile_file = _str;
                        break;
                    case 1:
                        _color = _str;
                        break;
                    case 2:
                        _show_pos = _str;
                        break;
                    case 3:
                        _axis = _str;
                        break;
                    case 4:
                        _music = _str;
                        break;
                    case 5:
                        _town = _str;
                        break;
                    case 6:
                        _dungeon = _str;
                        break;
                    case 7:
                        _dark = _str;
                        break;
                    case 8:
                        _encounter = _str;
                        break;
                    case 9:
                        _view = _str;
                        break;
                }
            }
            _str = "";
            _count++;
            if (_char == ")")
            {
                break;
            }
        }
        else
        {
            _str += _char;
        }
        _i++;
    }
    _line_new = "";
    if (_c > 1)
    {
        _line_new += string_copy(_LINE_OLD, 1, _c - 1);
    }
    _line_new += _STR_B1;
    if (!is_undefined(_music))
    {
        _line_new += (", " + _music);
    }
    else
    {
        _line_new += ", -1";
    }
    if (!is_undefined(_color) && !string_pos("-1", _color))
    {
        _line_new += (", STR_Color+hex_str(" + _color + ")");
    }
    if (!_IS_DNGN)
    {
        if (!is_undefined(_dark) && !string_pos("-1", _dark))
        {
            _line_new += (", STR_Dark+hex_str(" + _dark + ")");
        }
    }
    if (!is_undefined(_tile_file))
    {
        _line_new += (", STR_Tile+" + _tile_file);
    }
    if (!is_undefined(_view) && !string_pos("-1", _view))
    {
        _line_new += (", STR_View+hex_str(" + _view + ")");
    }
    if (!is_undefined(_axis) && !string_pos("-1", _axis))
    {
        _line_new += (", STR_ow_axis+hex_str(" + _axis + ")");
    }
    if (!_IS_DNGN)
    {
        if (!is_undefined(_show_pos) && !string_pos("-1", _show_pos))
        {
            _line_new += (", STR_show_ow_pos+hex_str(" + _show_pos + ")");
        }
    }
    if (!_IS_DNGN)
    {
        if (!is_undefined(_owrc) && !string_pos("-1", _owrc))
        {
            _line_new += (", STR_OWRC+hex_str(" + _owrc + ")");
        }
    }
    if (!_IS_DNGN && !_IS_TOWN)
    {
        if (!is_undefined(_encounter) && !string_pos("-1", _encounter))
        {
            _line_new += (", STR_Encounter+hex_str(" + _encounter + ")");
        }
    }
    if (_IS_TOWN)
    {
        if (!is_undefined(_town) && !string_pos("-1", _town))
        {
            _line_new += (", STR_Town+hex_str(" + _town + ")");
        }
    }
}
if (is_undefined(_line_new))
{
    _line_new = _LINE_OLD;
}
else
{
    _line_new += ");";
}
if (!is_undefined(_line_new))
{
    sdm(_line_new);
}
