if (TurnedIn_count)
{
    var _COUNT = ds_grid_width(dg_TurnedIn);
    for (var _i = 0; _i < _COUNT; _i++)
    {
        if (!ds_grid_get(dg_TurnedIn, _i, 0))
        {
            continue;
        }
        var _x = ds_grid_get(dg_TurnedIn, _i, 3);
        var _y = ds_grid_get(dg_TurnedIn, _i, 4);
        var _pi;
        if (ds_grid_get(dg_TurnedIn, _i, 2))
        {
            _pi = ds_grid_get(p.dg_PI_SEQ, 0, (ds_grid_get(dg_TurnedIn, _i, 2) >> 1) & 3);
        }
        else
        {
            _pi = global.PI_GUI2;
        }
        switch (ds_grid_get(dg_TurnedIn, _i, 1))
        {
            case 0:
                pal_swap_set(global.palette_image, _pi);
                draw_sprite_(108, 0, _x, _y, _pi);
                draw_sprite_(116, 0, _x, _y, _pi);
                pal_swap_reset();
                draw_sprite_(525, 0, _x - 1, _y + 3, -1, 2, 1, get_pal_color(p.pal_rm_new, _pi, "B"));
                break;
            case 1:
                pal_swap_set(global.palette_image, _pi);
                draw_sprite_(108, 0, _x, _y, _pi);
                draw_sprite_(12, 0, _x, _y + 2, _pi);
                pal_swap_reset();
                draw_sprite_(525, 0, _x - 1, _y + 1, -1, 2, 1, get_pal_color(p.pal_rm_new, _pi, "B"));
                break;
            case 2:
                pal_swap_set(global.palette_image, _pi);
                draw_sprite_(122, 0, _x, _y, _pi);
                draw_sprite_(124, 0, _x, _y, _pi);
                pal_swap_reset();
                break;
        }
    }
}
if (!can_draw_self)
{
    exit;
}
draw_sprite_(sprite, 0, drawX, drawY, palidx);
GO_draw_xy_point();
