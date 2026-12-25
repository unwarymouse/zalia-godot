var _OBJ = argument0;
var _VER = argument1;
var _SPAWN_DK = argument2;
var _datakey = get_defeated_dk() + _SPAWN_DK;
var _DEFEATED_COUNT = val(ds_map_find_value(f.dm_quests, _datakey));
_datakey = object_get_name(_OBJ) + hex_str(_VER) + "_Respawn";
var _RESPAWN_TYPE = val(ds_map_find_value(g.dm_go_prop, _datakey));
if (!_RESPAWN_TYPE && _DEFEATED_COUNT)
{
    return 1;
}
return 0;
