if (NPC_update_1())
{
    exit;
}
facing_dir = hspd_dir_spawn;
NPC_update_2();
if (!is_undefined(dk_spawn) && string_pos("_PRIO", dk_spawn))
{
    if (abs(x - g.rm_w_) >= (g.rm_w_ + 32))
    {
        state = 0;
    }
}
else if (in_despawn_dist(id))
{
    state = 0;
}
update_EF11();
updateX();
