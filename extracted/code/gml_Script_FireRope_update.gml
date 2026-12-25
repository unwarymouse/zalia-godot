if (spin_dir != 0)
{
    set_xy_len_ang(id, spawn_xl, spawn_yt, fireball_count << 3, angle);
    angle += (speed1 * -spin_dir);
    if (angle <= 0)
    {
        angle += 360;
    }
    else
    {
        angle %= 360;
    }
}
GO_update_cam_vars();
update_EF11();
cs &= -17;
if (state == state_NORMAL && GO_can_collide_this_frame(update_idx) && colliding_FireRope(id, global.pc.BodyHB_xl, global.pc.BodyHB_yt, global.pc.BodyHB_w, global.pc.BodyHB_h))
{
    cs |= 16;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
