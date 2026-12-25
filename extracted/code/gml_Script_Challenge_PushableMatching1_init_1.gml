Challenge_init();
var _a = 1;
sub_state_IDLE = _a++;
sub_state_COMPLETE1 = _a++;
sub_state_DONE = _a++;
sub_state = sub_state_IDLE;
DURATION1 = 64;
DURATION2 = 37;
DRAW_CUE1 = 24;
Floor_Y = (g.rm_row0 + 26) << 3;
var _DATA_ROW = hex_str(Floor_Y >> 3);
var _DATA = _DATA_ROW + "0E";
_DATA += (_DATA_ROW + "15");
_DATA += (_DATA_ROW + "29");
_DATA += (_DATA_ROW + "30");
if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01")))
{
    _DATA = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01");
}
var _count = string_length(_DATA) >> 2;
dg_Switches = ds_grid_create(_count, 4);
for (var _i = 0; _i < _count; _i++)
{
    var _data = string_copy(_DATA, (_i << 2) + 1, 4);
    var _x = str_hex(string_copy(_data, 3, 2));
    var _y = str_hex(string_copy(_data, 1, 2));
    _x = _x << 3;
    _y = _y << 3;
    ds_grid_set(dg_Switches, _i, 0, _x);
    ds_grid_set(dg_Switches, _i, 1, _y);
}
Blocks_SPR = 555;
Blocks_PI = global.PI_BGR3;
Door_state = 1;
Door_timer = 0;
Door_XL = 48;
Door_YT = (g.rm_row0 + 12) << 3;
Door_Blocks_COUNT = 3;
