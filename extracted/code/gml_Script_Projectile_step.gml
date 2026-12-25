if (!state)
{
    exit;
}
GO_update_cam_vars();
switch (state)
{
    case state_NORMAL:
        if (!is_undefined(scr_update))
        {
            script_execute(scr_update);
        }
        break;
    case state_EXPLODE:
        if (disintegrate_counter < 128)
        {
            break;
        }
        can_draw_self = 1;
        disintegrate_counter = (disintegrate_counter + 1) & 255;
        scr_udp = undefined;
        Projectile_udd();
        if (isProjSprAdjFrame())
        {
            xScale = 1;
        }
        else
        {
            xScale = facing_dir;
        }
        yScale = 1;
        if (disintegrate_counter & 8)
        {
            sprite = 362;
        }
        else
        {
            sprite = 361;
        }
        if (!disintegrate_counter)
        {
            state = 0;
        }
        break;
}
if (g.mod_destroy_go_on_death && !state)
{
    GO_destroy_1a();
}
