if (!stun_timer && !ocsH1(id))
{
    state = 0;
    exit;
}
if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
var _carry = 0;
if (vspd < 128 && cs & 4)
{
    if (!has_landed)
    {
        facing_dir = dir_to_pc(id);
        solid_clip_correction(1);
    }
    has_landed = 1;
    hspd = (HSPD1 * facing_dir) & 255;
    vspd = 0;
}
else
{
    has_landed = 0;
    _carry = updateY();
}
if (!timer && byte((byte(yt) - byte(global.pc.yt)) + _carry) < 17)
{
    timer = 112;
    if (rand() < 128 && is_facing_pc(id))
    {
        with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver))
        {
            GO_depth_init(other.depth);
        }
    }
}
updateX();
GO_update_cs();
GOB_update_2();
