if (spin_dir != 0)
{
    set_xy_len_ang(id, spawn_xl, spawn_yt, (chain_length << 3) + LEN_OFF, angle);
    angle += (speed1 * -spin_dir);
    angle = (angle + 360) % 360;
}
BodyHB_idx = BodyHB_IDX;
BodyHB_idx += (x >= global.pc.x);
BodyHB_idx += (y >= global.pc.y);
BodyHB_idx += (x >= global.pc.x && y >= global.pc.y);
GO_update_cam_vars();
if (GOB_is_out_of_bounds_y(id))
{
    GOB_despawn(id);
}
else
{
    update_EF11();
    if (ocsHV1(id))
    {
        GOB_update_2a();
    }
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
