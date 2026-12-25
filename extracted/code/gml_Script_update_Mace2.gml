if (counter)
{
    counter--;
}
if (!counter || counter & 128)
{
    facing_dir = -facing_dir;
    hspd = byte_negate(hspd);
    counter = 128;
    reverse_ctr++;
    if (reverse_ctr >= 2 && is_ancestor(source_object, 59))
    {
        state = 0;
        exit;
    }
}
Projectile_update_3a(despawn_offscreen_hor);
