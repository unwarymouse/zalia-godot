var _ARGS = argument_count;
var _arg = 0;
var _SPAWN_DATA = argument[_arg++];
var _OBJ = argument[_arg++];
var _VER = argument[_arg++];
var _X = argument[_arg++];
var _Y = argument[_arg++];
var _PAL_IDX = -1;
if (_ARGS > _arg)
{
    _PAL_IDX = argument[_arg++];
}
var _OBJ_NAME = object_get_name(_OBJ);
var _OBJVER = _OBJ_NAME + hex_str(_VER);
var _RM_NAME = string_copy(_SPAWN_DATA, 1, string_length("_WestA_") + 2);
var _DUNGEON_NUM = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num"));
var _dk_COUNT = _SPAWN_DATA + "_Count";
var _spawn_idx = val(ds_map_find_value(g.dm_spawn, _dk_COUNT));
ds_map_set(g.dm_spawn, _dk_COUNT, _spawn_idx + 1);
spawn_datakey = _SPAWN_DATA + hex_str(_spawn_idx);
var _SPAWN_DATAKEY = spawn_datakey;
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Obj_Name", _OBJ_NAME);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_obj_idx", _OBJ);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Version", _VER);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_OBJVER", _OBJVER);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_x", _X);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_y", _Y);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Rm" + "_Name", _RM_NAME);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission", 1);
if (_PAL_IDX != -1)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_pal_idx", _PAL_IDX);
}
if (is_undefined(ds_map_find_value(g.dm_spawn, _SPAWN_DATAKEY + "_Object" + "_Num")))
{
    var _num1 = val(ds_map_find_value(g.dm_spawn, _OBJ_NAME + "_Count")) + 1;
    ds_map_set(g.dm_spawn, _OBJ_NAME + "_Count", _num1);
    ds_map_set(g.dm_spawn, _OBJ_NAME + hex_str(_num1) + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _OBJ_NAME + hex_str(_num1) + "_Rm" + "_Name", _RM_NAME);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Object" + "_Num", _num1);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Spawn" + "_Datakey" + "_A", _OBJ_NAME + hex_str(_num1));
    var _num2 = val(ds_map_find_value(g.dm_spawn, _RM_NAME + _OBJ_NAME + "_Count")) + 1;
    ds_map_set(g.dm_spawn, _RM_NAME + _OBJ_NAME + "_Count", _num2);
    ds_map_set(g.dm_spawn, _RM_NAME + _OBJ_NAME + hex_str(_num2) + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _RM_NAME + _OBJ_NAME + hex_str(_num2) + "_Object" + "_Num", _num1);
}
var _IS_TYPE1 = ds_list_find_index(g.dl_RandoEnemy_OBJVER1, _OBJVER) != -1;
var _IS_TYPE2 = ds_list_find_index(g.dl_RandoEnemy_OBJVER2, _OBJVER) != -1;
var _IS_TYPE3 = ds_list_find_index(g.dl_RandoEnemy_OBJVER3, _OBJVER) != -1;
if (_IS_TYPE1 || _IS_TYPE2 || _IS_TYPE3)
{
    var _datakey = "_Randomize_Enemy_Spawn";
    var _datakey1 = _datakey + _SPAWN_DATAKEY + "_Spawn" + "_Num";
    if (!val(ds_map_find_value(g.dm_RandoEnemy, _datakey1)))
    {
        var _datakey2 = _datakey + "_Count";
        var _num1 = val(ds_map_find_value(g.dm_RandoEnemy, _datakey2)) + 1;
        ds_map_set(g.dm_RandoEnemy, _datakey2, _num1);
        ds_map_set(dm_rando_enemy, _datakey2, _num1);
        ds_map_set(g.dm_RandoEnemy, _datakey1, _num1);
        ds_map_set(dm_rando_enemy, _datakey1, _num1);
        _datakey2 = _datakey + hex_str(_num1) + "_Spawn" + "_Datakey";
        ds_map_set(g.dm_RandoEnemy, _datakey2, _SPAWN_DATAKEY);
        ds_map_set(dm_rando_enemy, _datakey2, _SPAWN_DATAKEY);
    }
}
return _SPAWN_DATAKEY;
