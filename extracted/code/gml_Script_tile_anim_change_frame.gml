var _ANIM_NUM = argument0;
var _datakey = argument1;
var _CLM = argument2;
var _ROW = argument3;
var _dm_frame = json_decode(ds_map_find_value(g.dm_tile, _datakey));
if (_dm_frame != -1)
{
    for (var _i = 0; _i < g.rm_tile_count; _i++)
    {
        _datakey = hex_str(_i);
        var _depth;
        if (is_undefined(ds_map_find_value(_dm_frame, _datakey + "_Depth")))
        {
            break;
        }
        else
        {
            _depth = ds_map_find_value(_dm_frame, _datakey + "_Depth");
        }
        if (_depth == -1)
        {
            _depth = ds_grid_get(g.dg_tile_anim, _ANIM_NUM, 6);
        }
        var _rc_off = val(ds_map_find_value(_dm_frame, _datakey + "_rc_offset"));
        _ts = val(ds_map_find_value(_dm_frame, _datakey + "_Tileset_"));
        var _tsrc = val(ds_map_find_value(_dm_frame, _datakey + "_TSRC"));
        var _solid = val(ds_map_find_value(_dm_frame, _datakey + "_Solid"));
        var _unique = val(ds_map_find_value(_dm_frame, _datakey + "_unique"));
        var _hide = val(ds_map_find_value(_dm_frame, _datakey + "HIDDEN"));
        var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
        if (_idx != -1)
        {
            _unique = (_idx << 8) | (_unique & 255);
        }
        var _clm = _CLM + ((_rc_off >> 0) & 255);
        var _row = _ROW + ((_rc_off >> 8) & 255);
        var _x = _clm << 3;
        var _y = _row << 3;
        tile_change_1a(_depth, _x, _y, _ts, _tsrc, _solid, _unique, _hide);
    }
    ds_map_destroy(_dm_frame);
    _dm_frame = undefined;
}
