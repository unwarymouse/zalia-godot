var _delay = 0;
var _trap_data = undefined;
if (!is_undefined(dk_spawn))
{
    for (var _i = 1; _i <= 16; _i++)
    {
        var _data = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (is_undefined(_data))
        {
            break;
        }
        var _str = "_Delay";
        var _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            _delay = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _str = "_Trap_Data";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            _trap_data = string_copy(_data, _pos, string_length(_data) - (_pos - 1));
        }
        _str = "_Trigger_Position";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            var _val1 = string_copy(_data, _pos, string_length(_data) - (_pos - 1));
            trigger_x = str_hex(string_copy(_val1, 1, 4));
            trigger_y = str_hex(string_copy(_val1, 5, 4));
        }
    }
}
if (!is_undefined(_trap_data))
{
    var _PROP_COUNT = 11;
    var _CHAR_COUNT = 4;
    var _trap_count = string_length(_trap_data) div (_PROP_COUNT * _CHAR_COUNT);
    for (var _i = 0; _i < _trap_count; _i++)
    {
        var _data = string_copy(_trap_data, (_i * (_PROP_COUNT * _CHAR_COUNT)) + 1, _PROP_COUNT * _CHAR_COUNT);
        var _idx = ds_grid_width(Trap_dg);
        ds_grid_resize(Trap_dg, _idx + 1, ds_grid_height(Trap_dg));
        ds_grid_set(Trap_dg, _idx, 1, sub_state_IDLE);
        var _j = -1;
        ds_grid_set(Trap_dg, _idx, 2, str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT)));
        var _w = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _h = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _x_ax = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _x_ay = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _x_bx = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _x_by = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _y_ax = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _y_ay = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _y_bx = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _y_by = str_hex(string_copy(_data, (++_j * _CHAR_COUNT) + 1, _CHAR_COUNT));
        var _xl, _yt;
        if (_x_ax != _x_bx)
        {
            _xl = (_x_ax + ((_w >> 1) * sign_(_x_ax > _x_bx))) - (_w >> 1);
            _yt = _x_ay - (_h >> 1);
        }
        else
        {
            _xl = _y_ax - (_w >> 1);
            _yt = (_y_ay + ((_h >> 1) * sign_(_y_ay > _y_by))) - (_h >> 1);
        }
        with (GameObject_create(_xl, _yt, 227, 1, -1, palidx))
        {
            ds_grid_set(other.Trap_dg, _idx, 0, id);
            GO_sprite_init(Smasher_SPRITE1);
            SmasherTrap01_init3(attack_speed, _x_ax, _x_ay, _x_bx, _x_by, _y_ax, _y_ay, _y_bx, _y_by);
        }
    }
}
