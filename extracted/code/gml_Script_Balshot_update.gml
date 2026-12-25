if (Shoot_timer)
{
    Shoot_timer--;
}
else
{
    Shoot_timer = Shoot_cooldown;
}
if (!Shoot_timer && avail_uidx_goc(32) != -1)
{
    var _xl = x;
    _xl += (ww_ * facing_dir);
    _xl += ((projectile_w >> 1) * facing_dir);
    _xl += (1 * facing_dir);
    var _yt = y - (projectile_h >> 1);
    with (GOC1_create(_xl, _yt, facing_dir, projectile_obj, projectile_ver, id, projectile_pi))
    {
        is_from_spawner = 1;
        despawn_offscreen_hor = 0;
        hspd = (other.projectile_hspd * facing_dir) & 255;
        attack_level = other.projectile_attack_level;
    }
}
if (ocsHV2(id))
{
    GOB_body_collide_pc_sword();
}
if (hp <= 0)
{
    for (var _i = 0; _i < (ww >> 3); _i++)
    {
        for (var _j = 0; _j < (hh >> 3); _j++)
        {
            tile_change_1a(0, xl + (_i << 3), yt + (_j << 3), -1, 0, 0);
        }
    }
}
update_EF11();
