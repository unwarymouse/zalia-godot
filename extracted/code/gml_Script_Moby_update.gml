if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (yt >= global.pc.yt)
{
    hspd = (32 * facing_dir) & 255;
    vspd = 0;
}
updateY();
updateX();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
