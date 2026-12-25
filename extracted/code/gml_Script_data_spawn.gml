var _arg = 0;
var _SPAWN_DATA = argument[_arg++];
var _OBJECT = argument[_arg++];
var _VERSION = argument[_arg++];
var _XL = argument[_arg++];
var _YT = argument[_arg++];
var _OBJ_NAME = object_get_name(_OBJECT);
var _OBJVER = _OBJ_NAME + hex_str(_VERSION);
var _RM_NAME = string_copy(_SPAWN_DATA, 1, string_length("_WestA_") + 2);
var _DUNGEON_NUM = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num"));
var _TOWN_NUM = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Town" + "_Num"));
var _TOWN_NAME = ds_map_find_value(g.dm_town, "_Town_Name" + hex_str(_TOWN_NUM));
var _OWRC = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC"));
var _ITEM_TYPE = val(ds_map_find_value(g.dm_ITEM, _OBJ_NAME + "_Item" + "_Type"));
var _IS_ITEM = is_string(_ITEM_TYPE);
var _ITEM_ID = string(_ITEM_TYPE);
if (_IS_ITEM)
{
    if (_ITEM_TYPE == "_KEY" || _ITEM_TYPE == "_1UP" || _ITEM_TYPE == "_PBAG" || _ITEM_TYPE == "_JAR")
    {
        _XL += 3;
    }
}
var _PALETTE_IDX = -1;
for (var _i = _arg; _i < argument_count; _i++)
{
    var _val = argument[_i];
    var _datakey = "_PI";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _val1 = strR(_val, string_length(_datakey) + 1);
        _PALETTE_IDX = str_hex(_val1);
        break;
    }
}
var _TRIGGER;
if (string_pos("_PRXM", _SPAWN_DATA))
{
    _TRIGGER = "_PRXM";
}
else
{
    _TRIGGER = "_PRIO";
}
var _SPAWN_DATAKEY = data_spawn_3a(_RM_NAME + _TRIGGER, _OBJECT, _VERSION, _XL, _YT, _PALETTE_IDX);
if (_IS_ITEM)
{
    switch (_ITEM_TYPE)
    {
        case "_HEART":
            if (cont_piece_count_hp >= f.CONT_PIECE_MAX_HP)
            {
                return -1;
            }
            var _val = hex_str((cont_piece_count_hp div f.CONT_PIECE_PER_HP) + 1) + hex_str((cont_piece_count_hp % f.CONT_PIECE_PER_HP) + 1);
            cont_piece_count_hp++;
            _ITEM_ID = _ITEM_TYPE + hex_str(_val);
            var _count = val(ds_map_find_value(g.dm_spawn, "_Container_Piece_Count")) + 1;
            ds_map_set(g.dm_spawn, "_Container_Piece_Count", _count);
            ds_map_set(g.dm_spawn, "_Container_Piece" + hex_str(_count) + "_Item" + "_ID", _ITEM_ID);
            ds_map_set(g.dm_spawn, "_Container_Piece" + hex_str(_count) + "_SpawnDatakey", _SPAWN_DATAKEY);
            ds_map_set(g.dm_spawn, _ITEM_ID + "_SpawnDatakey", _SPAWN_DATAKEY);
            ds_map_set(g.dm_spawn, _ITEM_ID + "_Dungeon" + "_Num", _DUNGEON_NUM);
            break;
        case "_MAGIC":
            if (cont_piece_count_mp >= f.CONT_PIECE_MAX_MP)
            {
                return -1;
            }
            var _val = hex_str((cont_piece_count_mp div f.CONT_PIECE_PER_MP) + 1) + hex_str((cont_piece_count_mp % f.CONT_PIECE_PER_MP) + 1);
            cont_piece_count_mp++;
            _ITEM_ID = _ITEM_TYPE + hex_str(_val);
            var _count = val(ds_map_find_value(g.dm_spawn, "_Container_Piece_Count")) + 1;
            ds_map_set(g.dm_spawn, "_Container_Piece_Count", _count);
            ds_map_set(g.dm_spawn, "_Container_Piece" + hex_str(_count) + "_Item" + "_ID", _ITEM_ID);
            ds_map_set(g.dm_spawn, "_Container_Piece" + hex_str(_count) + "_SpawnDatakey", _SPAWN_DATAKEY);
            ds_map_set(g.dm_spawn, _ITEM_ID + "_SpawnDatakey", _SPAWN_DATAKEY);
            ds_map_set(g.dm_spawn, _ITEM_ID + "_Dungeon" + "_Num", _DUNGEON_NUM);
            break;
        case "_KEY":
            ds_map_set(g.dm_spawn, "_Key_Count", val(ds_map_find_value(g.dm_spawn, "_Key_Count")) + 1);
            var _count = val(ds_map_find_value(g.dm_spawn, "_Key_Count"));
            _datakey = "_Key" + hex_str(_count);
            ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Key" + "_Num", _count);
            _datakey1 = "_Dungeon" + hex_str(_DUNGEON_NUM);
            _count = val(ds_map_find_value(g.dm_spawn, _datakey1 + "_Key" + "_Count")) + 1;
            ds_map_set(g.dm_spawn, _datakey1 + "_Key" + "_Count", _count);
            _ITEM_ID = "_KEY" + hex_str(_DUNGEON_NUM) + hex_str(_count);
            ds_map_set(g.dm_spawn, _datakey + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
            ds_map_set(g.dm_spawn, _datakey + "_Item" + "_ID", _ITEM_ID);
            ds_map_set(g.dm_spawn, _RM_NAME + "_Key" + "_ID", _ITEM_ID);
            ds_map_set(f.dm_keys, _ITEM_ID + "_Acquired", 0);
            ds_map_set(f.dm_keys, _SPAWN_DATAKEY + "_Num", _count);
            ds_map_set(f.dm_keys, _ITEM_ID + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
            ds_map_set(f.dm_keys, _ITEM_ID + "_Dungeon" + "_Num", _DUNGEON_NUM);
            break;
        case "_1UP":
            ds_map_set(f.dm_1up_doll, "_Count", val(ds_map_find_value(f.dm_1up_doll, "_Count")) + 1);
            _num = val(ds_map_find_value(f.dm_1up_doll, "_Count"));
            _ITEM_ID += hex_str(_num);
            ds_map_set(f.dm_1up_doll, _ITEM_ID + "_Acquired", 0);
            ds_map_set(f.dm_1up_doll, _SPAWN_DATAKEY + "_Num", _num);
            ds_map_set(f.dm_1up_doll, hex_str(_num) + "_Item" + "_ID", _ITEM_ID);
            break;
        case "_PBAG":
            ds_map_set(f.dm_PBags, "_Count", val(ds_map_find_value(f.dm_PBags, "_Count")) + 1);
            _num = val(ds_map_find_value(f.dm_PBags, "_Count"));
            _ITEM_ID += hex_str(_num);
            ds_map_set(f.dm_PBags, _ITEM_ID + "_Acquired", 0);
            ds_map_set(f.dm_PBags, hex_str(_num) + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
            ds_map_set(f.dm_PBags, hex_str(_num) + "_Rm" + "_Name", _RM_NAME);
            ds_map_set(f.dm_PBags, hex_str(_num) + "_Version", _VERSION);
            ds_map_set(f.dm_PBags, hex_str(_num) + "_x", _XL);
            ds_map_set(f.dm_PBags, hex_str(_num) + "_y", _YT);
            break;
        case "_JAR":
            ds_map_set(f.dm_jars, "_Count", val(ds_map_find_value(f.dm_jars, "_Count")) + 1);
            _num = val(ds_map_find_value(f.dm_jars, "_Count"));
            _ITEM_ID += hex_str(_num);
            ds_map_set(f.dm_jars, _ITEM_ID + "_Acquired", 0);
            ds_map_set(f.dm_jars, hex_str(_num) + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
            ds_map_set(f.dm_jars, hex_str(_num) + "_Rm" + "_Name", _RM_NAME);
            ds_map_set(f.dm_jars, hex_str(_num) + "_Version", _VERSION);
            ds_map_set(f.dm_jars, hex_str(_num) + "_x", _XL);
            ds_map_set(f.dm_jars, hex_str(_num) + "_y", _YT);
            break;
    }
    if (_ITEM_TYPE == "_HEART" || _ITEM_TYPE == "_MAGIC" || _ITEM_TYPE == "_PBAG" || _ITEM_TYPE == "_1UP" || _ITEM_TYPE == "_KEY" || val(ds_map_find_value(g.dm_ITEM, _ITEM_TYPE + "_Bit")))
    {
        var _count = val(ds_map_find_value(g.dm_spawn, "_Rando_Location_Count")) + 1;
        ds_map_set(g.dm_spawn, "_Rando_Location_Count", _count);
        ds_map_set(g.dm_spawn, "_Rando_Location" + hex_str(_count) + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
        ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Rando" + "_Location" + "_Num", _count);
    }
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Item" + "_Type", _ITEM_TYPE);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Item" + "_ID", _ITEM_ID);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Dungeon" + "_Num", _DUNGEON_NUM);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Item" + "_Type", _ITEM_TYPE);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Object", _OBJECT);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Version", _VERSION);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Dungeon" + "_Num", _DUNGEON_NUM);
    var _datakey = "_Item_Count";
    ds_map_set(g.dm_spawn, _datakey, val(ds_map_find_value(g.dm_spawn, _datakey)) + 1);
    var _num = val(ds_map_find_value(g.dm_spawn, _datakey));
    _datakey = "_Item" + hex_str(_num);
    ds_map_set(g.dm_spawn, _datakey + "_SpawnDatakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _datakey + "_Dungeon" + "_Num", _DUNGEON_NUM);
    ds_map_set(g.dm_spawn, _datakey + "_Item" + "_Type", _ITEM_TYPE);
    ds_map_set(g.dm_spawn, _datakey + "_Item" + "_ID", _ITEM_ID);
    _datakey = _RM_NAME + "_Item" + "_Count";
    ds_map_set(g.dm_spawn, _datakey, val(ds_map_find_value(g.dm_spawn, _datakey)) + 1);
    _num = val(ds_map_find_value(g.dm_spawn, _datakey));
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _RM_NAME + "_Item" + "_Num", _num);
    _datakey = _RM_NAME + "_Item" + hex_str(_num);
    ds_map_set(g.dm_spawn, _datakey + "_SpawnDatakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _datakey + "_Dungeon" + "_Num", _DUNGEON_NUM);
    ds_map_set(g.dm_spawn, _datakey + "_Item" + "_Type", _ITEM_TYPE);
    ds_map_set(g.dm_spawn, _datakey + "_Item" + "_ID", _ITEM_ID);
    _datakey = "_Dungeon" + hex_str(_DUNGEON_NUM) + "_Item" + "_Count";
    ds_map_set(g.dm_spawn, _datakey, val(ds_map_find_value(g.dm_spawn, _datakey)) + 1);
    _num = val(ds_map_find_value(g.dm_spawn, _datakey));
    _datakey = "_Dungeon" + hex_str(_DUNGEON_NUM) + "_Item" + hex_str(_num);
    ds_map_set(g.dm_spawn, _datakey + "_SpawnDatakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _datakey + "_Dungeon" + "_Num", _DUNGEON_NUM);
    ds_map_set(g.dm_spawn, _datakey + "_Item" + "_Type", _ITEM_TYPE);
    ds_map_set(g.dm_spawn, _datakey + "_Item" + "_ID", _ITEM_ID);
}
else if (is_ancestor(_OBJECT, 98))
{
    var _count = val(ds_map_find_value(g.dm_spawn, "_Kakusu_Count")) + 1;
    ds_map_set(g.dm_spawn, "_Kakusu_Count", _count);
    _ITEM_ID = "_Kakusu" + hex_str(_count);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Rm" + "_Name", _RM_NAME);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_OWRC", val(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")));
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Object", _OBJECT);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Version", _VERSION);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_x", _XL);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_y", _YT);
    ds_map_set(g.dm_spawn, _ITEM_ID + "_Item" + "_Type", "_Kakusu");
}
else if (is_ancestor(_OBJECT, 149))
{
    var _count = val(ds_map_find_value(g.dm_spawn, "_Merchant_Count")) + 1;
    ds_map_set(g.dm_spawn, "_Merchant_Count", _count);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Merchant" + "_Num", _count);
    var _datakey = "_Merchant" + hex_str(_count);
    ds_map_set(g.dm_spawn, _datakey + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
    ds_map_set(g.dm_spawn, _datakey + "_Rm" + "_Name", _RM_NAME);
}
var _datakey1 = "_Qualified_Quest_Nums";
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey1, "0102");
if (_IS_ITEM)
{
    ds_map_set(g.dm_spawn, _ITEM_ID + _datakey1, "0102");
}
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Strong" + "_Encounter", 0);
var _data_num = 1;
for (var _i = _arg; _i < argument_count; _i++)
{
    var _val = argument[_i];
    var _datakey = "_Data" + hex_str(_data_num++);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val);
    if (_IS_ITEM)
    {
        ds_map_set(g.dm_spawn, _ITEM_ID + _datakey, _val);
    }
    _datakey = _datakey1;
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
        if (_IS_ITEM)
        {
            ds_map_set(g.dm_spawn, _ITEM_ID + _datakey, _val1);
        }
    }
    else
    {
        _datakey = "_Depth";
        if (is_string(_val) && string_pos(_datakey, _val))
        {
            var _len = string_length(_datakey);
            var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
            _val1 = real(_val1);
            ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
        }
        else
        {
            _datakey = "_Strong_Encounter";
            if (is_string(_val) && string_pos(_datakey, _val))
            {
                ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, 1);
            }
            else
            {
                _datakey = "_Arena_x";
                if (is_string(_val) && string_pos(_datakey, _val))
                {
                    var _len = string_length(_datakey);
                    var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                    _val1 = str_hex(_val1);
                    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                }
                else
                {
                    _datakey = "_Treasure_Map";
                    if (is_string(_val) && string_pos(_datakey, _val))
                    {
                        var _len = string_length(_datakey);
                        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                        _val1 = str_hex(_val1);
                        if (_IS_ITEM || is_ancestor(_OBJECT, 98))
                        {
                            if (ds_list_find_index(g.dl_MapItem_ITEM_IDS, _ITEM_ID) == -1)
                            {
                                ds_list_add(g.dl_MapItem_ITEM_IDS, _ITEM_ID);
                            }
                            _datakey = _ITEM_ID;
                        }
                        else
                        {
                            _datakey = _SPAWN_DATAKEY;
                        }
                        ds_map_set(g.dm_spawn, _datakey + "_Map" + "_Num", _val1);
                    }
                    else
                    {
                        _datakey = "_Direction";
                        if (is_string(_val) && string_pos(_datakey, _val))
                        {
                            var _len = string_length(_datakey);
                            var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                            var _val2 = string_lettersdigits(_val1);
                            _val2 = str_hex(_val2);
                            if (string_pos("-", _val1))
                            {
                                _val2 = -_val2;
                            }
                            ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val2);
                        }
                        else
                        {
                            _datakey = "_Speed";
                            if (is_string(_val) && string_pos(_datakey, _val))
                            {
                                var _len = string_length(_datakey);
                                var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                _val1 = str_hex(_val1);
                                ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                            }
                            else
                            {
                                _datakey = "_Duration";
                                if (is_string(_val) && string_pos(_datakey, _val))
                                {
                                    var _len = string_length(_datakey);
                                    var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                    _val1 = str_hex(_val1);
                                    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                }
                                else
                                {
                                    _datakey = "_Distance";
                                    if (is_string(_val) && string_pos(_datakey, _val))
                                    {
                                        var _len = string_length(_datakey);
                                        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                        _val1 = str_hex(_val1);
                                        ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                    }
                                    else
                                    {
                                        _datakey = "_Timing";
                                        if (is_string(_val) && string_pos(_datakey, _val))
                                        {
                                            var _len = string_length(_datakey);
                                            var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                            _val1 = str_hex(_val1);
                                            ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                        }
                                        else
                                        {
                                            _datakey = "_Lit";
                                            if (is_string(_val) && string_pos(_datakey, _val))
                                            {
                                                ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, 1);
                                            }
                                            else
                                            {
                                                _datakey = "_Brightness";
                                                if (is_string(_val) && string_pos(_datakey, _val))
                                                {
                                                    var _len = string_length(_datakey);
                                                    var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                                    _val1 = str_hex(_val1);
                                                    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                                }
                                                else
                                                {
                                                    _datakey = "_Sprite";
                                                    if (is_string(_val) && string_pos(_datakey, _val))
                                                    {
                                                        var _len = string_length(_datakey);
                                                        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                                        ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey + "_Datakey", _val1);
                                                    }
                                                    else
                                                    {
                                                        _datakey = "_Palette";
                                                        if (is_string(_val) && string_pos(_datakey, _val))
                                                        {
                                                            var _val1 = strR(_val, string_length(_datakey) + 1);
                                                            ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                                        }
                                                        else
                                                        {
                                                            _datakey = "_Dialogue";
                                                            if (is_string(_val) && string_pos(_datakey, _val))
                                                            {
                                                                var _len = string_length(_datakey);
                                                                var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                                                ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey + "_Datakey", _val1);
                                                                if (val(ds_map_find_value(g.dm_RandoHints, _val1)))
                                                                {
                                                                    _datakey1 = "_Hint_Count";
                                                                    var _num = val(ds_map_find_value(g.dm_RandoHints, _datakey1)) + 1;
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _num);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _num);
                                                                    _datakey1 = hex_str(_num) + "_Dialogue" + "_Datakey";
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _val1);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _val1);
                                                                    _datakey1 = hex_str(_num) + "_Spawn" + "_Datakey";
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _SPAWN_DATAKEY);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _SPAWN_DATAKEY);
                                                                    _datakey1 = hex_str(_num) + "_Area";
                                                                    var _val2;
                                                                    if (_TOWN_NUM)
                                                                    {
                                                                        _val2 = _TOWN_NAME;
                                                                    }
                                                                    else
                                                                    {
                                                                        _val2 = "_Other";
                                                                    }
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _val2);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _val2);
                                                                    _datakey1 = hex_str(_num) + "_Rm" + "_Name";
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _RM_NAME);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _RM_NAME);
                                                                    _datakey1 = _RM_NAME + "_Hint" + "_Count";
                                                                    var _count = val(ds_map_find_value(g.dm_RandoHints, _datakey1)) + 1;
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _count);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _count);
                                                                    _datakey1 = hex_str(_num) + "_Scene" + "_Hint" + "_Num";
                                                                    ds_map_set(g.dm_RandoHints, _datakey1, _count);
                                                                    ds_map_set(dm_rando_hints, _datakey1, _count);
                                                                }
                                                            }
                                                            else
                                                            {
                                                                if (global.RandoHints_VER == 2)
                                                                {
                                                                    _datakey = "_Rando_Hint";
                                                                    if (is_string(_val) && string_pos(_datakey, _val))
                                                                    {
                                                                        ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Rando" + "_Hint" + "_Qualified", 1);
                                                                        continue;
                                                                    }
                                                                }
                                                                _datakey = "_Quest_ID";
                                                                if (is_string(_val) && string_pos(_datakey, _val))
                                                                {
                                                                    var _len = string_length(_datakey);
                                                                    var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                                                    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                                                }
                                                                else
                                                                {
                                                                    _datakey = "_Spell_ID";
                                                                    if (is_string(_val) && string_pos(_datakey, _val))
                                                                    {
                                                                        var _len = string_length(_datakey);
                                                                        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                                                        _val1 = str_hex(_val1);
                                                                        ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val1);
                                                                        var _SPELL_NAME = ds_map_find_value(g.dm_Spell, hex_str(_val1) + "_Name");
                                                                        if (!is_undefined(_SPELL_NAME))
                                                                        {
                                                                            var _DIALOGUE_DATAKEY = val(ds_map_find_value(g.dm_spawn, _SPAWN_DATAKEY + "_Dialogue" + "_Datakey"), "undefined");
                                                                            if (_OBJECT == 143)
                                                                            {
                                                                                switch (_VERSION)
                                                                                {
                                                                                    case 1:
                                                                                        ds_map_set(g.dm_spawn, "_Spell_Spawn_Datakey" + _SPELL_NAME, _SPAWN_DATAKEY);
                                                                                        ds_map_set(g.dm_spawn, "_Spell_Dialogue_Datakey" + _SPELL_NAME, _DIALOGUE_DATAKEY);
                                                                                        if (!is_undefined(_TOWN_NAME))
                                                                                        {
                                                                                            ds_map_set(g.dm_spawn, "_Wise_Man_Spawn_Datakey" + _TOWN_NAME, _SPAWN_DATAKEY);
                                                                                        }
                                                                                        break;
                                                                                    case 2:
                                                                                        ds_map_set(g.dm_spawn, "_Spell_Spawn_Datakey_Cucco", _SPAWN_DATAKEY);
                                                                                        ds_map_set(g.dm_spawn, "_Spell_Dialogue_Datakey_Cucco", _DIALOGUE_DATAKEY);
                                                                                        break;
                                                                                }
                                                                            }
                                                                            ds_map_set(g.dm_spawn, "_Spell_Bit" + _SPAWN_DATAKEY, _val1);
                                                                            ds_map_set(g.dm_spawn, "_Spell_Dialogue_Datakey" + _SPAWN_DATAKEY, _DIALOGUE_DATAKEY);
                                                                        }
                                                                    }
                                                                    else
                                                                    {
                                                                        _datakey = object_get_name(Eyenocc) + "_Sequence";
                                                                        if (is_string(_val) && string_pos(_datakey, _val))
                                                                        {
                                                                            var _len = string_length(_datakey);
                                                                            var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
                                                                            ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Sequence", _val1);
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
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
return _SPAWN_DATAKEY;
