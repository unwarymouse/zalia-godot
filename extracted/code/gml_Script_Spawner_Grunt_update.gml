if (g.counter1 & 127)
{
    exit;
}
if (available_update_idx_gob(32) == -1)
{
    exit;
}
var _count = 0;
with (MoblB)
{
    _count += sign(state);
}
if (_count >= 6)
{
    exit;
}
with (enemy_spawn_2(69, 1))
{
    is_from_spawner = 1;
    if (g.view_at_rm_edge & 3 & dir8b(x > viewXC()))
    {
        var _X = viewXC() - (x - viewXC());
        set_xy(id, _X, y);
    }
    HP_IDX = 2;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    hspd = (16 * facing_dir) & 255;
    set_xy(id, x, viewYT() + 168);
}
