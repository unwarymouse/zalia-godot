if (counter < DEATH_FLASH_START_CUE)
{
    exit;
}
if (deathFlashTimer > 0)
{
    if (p.BackgroundFlash_setting == 1)
    {
        set_background_color(ds_grid_get(p.dg_color_seq, 0, g.counter1 & 3));
    }
    else
    {
        set_background_color(p.C_RED3);
    }
    with (global.pc)
    {
        var _PAD = 9;
        var _X = clamp(g.last_dist_from_view_x, viewXL() + _PAD, viewXR() - _PAD);
        var _Y = clamp(g.last_dist_from_view_y, viewYT() + _PAD, viewYB() - _PAD);
        if (pc_is_cucco())
        {
            draw_sprite_(617, 0, _X, _Y, -1, g.last_pc_xscale, 1, p.C_BLK1);
        }
        else if (pc_is_fairy())
        {
            draw_sprite_(fairy_sprite, 0, _X, _Y, -1, g.last_pc_xscale, 1, p.C_BLK1);
        }
        else
        {
            draw_pc_skin(_X, _Y, g.last_pc_xscale, 1, behavior_DAMAGE, 0, 1, 1, -1, p.C_BLK1);
        }
    }
    exit;
}
if (deathScreenEndTimer == DEATH_SCREEN_END_DUR)
{
    set_background_color(p.C_BLK1);
    exit;
}
