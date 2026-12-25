GO_sprite_init(631);
var _PI = global.PI_BGR1;
if (!is_undefined(dk_spawn))
{
    _PI = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx"), _PI);
}
GO_init_palidx(_PI);
DURATION1 = 32;
DURATION2 = 256 - DURATION1;
Pushable_inst = -4;
Pushable_SPAWN_DATAKEY = undefined;
if (!is_undefined(dk_spawn))
{
    var _DATAKEY = object_get_name(PushA) + "_SpawnDatakey";
    for (_i = 1; _i < 16; _i++)
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (!is_undefined(_val) && is_string(_val) && string_pos(_DATAKEY, _val))
        {
            Pushable_SPAWN_DATAKEY = string_copy(_val, string_length(_DATAKEY) + 1, string_length(_val) - string_length(_DATAKEY));
            break;
        }
    }
}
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
