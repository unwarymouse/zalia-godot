var _arg = 0;
var _ITEM_ID = string(argument[_arg++]);
var _ITEM_TYPE = _ITEM_ID;
if (string_pos("_HEART", _ITEM_ID))
{
    _ITEM_TYPE = "_Container";
}
else if (string_pos("_MAGIC", _ITEM_ID))
{
    _ITEM_TYPE = "_Container";
}
else if (string_pos("_1UP", _ITEM_ID))
{
    _ITEM_TYPE = "_1UP";
}
else if (string_pos("_PBAG", _ITEM_ID))
{
    _ITEM_TYPE = "_PBAG";
}
else if (string_pos("_KEY", _ITEM_ID))
{
    _ITEM_TYPE = "_KEY";
}
else if (string_pos("_JAR", _ITEM_ID))
{
    _ITEM_TYPE = "_JAR";
}
switch (_ITEM_TYPE)
{
    default:
        var _ITEM_BIT = val(ds_map_find_value(g.dm_ITEM, _ITEM_ID + "_Bit"));
        if (f.items & _ITEM_BIT)
        {
            return 1;
        }
        break;
    case "_Container":
        var _CONTAINER_ID = string_copy(_ITEM_ID, string_length(_ITEM_ID) - 3, 4);
        var _acquired_pieces = "";
        if (string_pos("_HEART", _ITEM_ID))
        {
            _acquired_pieces = f.cont_pieces_hp;
        }
        else
        {
            _acquired_pieces = f.cont_pieces_mp;
        }
        var _i = (string_length(_acquired_pieces) >> 2) - 1;
        while (_i >= 0)
        {
            var _id = string_copy(_acquired_pieces, (_i << 2) + 1, 4);
            if (_id == _CONTAINER_ID)
            {
                return 1;
            }
            _i--;
        }
        break;
    case "_1UP":
        if (val(ds_map_find_value(f.dm_1up_doll, _ITEM_ID + "_Acquired")))
        {
            return 1;
        }
        break;
    case "_PBAG":
        if (val(ds_map_find_value(f.dm_PBags, _ITEM_ID + "_Acquired")))
        {
            return 1;
        }
        break;
    case "_KEY":
        if (val(ds_map_find_value(f.dm_keys, _ITEM_ID + "_Acquired")))
        {
            return 1;
        }
        break;
    case "_JAR":
        if (val(ds_map_find_value(f.dm_jars, _ITEM_ID + "_Acquired")))
        {
            return 1;
        }
        break;
}
return 0;
