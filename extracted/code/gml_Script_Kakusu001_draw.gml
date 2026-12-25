if (sub_state == SUB_STATE_CHLG_1A || sub_state == SUB_STATE_CHLG_1B)
{
    var _idx = 0;
    var _FIRST = ds_grid_width(dg_platform) - Platform_COUNT;
    for (var _i = _FIRST; _i < (Platform_COUNT + _FIRST); _i++)
    {
        _idx = _i;
        if (!ds_grid_get(dg_platform, _i, 0))
        {
            break;
        }
    }
    var _x = ds_grid_get(dg_platform, _idx, 1) << 3;
    var _y = ds_grid_get(dg_platform, _idx, 2) << 3;
    if (!rectInView(_x, _y, 16, 16))
    {
        exit;
    }
    Kakusu001_draw_1(_idx);
    depth = PLATFORM_DEPTH;
    draw_sprite_(525, 0, _x, _y, -1, 16, 16, background_colour);
    var _pi = PLATFORM_PI;
    if (rm_pal_qual_lit())
    {
        _pi += p.PI_LIT1;
    }
    else
    {
        _pi += p.PI_DRK1;
    }
    if (USE_SURF)
    {
        pal_swap_set(global.palette_image, _pi);
        draw_surface(ds_grid_get(dg_platform, _idx, SURF_IDX), _x, _y);
        pal_swap_reset();
    }
    else
    {
        draw_sprite_(ds_grid_get(dg_platform, _idx, SPR_IDX), 0, _x, _y, _pi);
    }
    exit;
}
depth = depth_def;
Kakusu_draw();
