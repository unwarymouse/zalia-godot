if (state != state_NORMAL)
{
    exit;
}
GO_update_cam_vars();
GO_update_cs();
update_EF11();
can_draw_self = 1;
update_body_hb_1a();
cs &= -17;
if (collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
{
    cs |= 16;
    global.pc.colliding_elevator = id;
}
