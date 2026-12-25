if (!collisionProjCS(0, 0))
{
    Projectile_update_3a(despawn_offscreen_hor);
}
else
{
    disintegrate_counter = 243;
    state = state_EXPLODE;
}
