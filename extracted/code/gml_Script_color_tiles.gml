if (is_undefined(p.pal_rm_def))
{
    exit;
}
if (global.palette_image_IS_SURFACE)
{
    if (!surface_exists(global.palette_image))
    {
        exit;
    }
}
else if (!sprite_exists(global.palette_image))
{
    exit;
}
var _DARK_LEVEL;
if (rm_pal_qual_lit())
{
    _DARK_LEVEL = 0;
}
else
{
    _DARK_LEVEL = 1;
}
var _i = ds_list_size(g.dl_pal_swap_depths) - 1;
while (_i >= 0)
{
    var _depth = ds_list_find_value(g.dl_pal_swap_depths, _i);
    var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
    var _pi = ds_grid_get(p.dg_depth_pi, _idx, 1);
    if (_DARK_LEVEL)
    {
        _pi = val(ds_map_find_value(global.dm_pi, hex_str(_pi) + "_Dark" + string(_DARK_LEVEL)), _pi);
    }
    pal_swap_set_tiles(global.palette_image, _pi, _depth, _depth);
    _i--;
}
