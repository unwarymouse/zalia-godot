if (g.mod_ShadowBoss_DrawWithFairy || !pc_is_fairy())
{
    can_draw_self = 1;
    draw_xoff = 0;
    draw_yoff = 0;
    update_draw_xy();
    GO_set_sprite(id, 533);
    behavior_at_udp = behavior;
    if ((g.boss_stun_timer >> 1) & 1)
    {
        palidx = global.PI_MOB_BLU;
    }
    else
    {
        palidx = palidx_def;
    }
    GO_update_cam_vars();
    PC_update_SwordHB_xy();
}
