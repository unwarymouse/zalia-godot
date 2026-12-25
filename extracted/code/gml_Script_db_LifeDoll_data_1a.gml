if (ds_map_size(f.dm_1up_doll))
{
    var _num = 1;
    var _datakey = ds_map_find_first(f.dm_1up_doll);
    while (!is_undefined(_datakey))
    {
        var _val = ds_map_find_value(f.dm_1up_doll, _datakey);
        sdm("_datakey: '" + _datakey + "', _val: " + string(_val));
        _datakey = ds_map_find_next(f.dm_1up_doll, _datakey);
    }
}
