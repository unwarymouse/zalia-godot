var _a = 0;
var _SPRITE = argument[_a++];
var _CHAR_NAME = argument[_a++];
var _CREATOR = argument[_a++];
var _IDX = val(ds_map_find_value(dm_skins, "_Set_Count"));
ds_map_set(dm_skins, "_Set_Count", _IDX + 1);
var _DATAKEY = _CHAR_NAME + "-" + _CREATOR;
if (val(ds_map_find_value(dm_skins, _DATAKEY + "_Sprite")) != 0)
{
    _DATAKEY += "01";
}
ds_map_set(dm_skins, hex_str(_IDX) + "_Name", _CHAR_NAME);
ds_map_set(dm_skins, hex_str(_IDX) + "_Creator", _CREATOR);
ds_map_set(dm_skins, hex_str(_IDX) + "_Datakey", _DATAKEY);
ds_map_set(dm_skins, _DATAKEY + "_Idx", _IDX);
ds_map_set(dm_skins, _DATAKEY + "_Sprite", _SPRITE);
if (argument_count > _a)
{
    var _val = argument[_a++];
    if (is_string(_val))
    {
        ds_map_set(dm_skins, hex_str(_IDX) + "_Palette", _val);
    }
}
if (argument_count > _a)
{
    var _val = argument[_a++];
    ds_map_set(dm_skins, hex_str(_IDX) + "_source_is_file", sign(_val));
}
