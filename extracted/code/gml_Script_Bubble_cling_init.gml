CLING_VER = 1;
CLING_VER = 2;
ROTATION_USE = 1;
rotation = 0;
ROTATION_TIMING = 7;
rotation_ctr = 0;
WALL_PAD = 4;
POINT_OFF = ww_ - WALL_PAD;
var _DEFAULT = 1 << irandom(3);
var _direction = argument[0];
if (!_direction)
{
    _direction = _DEFAULT;
}
if (!is_undefined(dk_spawn))
{
    var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction"));
    if (!is_string(_val) && _val != 0)
    {
        _direction = _val;
    }
}
_direction = clamp(bit1st(_direction), 1, 8);
set_xlyt(id, (xl >> 3) << 3, (yt >> 3) << 3);
if (is_dormant)
{
    hspd = 0;
    vspd = 0;
}
else
{
    hspd = byte(spdBase * bit_dir(_direction & 3));
    vspd = byte(spdBase * bit_dir(_direction & 12));
}
dg_cling = ds_grid_create(9, 9);
ds_grid_clear(dg_cling, 0);
var _I2 = ds_grid_width(dg_cling) - 4;
var _I1 = _I2 - 4;
var _I3 = ds_grid_height(dg_cling) - 2;
ds_grid_set(dg_cling, _I2 + 0, _I3 + 1, _I1 + 3);
ds_grid_set(dg_cling, _I2 + 0, _I3 - 1, _I1 + 1);
ds_grid_set(dg_cling, _I2 + 1, _I3 + 1, _I1 + 2);
ds_grid_set(dg_cling, _I2 + 1, _I3 - 1, _I1 + 0);
ds_grid_set(dg_cling, _I2 + 2, _I3 + 1, _I1 + 3);
ds_grid_set(dg_cling, _I2 + 2, _I3 - 1, _I1 + 2);
ds_grid_set(dg_cling, _I2 + 3, _I3 + 1, _I1 + 1);
ds_grid_set(dg_cling, _I2 + 3, _I3 - 1, _I1 + 0);
ds_grid_set(dg_cling, 0, 0, val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "02")));
ds_grid_set(dg_cling, 0, 0, clamp(bit1st(ds_grid_get(dg_cling, 0, 0)), 0, 8));
ds_grid_set(dg_cling, 0, 1, ds_grid_get(dg_cling, 0, 0));
ds_grid_set(dg_cling, 0, 2, -1);
ds_grid_set(dg_cling, 0, 3, ds_grid_get(dg_cling, 0, 2));
Bubble_cling_update_2a();
var _X_OFF_RGT = -(ds_grid_get(dg_cling, _I2 + 0, 1) & 7);
var _X_OFF_LFT = 7 - (ds_grid_get(dg_cling, _I2 + 1, 1) & 7);
var _X_OFF = 0;
if (ds_grid_get(dg_cling, _I2 + 0, 0))
{
    _X_OFF = _X_OFF_RGT;
}
if (ds_grid_get(dg_cling, _I2 + 1, 0))
{
    _X_OFF = _X_OFF_LFT;
}
var _Y_OFF_BTM = -(ds_grid_get(dg_cling, _I2 + 2, 2) & 7);
var _Y_OFF_TOP = 7 - (ds_grid_get(dg_cling, _I2 + 3, 2) & 7);
var _Y_OFF = 0;
if (ds_grid_get(dg_cling, _I2 + 2, 0))
{
    _Y_OFF = _Y_OFF_BTM;
}
if (ds_grid_get(dg_cling, _I2 + 3, 0))
{
    _Y_OFF = _Y_OFF_TOP;
}
set_xy(id, x + _X_OFF, y + _Y_OFF);
Bubble_cling_update_2a();
ds_grid_set(dg_cling, 0, 0, 0);
if (_direction & 3)
{
    if (ds_grid_get(dg_cling, _I2 + 2, 0) || ds_grid_get(dg_cling, _I2 + 3, 0))
    {
        ds_grid_set(dg_cling, 0, 0, 4 << (ds_grid_get(dg_cling, _I2 + 3, 0) != 0));
    }
    if ((ds_grid_get(dg_cling, _I2 + 0, 0) && _direction & 1) || (ds_grid_get(dg_cling, _I2 + 1, 0) && _direction & 2))
    {
        ds_grid_set(dg_cling, 0, 0, _direction);
        hspd = 0;
        if (ds_grid_get(dg_cling, _I2 + 2, 0))
        {
            vspd = -spdBase & 255;
        }
        else
        {
            vspd = spdBase & 255;
        }
    }
}
else
{
    if (ds_grid_get(dg_cling, _I2 + 0, 0) || ds_grid_get(dg_cling, _I2 + 1, 0))
    {
        ds_grid_set(dg_cling, 0, 0, 1 << (ds_grid_get(dg_cling, _I2 + 1, 0) != 0));
    }
    if ((ds_grid_get(dg_cling, _I2 + 2, 0) && _direction & 4) || (ds_grid_get(dg_cling, _I2 + 3, 0) && _direction & 8))
    {
        ds_grid_set(dg_cling, 0, 0, _direction);
        vspd = 0;
        if (ds_grid_get(dg_cling, _I2 + 0, 0))
        {
            hspd = -spdBase & 255;
        }
        else
        {
            hspd = spdBase & 255;
        }
    }
}
ds_grid_set(dg_cling, 0, 1, ds_grid_get(dg_cling, 0, 0));
if (!ds_grid_get(dg_cling, 0, 0))
{
    Bubble_cling_update_4a();
}
