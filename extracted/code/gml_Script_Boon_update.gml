if ((yt & 255) < 128 && !(g.counter1 & 31) && avail_uidx_goc(32) != -1)
{
    with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver))
    {
        hspd = 0;
        vspd = 0;
    }
}
facing_dir = byte_dir(hspd);
if (stun_timer)
{
    GOB_update_2();
    exit;
}
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
facing_dir = dir_to_pc(id);
var _RESET_Y = viewYT() - hh_;
if (!counter)
{
    set_xy(id, g.view_xl_og + rand() + 8, _RESET_Y);
    behavior = 0;
    counter = 1;
    timer = 32;
}
else
{
    if (!ocsHV2(id))
    {
        counter = 0;
    }
    if (!timer)
    {
        var _RAND = rand();
        timer = (_RAND & 15) | 8;
        behavior = _RAND & 3;
    }
    if (yt >= (GROUND_Y - 32) || yt >= (viewYB() - 48) || yt <= (_RESET_Y + 80))
    {
        if (hp)
        {
            timer = 0;
        }
        vspd = VSPD;
        updateY();
    }
    else if (behavior & 2)
    {
        hspd = (HSPD * sign_(behavior & 1)) & 255;
        updateX();
    }
    else
    {
        vspd = (VSPD * -sign_(behavior & 1)) & 255;
        updateY();
    }
}
