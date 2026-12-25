if (!Boss_update_1())
{
    update_EF11();
    g.go_mgr.update_idx = g.go_mgr.UPDATE_COUNT;
    exit;
}
if (start_timer)
{
    start_timer--;
    exit;
}
else
{
    react_thunder = REACT_THUNDER;
}
GO_update_cam_vars();
cs &= 240;
if (hp < HP)
{
    update_body_hb_1a();
    if (borderInRect(8, BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, viewXL(), viewYT(), viewW(), viewH()))
    {
        if (global.pc.behavior != global.pc.behavior_STAB_DOWN && global.pc.behavior != global.pc.behavior_STAB_UP)
        {
            GOB_body_collide_pc_proj();
            GOB_body_collide_pc_sword();
        }
        if (!pc_sword_collided_solid_body)
        {
            GOB_body_collide_pc_body_1a();
        }
    }
}
Boss_update_5();
update_EF11();
Boss_HPBar_udp();
if (!pending_death)
{
    Boss_Roar_update();
}
var _TIMING = 31 >> (hp < hp_CUE1);
if (!(g.counter1 & _TIMING) && avail_uidx_goc(32) != -1)
{
    with (GOC1_create(xl + 12, yt, facing_dir, projectile, projectile_ver))
    {
        hspd = 2 << (ds_list_find_value(g.dl_RandomOG, 2) & 3);
        if (ds_list_find_value(g.dl_RandomOG, 2) & 4)
        {
            hspd = -hspd & 255;
        }
        vspd = 240;
        GO_depth_init(other.depth - 1);
    }
}
updateX();
updateY();
if (!(g.counter1 & 3))
{
    if (abs8b(vspd) == 16)
    {
        counter = (counter + 1) & 255;
    }
    if (counter & 1)
    {
        vspd = (vspd + 1) & 255;
    }
    else
    {
        vspd = (vspd - 1) & 255;
    }
}
if (!(g.counter1 & 31))
{
    facing_dir = dir_to_pc(id);
    hspd = (16 * facing_dir) & 255;
}
