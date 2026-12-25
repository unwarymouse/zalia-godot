if ((abs8b(vspd) & 127) >= vspd_MAX)
{
    vspd = byte(vspd_MAX * sign_(vspd < 128));
}
updateX();
updateY();
GO_update_cam_vars();
if (ocsHV1(id))
{
    Projectile_udd();
    Projectile_collision_2a();
    Projectile_collision_1a();
    exit;
}
if (argument0 || !ocsV1(id))
{
    state = 0;
}
