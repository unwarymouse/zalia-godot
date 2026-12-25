var _FILE_NUM = argument[0];
var _DATAKEY1 = "_Save_File" + hex_str(_FILE_NUM);
if (surface_exists(ds_map_find_value(SaveFileRandoInfo_dm, _DATAKEY1 + "_Surface")))
{
    var _x = viewW_() - (surface_get_width(ds_map_find_value(SaveFileRandoInfo_dm, _DATAKEY1 + "_Surface")) >> 1);
    var _y = viewH_() - (surface_get_height(ds_map_find_value(SaveFileRandoInfo_dm, _DATAKEY1 + "_Surface")) >> 1);
    draw_surface(ds_map_find_value(SaveFileRandoInfo_dm, _DATAKEY1 + "_Surface"), _x, _y);
    _x = val(ds_map_find_value(SaveFileRandoInfo_dm, _DATAKEY1 + "_Crystal" + "_X"));
    _y = val(ds_map_find_value(SaveFileRandoInfo_dm, _DATAKEY1 + "_Crystal" + "_Y"));
    var _PI = ds_grid_get(p.dg_PI_SEQ, 0, (g.counter1 >> 1) & 3);
    draw_sprite_(549, 0, _x, _y, _PI);
}
