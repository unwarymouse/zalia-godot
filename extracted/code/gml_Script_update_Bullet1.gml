if (collisionProjCS(0, 0) && ver != 2)
{
    disintegrate_counter = 244;
    state = state_EXPLODE;
}
else
{
    Projectile_update_1a(despawn_offscreen_hor);
}
