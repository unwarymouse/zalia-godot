if (!hp || hp < (ds_list_find_value(g.dl_HP, HP_IDX) - 8))
{
    state = 0;
    BossBot_update_2();
    exit;
}
var _carry = 0;
if (!behavior)
{
    facing_dir = dir_to_pc(id);
    _carry = DC91_carry(id);
}
var _ATTACK_DIST = ATK_DIST;
if ((abs(y - global.pc.y) - (hh_ + global.pc.hh_)) < 24)
{
    _ATTACK_DIST += 8;
}
var _IN_DIST = (abs(x - global.pc.x) + _carry) < _ATTACK_DIST;
if (!behavior && _IN_DIST)
{
    behavior = 1;
}
if (behavior || _IN_DIST)
{
    if (cs & 4)
    {
        solid_clip_correction(vspd && vspd < 128);
        vspd = 0;
    }
    BossBot_update_1();
}
