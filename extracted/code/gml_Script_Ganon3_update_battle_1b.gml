if (stun_timer)
{
    exit;
}
update_body_hb_1a();
var _p = collide_pc_proj(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r);
if (!_p)
{
    cs &= -65;
    exit;
}
var _can_push_back = 0;
if (_p.type_bits & _p.BIT_BEM1)
{
    _can_push_back = 1;
    _p.hspd = 0;
    _p.disintegrate_counter = 242;
    _p.state = _p.state_EXPLODE;
}
if (_p.type_bits & (_p.BIT_BEM1 | _p.BIT_FIR1))
{
    _can_push_back = !(cs & 96) || isVal(global.pc.behavior, global.pc.behavior_STAB_UP, global.pc.behavior_STAB_DOWN, global.pc.behavior_DAMAGE, global.pc.behavior_HOLD_ITEM1, global.pc.behavior_HOLD_ITEM2, global.pc.behavior_HOLD_ITEM3, global.pc.behavior_HOLD_ITEM4);
    if (!(cs & 96))
    {
        cs |= 64;
    }
    if (_p.type_bits & _p.BIT_FIR1)
    {
        var _clm = clamp(_p.x, xl, xr - 1) - xl;
        _clm = _clm >> 3;
        var _row = clamp(_p.y, yt, yb - 1) - yt;
        _row = _row >> 3;
        var _clm0 = (_row * Slime_CLMS) + _clm;
        if (ds_grid_get(dg_fire, _clm0, 2) == 1)
        {
            Ganon3_Fire_update_1a(_clm0, _row);
        }
        _p.hspd = 0;
        _p.disintegrate_counter = 242;
        _p.state = _p.state_EXPLODE;
    }
}
if (_can_push_back)
{
    set_go_hspd_pushbback(id, (12 * _p.facing_dir) & 255);
}
