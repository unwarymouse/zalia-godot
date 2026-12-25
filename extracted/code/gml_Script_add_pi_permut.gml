var _PARENT_PI = argument[0];
var _COLOR_ORDER = argument[1];
if (_COLOR_ORDER == global.PAL_BASE_COLOR_ORDER || _PARENT_PI >= p.PAL_PER_SCENE)
{
    return _PARENT_PI;
}
_PARENT_PI = _PARENT_PI % p.PAL_PER_SET;
var _DATAKEY1 = "_Palette_Index";
var _return_pi = val(ds_map_find_value(global.dm_pi, hex_str(_PARENT_PI) + _COLOR_ORDER + _DATAKEY1));
if (_return_pi)
{
    return _return_pi;
}
var _DESCRIPTION = argument[2];
_return_pi = p.PAL_PER_SCENE + val(ds_map_find_value(global.dm_pi, "_Permutation_Count"));
ds_map_set(global.dm_pi, hex_str(_return_pi) + "_Description", _DESCRIPTION);
ds_map_set(global.dm_pi, hex_str(_return_pi + 1) + "_Description", _DESCRIPTION + "_Dark" + "1");
ds_map_set(global.dm_pi, hex_str(_return_pi) + "_Dark" + "1", _return_pi + 1);
for (var _i = 0; _i < 2; _i++)
{
    var _parent_pi;
    if (_i)
    {
        _parent_pi = _PARENT_PI + p.PI_DRK1;
    }
    else
    {
        _parent_pi = _PARENT_PI;
    }
    ds_map_set(global.dm_pi, "_Permutation_Count", val(ds_map_find_value(global.dm_pi, "_Permutation_Count")) + 1);
    var _permut_num = val(ds_map_find_value(global.dm_pi, "_Permutation_Count"));
    ds_map_set(global.dm_pi, "_Permutation" + hex_str(_permut_num) + _DATAKEY1, _return_pi + _i);
    ds_map_set(global.dm_pi, hex_str(_parent_pi) + _COLOR_ORDER + _DATAKEY1, _return_pi + _i);
    ds_map_set(global.dm_pi, hex_str(_return_pi + _i) + "_Parent" + _DATAKEY1, _parent_pi);
    ds_map_set(global.dm_pi, hex_str(_return_pi + _i) + "_Color" + "_Order", _COLOR_ORDER);
}
if (string_length(p.pal_rm_new))
{
    update_scene_palette();
}
return _return_pi;
