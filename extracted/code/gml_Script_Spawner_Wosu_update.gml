if (g.counter1 & 127 || g.view_at_rm_edge & 3 || instance_number(WosuA) >= 4)
{
    exit;
}
var _count = 0;
with (WosuA)
{
    _count += sign(state);
}
if (_count >= 4)
{
    exit;
}
var _RAND = rand();
var _YT = get_ground_y(g.rm_w_, GROUND_Y_BASE, -1, GROUND_Y);
with (enemy_spawn_1(96, 1))
{
    is_from_spawner = 1;
    set_xlyt(id, xl, _YT - hh - 8);
    if (_RAND & 2)
    {
        hspd = (20 * facing_dir) & 255;
    }
    else
    {
        hspd = (12 * facing_dir) & 255;
    }
}
