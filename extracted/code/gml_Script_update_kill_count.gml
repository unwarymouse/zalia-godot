if (!drop_bits)
{
    exit;
}
var _TYPE1 = g.DROP_JAR1 | g.DROP_BAG1;
var _TYPE2 = g.DROP_JAR2 | g.DROP_BAG3;
_TYPE1 = (drop_bits & _TYPE1) == _TYPE1;
_TYPE2 = (drop_bits & _TYPE2) == _TYPE2;
if (!_TYPE1 && !_TYPE2)
{
    exit;
}
if (_TYPE1)
{
    g.kill_count1++;
}
else if (_TYPE2)
{
    g.kill_count2++;
}
if (g.kill_count1 < g.KILL_COUNT1 && g.kill_count2 < g.KILL_COUNT2)
{
    exit;
}
var _C1 = 0;
if (_TYPE1)
{
    if (is_from_spawner || respawn_type == 1 || respawn_type == 4)
    {
        _C1 = 1;
        var _count = 0;
        with (Item)
        {
            if (state && IS_DROP)
            {
                if (is_ver(id, 191, 1) || is_ver(id, 190, 2))
                {
                    _count++;
                    if (_count >= 6)
                    {
                        exit;
                    }
                }
            }
        }
    }
}
if (_TYPE1)
{
    g.kill_count1 = 0;
    if (isVal(rand() & 7, 2) && !_C1)
    {
        drop_item_obj = 191;
        drop_item_ver = 1;
    }
    else
    {
        drop_item_obj = 190;
        drop_item_ver = 2;
    }
}
else if (_TYPE2)
{
    g.kill_count2 = 0;
    if (isVal(rand() & 7, 1, 3, 4, 6))
    {
        drop_item_obj = 191;
        drop_item_ver = 4;
    }
    else
    {
        drop_item_obj = 190;
        drop_item_ver = 1;
    }
}
