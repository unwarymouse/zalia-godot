if (pending_death)
{
    Boss_update_end();
    if (state == state_EXPLODE)
    {
        with (Rebonack01A)
        {
            if (state)
            {
                state = state_NORMAL;
            }
        }
    }
    update_EF11();
    exit;
}
if (g.view_lock_boss)
{
    Boss_HPBar_udp();
}
update_EF11();
BodyHB_idx = BodyHB_IDX;
react_sword = REACT_SWORD;
react_proj = REACT_PROJ;
IronKnuckle_update_ShieldHB_idx();
if (GOB_shield_collision_1a())
{
    exit;
}
var _PAD = 2;
if (!wINwAll(xl + _PAD, ww - (_PAD << 1), arena_xl, arena_w))
{
    var _X = (arena_w >> 1) - (ww_ - _PAD);
    _X *= sign_(x > arena_x);
    _X = arena_x + _X;
    set_xy(id, _X, y);
}
attack_tokens = g.counter1 & 64;
IronKnuckle_update();
if (!ocs)
{
    GOB_update_2();
}
can_draw_self = 1;
Boss_update_5();
