GO_init_palidx(global.PI_MOB_ORG);
dm = ds_map_create();
if (!is_undefined(dk_spawn))
{
    var _DATA = ds_map_find_value(g.dm_spawn, dk_spawn + "_Sequence");
    if (!is_undefined(_DATA) && is_string(_DATA))
    {
        var _count = string_count("_", _DATA);
        ds_map_set(dm, "_Sequence_Count", _count);
        for (_i = 0; _i < _count; _i++)
        {
            var _len = string_length(_DATA);
            var _pos = string_pos("_", _DATA);
            var _str = string_copy(_DATA, 1, _pos - 1);
            if (_len > _pos)
            {
                _DATA = string_copy(_DATA, _pos + 1, _len - _pos);
            }
            var _count1 = string_length(_str) >> 2;
            ds_map_set(dm, "_Sequence" + string(_i + 1) + "_Count", _count1);
            for (var _j = 0; _j < _count1; _j++)
            {
                var _val = string_copy(_str, (_j << 2) + 1, 4);
                _val = str_hex(_val);
                ds_map_set(dm, "_Sequence" + string(_i + 1) + string(_j + 1) + "_X", ((_val >> 0) & 255) << 3);
                ds_map_set(dm, "_Sequence" + string(_i + 1) + string(_j + 1) + "_Y", ((_val >> 8) & 255) << 3);
            }
        }
    }
}
sequence_num = 0;
if (!is_undefined(dk_spawn))
{
    sequence_num = val(ds_map_find_value(f.dm_quests, dk_spawn + "_Sequence" + "_Num"), sequence_num);
    if ((sequence_num >> 4) >= val(ds_map_find_value(dm, "_Sequence_Count")))
    {
        sequence_num = (val(ds_map_find_value(dm, "_Sequence_Count")) << 4) | max(sequence_num & 15, 1);
        sequence_num = (sequence_num & 240) | val(ds_map_find_value(dm, "_Sequence" + string(sequence_num >> 4) + "_Count"), sequence_num & 15);
    }
}
Source_xl = xl;
Source_yt = yt;
if (sequence_num)
{
    Source_xl = val(ds_map_find_value(dm, "_Sequence" + hex_str(sequence_num) + "_X"), Source_xl);
    Source_yt = val(ds_map_find_value(dm, "_Sequence" + hex_str(sequence_num) + "_Y"), Source_yt);
}
set_xlyt(id, Source_xl, Source_yt);
Destination_xl = xl;
Destination_yt = yt;
var _i = (hh >> 3) - 1;
while (_i >= 0)
{
    var _j = (ww >> 3) - 1;
    while (_j >= 0)
    {
        tile_change_1a(0, xl + (_j << 3), yt + (_i << 3), -1, 0, 1);
        _j--;
    }
    _i--;
}
_i = 0;
sub_state_IDLE = _i++;
sub_state_MOVING = _i++;
sub_state = sub_state_IDLE;
_i = 0;
Eye_state_OPEN_HALF = _i++;
Eye_state_OPEN_FULL = _i++;
Eye_state_CLOSED = _i++;
Eye_state = Eye_state_OPEN_HALF;
if ((sequence_num >> 4) == val(ds_map_find_value(dm, "_Sequence_Count")))
{
    Eye_state = Eye_state_CLOSED;
}
sprite_OPEN_FULL = 628;
sprite_CLOSED = 629;
sprite_OPEN_HALF = 630;
switch (Eye_state)
{
    default:
        GO_sprite_init(sprite_OPEN_FULL);
        break;
    case Eye_state_OPEN_HALF:
        GO_sprite_init(sprite_OPEN_HALF);
        break;
    case Eye_state_CLOSED:
        GO_sprite_init(sprite_CLOSED);
        break;
}
Pupil_can_draw = 0;
Pupil_xl = x - 1;
Pupil_yt = y - 0;
Pupil_h = 1;
