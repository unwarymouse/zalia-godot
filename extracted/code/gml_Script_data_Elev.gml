var _arg = 0;
var _EXIT_NUMS_ = argument[_arg++];
var _XL = argument[_arg++];
var _YT = argument[_arg++];
var _dk_SPAWN = data_spawn(rm + "_PRIO", 196, 1, _XL, _YT);
ds_map_set(g.dm_spawn, _dk_SPAWN + "_ExitData", _EXIT_NUMS_);
var _COUNT;
if (_EXIT_NUMS_ == 0)
{
    _COUNT = 0;
    return _dk_SPAWN;
}
else
{
    _COUNT = string_length(_EXIT_NUMS_) >> 1;
}
var _SHAFT_ROWS = string_repeat("01", _COUNT);
if (argument_count > _arg)
{
    _SHAFT_ROWS = argument[_arg++];
}
if (_SHAFT_ROWS != 0)
{
    if (string_length(_SHAFT_ROWS) & 1)
    {
        _SHAFT_ROWS = "0" + _SHAFT_ROWS;
    }
    if ((string_length(_SHAFT_ROWS) >> 1) < _COUNT)
    {
        _SHAFT_ROWS += string_repeat("01", _COUNT - (string_length(_SHAFT_ROWS) >> 1));
    }
    for (var _i = 0; _i < _COUNT; _i++)
    {
        var _exit_num = string_copy(_EXIT_NUMS_, (_i << 1) + 1, 2);
        var _exit_name = rm_name + _exit_num;
        var _diff = clamp(str_hex(_SHAFT_ROWS, _i), 1, 16);
        _diff++;
        _diff *= sign_(str_hex(_exit_num) & 64);
        ds_map_set(g.dm_rm, _exit_name + "_Destination" + "_Row" + "_Count", _diff);
        ds_map_set(g.dm_rm, _exit_name + "_Destination" + "_Clm" + "_Count", 0);
    }
}
return _dk_SPAWN;
