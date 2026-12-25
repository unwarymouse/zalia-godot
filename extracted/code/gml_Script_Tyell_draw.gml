if (!can_draw_self)
{
    exit;
}
if (anim_frame >= ds_grid_width(dg_anim))
{
    exit;
}
if (!ds_grid_get(dg_anim, anim_frame, 1))
{
    exit;
}
if (use_tiles)
{
    var _TS = ds_grid_get(dg_anim, anim_frame, 1);
    var _TSRC = ds_grid_get(dg_anim, anim_frame, 2);
    var _ts_x = 0;
    var _ts_y = 0;
    var _x = 0;
    var _y = 0;
    pal_swap_set(global.palette_image, palidx);
    for (var _i = 0; _i < 4; _i++)
    {
        _ts_x = ((_TSRC >> ((_i << 3) + 0)) & 15) << 3;
        _ts_y = ((_TSRC >> ((_i << 3) + 4)) & 15) << 3;
        _x = drawX - (!(_i & 1) << 3);
        _y = drawY - ((_i < 2) << 3);
        draw_background_part(_TS, _ts_x, _ts_y, 8, 8, _x, _y);
    }
    pal_swap_reset();
}
else
{
}
