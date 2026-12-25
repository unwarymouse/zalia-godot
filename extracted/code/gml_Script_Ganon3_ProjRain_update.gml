if (ProjRain_cooldown)
{
    ProjRain_cooldown--;
}
if (ProjRain_timer)
{
    ProjRain_timer--;
}
var _avail = "";
var _i = ProjRain_MAX - 1;
while (_i >= 0)
{
    if (ds_grid_get(dg_ProjRain, _i, 4) == 1)
    {
        ds_grid_set(dg_ProjRain, _i, 0, ds_grid_get(dg_ProjRain, _i, 0) + ds_grid_get(dg_ProjRain, _i, 2));
        ds_grid_set(dg_ProjRain, _i, 1, ds_grid_get(dg_ProjRain, _i, 1) + ds_grid_get(dg_ProjRain, _i, 3));
        if (rectInView(ds_grid_get(dg_ProjRain, _i, 0) - 8, ds_grid_get(dg_ProjRain, _i, 1) - 8, 16, 16))
        {
            if (hp)
            {
                Ganon3_ProjRain_update_1a(_i);
            }
        }
        else
        {
            ds_grid_set(dg_ProjRain, _i, 4, 0);
        }
    }
    else if (ds_grid_get(dg_ProjRain, _i, 4) == 2)
    {
        if (ds_grid_get(dg_ProjRain, _i, 5))
        {
            ds_grid_set_post(dg_ProjRain, _i, 5, ds_grid_get(dg_ProjRain, _i, 5) - 1);
        }
        if (!ds_grid_get(dg_ProjRain, _i, 5))
        {
            ds_grid_set(dg_ProjRain, _i, 4, 0);
        }
    }
    if (!ds_grid_get(dg_ProjRain, _i, 4))
    {
        _avail += hex_str(_i);
    }
    _i--;
}
if (!ProjRain_timer || p.Flash_Bgr_timer2 > 1)
{
    exit;
}
var _TIME = ProjRain_timer;
var _DUR1 = ProjRain_DURATION1;
var _DUR2 = 20;
var _DUR3 = _DUR2 + (_DUR2 div 3);
if (_TIME > (_DUR1 - _DUR2))
{
    global.BackgroundColor_scene = COLOR1;
}
else if (_TIME > (_DUR1 - _DUR3))
{
    global.BackgroundColor_scene = COLOR2;
}
else
{
    global.BackgroundColor_scene = COLOR0;
}
if (!(g.counter1 & 15) && hp && string_length(_avail))
{
    _i = string_length(_avail) >> 1;
    _i = irandom(_i - 1);
    _i = string_copy(_avail, (_i << 1) + 1, 2);
    _i = str_hex(_i);
    ds_grid_set(dg_ProjRain, _i, 4, 1);
    var _OFF = GROUND_Y - 96 - (viewYT() - 8);
    var _DIST = viewW() + 16;
    var _VAL = irandom(_DIST - 1);
    ds_grid_set(dg_ProjRain, _i, 0, viewXL() + _OFF + _VAL);
    ds_grid_set(dg_ProjRain, _i, 0, min(ds_grid_get(dg_ProjRain, _i, 0), viewXR() + 4));
    ds_grid_set(dg_ProjRain, _i, 1, viewYT() - 4);
    ds_grid_set(dg_ProjRain, _i, 1, ds_grid_get(dg_ProjRain, _i, 1) + max(0, _VAL - (_DIST - _OFF)));
    ds_grid_set(dg_ProjRain, _i, 2, -(1 + irandom(1)));
    ds_grid_set(dg_ProjRain, _i, 3, 1 + irandom(1));
}
