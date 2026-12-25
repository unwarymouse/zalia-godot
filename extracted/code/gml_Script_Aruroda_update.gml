GO_update_cs();
Enemy_update_3();
if (!tmr_eye_open)
{
    update_EF11();
    update_body_hb_1a();
    GOB_shield_collision_1a();
}
if (tmr_eye_open)
{
    tmr_eye_open--;
}
if (tmr_tail_forward)
{
    tmr_tail_forward--;
}
if (pc_sword_collided_solid_body && !(f.items & 32768))
{
    exit;
}
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
GOB_update_1(cs & 4);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
if (!(g.counter1 & 63))
{
    facing_dir = dir_to_pc(id);
}
counter = (counter + 1) & 255;
hspd = 0;
Enemy_update_2();
if (!((ds_list_find_value(g.dl_RandomOG, 1 + update_idx) ^ 255) & 252))
{
    tmr_eye_open = DUR_EYE_OPEN;
}
if (!(ds_list_find_value(g.dl_RandomOG, 2 + update_idx) & 63))
{
    tmr_tail_forward = DUR_TAIL_FORWARD;
}
if (tmr_tail_forward == (DUR_TAIL_FORWARD - 8) && ocsH2(id) && avail_uidx_goc(32) != -1)
{
    GOC1_create(xl, yt, facing_dir, projectile, projectile_ver);
}
