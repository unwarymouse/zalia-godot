var _str = "";
sdm("");
sdm("");
var _case = 15;
switch (_case)
{
    case 0:
        for (var i = 4096; i < 65536; i++)
        {
            if (!(i & 15))
            {
                sdm("");
            }
            _str = "$";
            _str += hex_str(i);
            sdm(_str);
        }
        break;
    case 1:
        for (var i = 32; i > -1; i--)
        {
            sdm(string((i >> 1) & 3));
        }
        break;
    case 2:
        var _n0 = -1;
        var _n1 = 1;
        var _shift = 8;
        var _div = 1 << _shift;
        var _count = 514;
        var _spaces = "  ";
        for (var i = 0; i < _count; i++)
        {
            _str = "";
            _str += ("-$" + hex_str(abs(_n0)) + ": ");
            _str += (string(_n0 div _div) + ", ");
            _str += string(_n0 >> _shift);
            sdm(_str);
            _n0--;
            if (i > 7)
            {
                _spaces = " ";
            }
            if (i > 97)
            {
                _spaces = "";
            }
        }
        sdm("");
        _spaces = "  ";
        for (var i = 0; i < _count; i++)
        {
            _str = "";
            _str += (" $" + hex_str(abs(_n1)) + ": ");
            _str += (" " + string(_n1 div _div) + ", ");
            _str += (" " + string(_n1 >> _shift));
            sdm(_str);
            _n1++;
            if (i > 7)
            {
                _spaces = " ";
            }
            if (i > 97)
            {
                _spaces = "";
            }
        }
        sdm("");
        sdm("");
        break;
    case 3:
        var _num = 0;
        var _spaces = "  ";
        for (var i = 0; i < 514; i++)
        {
            _str = "";
            _str += (_spaces + string(_num) + ": ");
            _str += string(_num & 255);
            sdm(_str);
            _num--;
            if (i > 8)
            {
                _spaces = " ";
            }
            if (i > 98)
            {
                _spaces = "";
            }
        }
        sdm("");
        sdm("");
        break;
    case 4:
        var _map1 = ds_map_create();
        var _list1 = ds_list_create();
        ds_list_add(_list1, 0, 1, 2, 3);
        _str = "";
        for (var i = 0; i < ds_list_size(_list1); i++)
        {
            _str += (string(ds_list_find_value(_list1, i)) + ", ");
        }
        sdm(_str);
        ds_map_add_list(_map1, "listA", _list1);
        ds_list_add(_list1, 4, 5, 6, 7);
        var _list2 = ds_map_find_value(_map1, "listA");
        _str = "";
        for (var i = 0; i < ds_list_size(_list2); i++)
        {
            _str += (string(ds_list_find_value(_list2, i)) + ", ");
        }
        sdm(_str);
        ds_list_add(_list2, 8, 9, 10, 11);
        _str = "";
        for (var i = 0; i < ds_list_size(_list1); i++)
        {
            _str += (string(ds_list_find_value(_list1, i)) + ", ");
        }
        sdm(_str);
        sdm("ds_exists(_list1, ds_type_list): " + string(ds_exists(_list1, ds_type_list)));
        sdm("ds_exists(_list2, ds_type_list): " + string(ds_exists(_list2, ds_type_list)));
        _list1 = ds_list_create();
        ds_list_add(_list1, "A", "B", "C", "D");
        _str = "";
        for (var i = 0; i < ds_list_size(_list1); i++)
        {
            _str += (string(ds_list_find_value(_list1, i)) + ", ");
        }
        sdm(_str);
        ds_map_add_list(_map1, "listB", _list1);
        var _json = json_encode(_map1);
        ds_map_destroy(_map1);
        _map1 = undefined;
        var _map2 = json_decode(_json);
        var _listA = ds_map_find_value(_map2, "listA");
        var _listB = ds_map_find_value(_map2, "listB");
        _str = "";
        for (var i = 0; i < ds_list_size(_listA); i++)
        {
            _str += (string(ds_list_find_value(_listA, i)) + ", ");
        }
        sdm(_str);
        _str = "";
        for (var i = 0; i < ds_list_size(_listB); i++)
        {
            _str += (string(ds_list_find_value(_listB, i)) + ", ");
        }
        sdm(_str);
        ds_list_add(_listA, "12", "13", "14", "15");
        ds_list_add(_listB, "E", "F", "G", "H");
        _json = "";
        _json = json_encode(_map2);
        ds_map_destroy(_map2);
        _map2 = undefined;
        var _map3 = json_decode(_json);
        var _listC = ds_map_find_value(_map3, "listA");
        var _listD = ds_map_find_value(_map3, "listB");
        _str = "";
        for (var i = 0; i < ds_list_size(_listC); i++)
        {
            _str += (string(ds_list_find_value(_listC, i)) + ", ");
        }
        sdm(_str);
        _str = "";
        for (var i = 0; i < ds_list_size(_listD); i++)
        {
            _str += (string(ds_list_find_value(_listD, i)) + ", ");
        }
        sdm(_str);
        ds_map_destroy(_map3);
        _map3 = undefined;
        break;
    case 5:
        var _map = ds_map_create();
        var _list = ds_list_create();
        ds_map_destroy(_map);
        _map = undefined;
        ds_list_destroy(_list);
        _list = undefined;
        var _val = 255;
        _val += _val;
        _str = "_val: $" + hex_str(_val);
        sdm(_str);
        break;
    case 6:
        var _val = -1;
        sdm("");
        sdm("");
        sdm("_val: " + string(_val));
        _val = _val >> 4;
        sdm("_val: " + string(_val));
        _val = _val << 2;
        sdm("_val: " + string(_val));
        sdm("_val: " + string(_val));
        sdm("");
        sdm("");
        sdm("------------------------------");
        break;
    case 7:
        var _val = -1;
        _str = "";
        _str += ("_val: " + string(_val));
        _str += (", _val & $FF: " + string(_val & 255));
        sdm(_str);
        break;
    case 8:
        _str = "find, what, they, want,";
        sdm('"," pos: ' + string(string_pos(",", _str)));
        break;
    case 9:
        var _val = 0;
        _val--;
        sdm("_val: " + string(_val) + ", " + hex_str(_val));
        _val &= 1073741823;
        sdm("_val: " + string(_val) + ", " + hex_str(_val));
        _val = abs(_val);
        sdm("_val: " + string(_val) + ", " + hex_str(_val));
        _val &= 255;
        sdm("_val: " + string(_val) + ", " + hex_str(_val));
        _val++;
        sdm("_val: " + string(_val) + ", " + hex_str(_val));
        break;
    case 10:
        var _tid = tile_layer_find(depth, 0, 0);
        if (tile_exists(_tid))
        {
            sdm("tile " + string(_tid) + " exists!");
        }
        else
        {
            sdm("tile " + string(_tid) + " does not exist!");
        }
        break;
    case 11:
        var _num1 = 1;
        var _num2 = 0;
        sdm("abs(  1  +  0 )  " + string(abs(_num1 + _num2)));
        _num1 = -1;
        _num2 = 0;
        sdm("abs( -1  +  0 )  " + string(abs(_num1 + _num2)));
        _num1 = 0;
        _num2 = 0;
        sdm("abs(  0  +  0 )  " + string(abs(_num1 + _num2)));
        _num1 = -1;
        _num2 = 1;
        sdm("abs( -1  +  1 )  " + string(abs(_num1 + _num2)));
        _num1 = -1;
        _num2 = -1;
        sdm("abs( -1  + -1 )  " + string(abs(_num1 + _num2)));
        break;
    case 12:
        var _start_lxx = 247;
        var _start_lmp = 255;
        var _lxx = _start_lxx;
        var _lxx_mp = _start_lmp;
        var _start_ex = 0;
        var _start_emp = 255;
        var _ex = _start_ex;
        var _ex_mp = _start_emp;
        var _count = 768;
        for (var i = 0; i < _count; i++)
        {
            _str = "";
            var _carry = 0;
            var _lx = _lxx + 8;
            _carry = _lx > 255;
            _lx &= 255;
            var _lx_mp = _lxx_mp + _carry;
            _carry = _lx_mp > 255;
            _lx_mp &= 255;
            _carry = (_lx + (_ex ^ 255) + _carry) > 255;
            var _val = _lx_mp + (_ex_mp ^ 255) + _carry;
            _carry = _val > 255;
            _val &= 255;
            var _fd;
            if (_val & 128)
            {
                _fd = -1;
            }
            else
            {
                _fd = 1;
            }
            var _lx1;
            if (_lx_mp & 128)
            {
                _lx1 = -(((256 - _lx_mp) << 8) - _lx);
            }
            else
            {
                _lx1 = (_lx_mp << 8) + _lx;
            }
            var _ex1;
            if (_ex_mp & 128)
            {
                _ex1 = -(((256 - _ex_mp) << 8) - _ex);
            }
            else
            {
                _ex1 = (_ex_mp << 8) + _ex;
            }
            var _c1 = _fd == 1 && _ex1 >= _lx1;
            _c1 = _c1 || (_fd == -1 && _ex1 < _lx1);
            _c1 = _c1 || _carry;
            _c1 = 1;
            if (_c1)
            {
                _str += " fd ";
                if (!_fd)
                {
                    _str += "-1";
                }
                else
                {
                    _str += " 1";
                }
                _str += ",";
                _str += " ";
                _str += (" carry " + string(_carry));
                _str += ",";
                _str += "  ";
                _val = 4;
                _str += " lx1 ";
                var _str1 = hex_str(abs(_lx1));
                for (var j = 0; j < (_val - string_length(_str1)); j++)
                {
                    _str += " ";
                }
                if (_lx1 < 0)
                {
                    _str += "-";
                }
                else
                {
                    _str += " ";
                }
                _str += ("$" + _str1);
                _str += " ex1 ";
                _str1 = hex_str(abs(_ex1));
                for (var j = 0; j < (_val - string_length(_str1)); j++)
                {
                    _str += " ";
                }
                if (_ex1 < 0)
                {
                    _str += "-";
                }
                else
                {
                    _str += " ";
                }
                _str += ("$" + _str1);
                _str += ",";
                _str += "  ";
                _str += (" L-mp&x $" + hex_str(_lx_mp) + " $" + hex_str(_lx));
                _str += "  ";
                _str += (" E-mp&x $" + hex_str(_ex_mp) + " $" + hex_str(_ex));
                sdm(_str);
            }
            _ex++;
            _ex_mp += (_ex > 255);
            _ex &= 255;
            _ex_mp &= 255;
        }
        break;
    case 13:
        var _DEF = 8;
        var _val = _DEF;
        for (var i = _val; i > 0; i--)
        {
            _val++;
            sdm(" i " + string(i) + ", _val " + string(_val));
            if (i > _DEF)
            {
                break;
            }
        }
        break;
    case 14:
        var _count = 0;
        var _a = 4294967295;
        var _a_prev = _a;
        while (1)
        {
            _count++;
            _a_prev = _a;
            _a++;
            if (_a == 0)
            {
                sdm("_a_prev: " + string(_a_prev));
                break;
            }
            if (_count >= 65535)
            {
                sdm("_a: " + string(_a));
                break;
            }
        }
        break;
    case 15:
        sdm("RT  " + string(point_direction(0, 0, 8, 0)));
        sdm("DOOR_W  " + string(point_direction(0, 0, 0, 8)));
        sdm("LF  " + string(point_direction(0, 0, -8, 0)));
        sdm("UP  " + string(point_direction(0, 0, 0, -8)));
        break;
    case 16:
        break;
    case 17:
        break;
}
sdm("");
sdm("");
