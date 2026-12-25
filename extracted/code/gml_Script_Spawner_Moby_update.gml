if (g.counter1 & 127)
{
    exit;
}
if (available_update_idx_gob(32) == -1)
{
    exit;
}
var _count = 0;
with (MobyA)
{
    _count += sign(state);
}
if (_count >= 6)
{
    exit;
}
with (enemy_spawn_2(81, 1))
{
    is_from_spawner = 1;
    if (instance_exists(PlatformRaft) && PlatformRaft.hspd && !(g.view_lock & 3) && viewXL() > 0 && viewXR() < g.rm_w)
    {
        var _DIFF;
        if (facing_dir == PlatformRaft.hspd_dir)
        {
            _DIFF = 80 * facing_dir;
        }
        else
        {
            _DIFF = 80 * -facing_dir;
        }
        set_xy(id, x + _DIFF, y);
    }
}
