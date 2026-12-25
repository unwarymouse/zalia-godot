var _count = 0;
var _i = val(ds_map_find_value(f.dm_1up_doll, "_Count"));
while (_i >= 1)
{
    var _item_id = ds_map_find_value(f.dm_1up_doll, hex_str(_i) + "_Item" + "_ID");
    if (!is_undefined(_item_id))
    {
        _count += val(ds_map_find_value(f.dm_1up_doll, _item_id + "_Acquired"));
    }
    _i--;
}
return _count;
