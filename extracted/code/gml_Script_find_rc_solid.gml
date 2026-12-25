argument[0] &= 15;
argument[3] = sign(argument[3]);
argument[4] = sign(argument[4]);
var _COUNT = 255;
if (argument_count > 5)
{
    _COUNT = min(abs(argument[5]), _COUNT);
}
if (!_COUNT)
{
    _COUNT = 255;
}
var _DEFAULT = -1;
if (argument_count > 6)
{
    _DEFAULT = argument[6] & 65535;
}
var _MINX = max(0, cam_xl_min() >> 3);
var _MINY = max(0, cam_yt_min() >> 3);
var _GRIDW = min(global.dg_solid_w, cam_xr_max() >> 3) - _MINX;
var _GRIDH = min(global.dg_solid_h, cam_yb_max() >> 3) - _MINY;
for (var _i = 0; _i < _COUNT; _i++)
{
    if (!is_in_grid(argument[1] - _MINX, argument[2] - _MINY, _GRIDW, _GRIDH))
    {
        break;
    }
    if (ds_grid_get(global.dg_solid, argument[1], argument[2]) & argument[0])
    {
        return (argument[2] << 8) | argument[1];
    }
    if (argument[0] == 0 && !ds_grid_get(global.dg_solid, argument[1], argument[2]))
    {
        return (argument[2] << 8) | argument[1];
    }
    if (argument[3] == 0 && argument[4] == 0)
    {
        break;
    }
    argument[1] += argument[3];
    argument[2] += argument[4];
}
return _DEFAULT;
