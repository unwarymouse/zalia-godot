if (g.counter1 & 127 || g.view_at_rm_edge & 3)
{
    exit;
}
switch (g.mod_Mau_SPAWN_FREQ)
{
    case 1:
        var _count1 = 0;
        var _count2 = 0;
        with (Enemy)
        {
            if (state != state_NORMAL)
            {
                continue;
            }
            if (is_ancestor(object_index, 76))
            {
                _count1++;
            }
            else
            {
                _count2++;
            }
        }
        var _LIMIT = max(3, 6 - (_count2 div 2));
        if (_LIMIT <= _count1)
        {
            exit;
        }
        break;
    case 2:
        var _count1 = 0;
        with (Mau_A)
        {
            _count1 += (state == state_NORMAL && ocsH1(id));
        }
        if (_count1 >= 3)
        {
            exit;
        }
        break;
}
with (enemy_spawn_1(76, 1))
{
    is_from_spawner = 1;
}
