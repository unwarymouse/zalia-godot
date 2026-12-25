GameObjectB_step();
if (!state)
{
    exit;
}
if (state == state_EXPLODE && timer <= 1)
{
    state = ST_CTRL;
}
if (!state || state == ST_CTRL)
{
    g.view_lock &= ~g.view_lock_boss;
    g.view_lock |= g.view_lock_rm;
    g.view_lock_boss = 0;
    ViewCatchUp_init();
    switch (global.ViewCatchUp_VER)
    {
        default:
            g.pc_lock = 0;
            break;
        case 1:
            if (!global.ViewCatchUp_state)
            {
                g.pc_lock = 0;
            }
            break;
        case 2:
            if (!global.ViewCatchUp_state)
            {
                g.pc_lock = 0;
            }
            break;
    }
    Audio.can_play_mus_rm_body = 1;
    state = 0;
    if (g.mod_destroy_go_on_death && !state)
    {
        GO_destroy_1a();
    }
}
