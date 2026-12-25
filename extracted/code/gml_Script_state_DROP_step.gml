with (argument0)
{
    can_draw_self = 0;
    if (timer)
    {
        if (timer <= g.XP_RISE_DURATION)
        {
            xp_can_draw = xp;
            set_xy(id, x, y - (g.counter1 & 1));
        }
    }
    else if (xp && !drop_item_obj)
    {
        var _XP = xp;
        _XP += (xp == 300 && is_ancestor(object_index, 30));
        f.xpPending += _XP;
        f.xpPending &= 65535;
        xp = max(0, xp - _XP);
    }
}
