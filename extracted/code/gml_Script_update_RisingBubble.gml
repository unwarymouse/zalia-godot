if (ver == 2 && collisionProjCS(0, 0))
{
    disintegrate_counter = 243;
    state = state_EXPLODE;
    exit;
}
counter = (counter + 1) & 255;
if (counter & 16)
{
    hspd = -hspd_base & 255;
}
else
{
    hspd = hspd_base & 255;
}
Projectile_update_1a(despawn_offscreen_hor);
