if (!g.use_StabToCheat || !is_active)
{
    exit;
}
for (var i = 0; i < OPTION_CNT; i++)
{
    var _x = ds_grid_get(dg_hb, i, 0) + 2;
    var _y = ds_grid_get(dg_hb, i, 1) + 2;
    draw_sprite_(ds_list_find_value(dl_sprites, i), 0, _x, _y, ds_list_find_value(dl_pi, i));
    if (g.can_draw_hb)
    {
        draw_rect_(65280, _x - 2, _y - 2, ds_grid_get(dg_hb, i, 2), ds_grid_get(dg_hb, i, 3), 1, 1);
    }
    if (inRange(i, 10, 17))
    {
        _y -= 14;
        draw_sprite(ds_list_find_value(g.dl_rising_xp_spr, i - 9), 0, _x, _y);
    }
}
