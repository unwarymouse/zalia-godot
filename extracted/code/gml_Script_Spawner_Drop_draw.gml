if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
for (var _i = 0; _i < 4; _i++)
{
    draw_background_part(TILESET, ds_grid_get(dg_XY_TS, _i, 0), ds_grid_get(dg_XY_TS, _i, 1), 8, 8, ds_grid_get(dg_XY_RM, _i, 0), ds_grid_get(dg_XY_RM, _i, 1) + draw_yoff);
}
pal_swap_reset();
