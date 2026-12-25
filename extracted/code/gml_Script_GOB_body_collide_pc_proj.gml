if (!react_proj)
{
    exit;
}
if (stun_timer)
{
    exit;
}
if (state != state_NORMAL)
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
var _BITS = _p.type_bits & (_p.BIT_BEM1 | _p.BIT_FIR1);
if (react_proj & _BITS)
{
    _can_push_back = !(cs & 96) || isVal(global.pc.behavior, global.pc.behavior_STAB_UP, global.pc.behavior_STAB_DOWN, global.pc.behavior_DAMAGE, global.pc.behavior_HOLD_ITEM1, global.pc.behavior_HOLD_ITEM2, global.pc.behavior_HOLD_ITEM3, global.pc.behavior_HOLD_ITEM4);
    if (!(cs & 96))
    {
        cs |= 64;
        damage_gob(id, ds_list_find_value(global.pc.dl_ATTACK_DAMAGE, f.level_atk), 1);
    }
}
if ((react_proj >> 8) & _BITS)
{
    _can_push_back = 1;
    _p.hspd = 0;
    _p.disintegrate_counter = 242;
    _p.state = _p.state_EXPLODE;
}
if (_can_push_back)
{
    set_go_hspd_pushbback(id, (12 * _p.facing_dir) & 255);
}
