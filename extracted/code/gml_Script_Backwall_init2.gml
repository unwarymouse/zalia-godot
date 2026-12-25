var _i = 0;
sub_state_IDLE = _i++;
sub_state_MOVING = _i++;
sub_state_DROWNING = _i++;
sub_state = sub_state_IDLE;
GO_init_palidx(global.PI_BGR3);
timer = 64;
if (!is_undefined(dk_spawn))
{
    var _datakey = "_Delay";
    for (_i = 1; _i < 16; _i++)
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (!is_undefined(_val) && is_string(_val) && string_pos(_datakey, _val))
        {
            var _POS = string_pos(_datakey, _val) + string_length(_datakey);
            _val = string_copy(_val, _POS, string_length(_val) - (_POS - 1));
            timer = str_hex(_val);
            break;
        }
    }
}
DIRECTION = 8;
if (!is_undefined(dk_spawn))
{
    DIRECTION = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction"), DIRECTION);
}
DIRECTION = bit1st(DIRECTION);
SPEED1 = 32;
if (!is_undefined(dk_spawn))
{
    SPEED1 = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Speed"), SPEED1);
}
SPEED1 = clamp(SPEED1, 1, 127);
speed1 = (SPEED1 * sign_(DIRECTION & 5)) & 255;
acceleration = sign_(DIRECTION & 5);
HSPD1 = SPEED1;
VSPD1 = SPEED1;
hspd = 0;
vspd = 0;
X_MIN = 0;
X_MAX = g.rm_w;
Y_MIN = 0;
Y_MAX = g.rm_h;
if (DIRECTION & 1)
{
    X_MIN = spawn_xl;
}
if (DIRECTION & 2)
{
    X_MAX = spawn_xl;
}
if (DIRECTION & 4)
{
    Y_MIN = spawn_yt;
}
if (DIRECTION & 8)
{
    Y_MAX = spawn_yt;
}
if (!is_undefined(dk_spawn))
{
    var _LEN2 = string_length("_Min_X");
    for (_i = 1; _i < 16; _i++)
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (!is_undefined(_val) && is_string(_val))
        {
            if (string_pos("_Min", _val) || string_pos("_Max", _val))
            {
                var _len = string_length(_val);
                var _pos = string_pos("_Min_X", _val);
                if (_pos)
                {
                    _pos += _LEN2;
                    _val = string_copy(_val, _pos, _len - (_pos - 1));
                    X_MIN = str_hex(_val);
                }
                else
                {
                    _pos = string_pos("_Max_X", _val);
                    if (_pos)
                    {
                        _pos += _LEN2;
                        _val = string_copy(_val, _pos, _len - (_pos - 1));
                        X_MAX = str_hex(_val);
                    }
                    else
                    {
                        _pos = string_pos("_Min_Y", _val);
                        if (_pos)
                        {
                            _pos += _LEN2;
                            _val = string_copy(_val, _pos, _len - (_pos - 1));
                            Y_MIN = str_hex(_val);
                        }
                        else
                        {
                            _pos = string_pos("_Max_Y", _val);
                            if (_pos)
                            {
                                _pos += _LEN2;
                                _val = string_copy(_val, _pos, _len - (_pos - 1));
                                Y_MAX = str_hex(_val);
                            }
                            else
                            {
                            }
                        }
                    }
                }
            }
        }
    }
}
pc_is_drowning = 0;
