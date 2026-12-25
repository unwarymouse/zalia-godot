var _RM_NAME = argument[0];
var _FILE_NAME = argument[1];
var _dk = _RM_NAME + "_Tile" + "_File";
ds_map_set(g.dm_rm, _dk + "_Count", val(ds_map_find_value(g.dm_rm, _dk + "_Count")) + 1);
var _num = val(ds_map_find_value(g.dm_rm, _dk + "_Count"));
ds_map_set(g.dm_rm, _dk + hex_str(_num), _FILE_NAME);
_dk = "_Alternate_Tile_File_Rm";
_num = val(ds_map_find_value(g.dm_rm, _RM_NAME + _dk));
if (!_num)
{
    ds_map_set(g.dm_rm, _dk + "_Count", val(ds_map_find_value(g.dm_rm, _dk + "_Count")) + 1);
    _num = val(ds_map_find_value(g.dm_rm, _dk + "_Count"));
    ds_map_set(g.dm_rm, _dk + hex_str(_num) + "_Rm" + "_Name", _RM_NAME);
}
