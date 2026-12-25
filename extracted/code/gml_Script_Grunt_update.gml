timer = 8;
if (stun_timer)
{
    GOB_update_2();
    exit;
}
GO_update_cs();
GOB_update_2();
if (!GOB_sword_collision_2a())
{
    GOB_sword_collision_1a();
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
if ((hspd < 128 && cs & 1) || (hspd & 128 && cs & 2))
{
    hspd = byte_negate(hspd);
    facing_dir = byte_dir(hspd);
    cs &= -4;
}
if (!(cs & 3))
{
    updateX();
}
updateY();
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
