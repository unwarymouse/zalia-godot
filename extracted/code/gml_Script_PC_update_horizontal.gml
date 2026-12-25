var _C0 = g.mod_StabFrenzy && StabFrenzy_charge_counter > 128 && Input.Attack_held;
var _HSPD_MAX = hspd_max >> _C0;
var _HSPD = byte_to_int(hspd);
if (ogr || !attack_phase || g.control1_timer || _C0)
{
    var _C1 = is_cucco && abs8b(hspd) <= hspd_max && Input.dHeld;
    if (!(g.pc_lock & 1) && Input.hHeld && (!Input.dHeld || _C1) && (!_C0 || attack_phase == 2))
    {
        var _HELD_DIR = bit_dir(Input.hHeld);
        var _C2 = _HELD_DIR != hspd_dir;
        var _hspd_maxL = -_HSPD_MAX;
        var _hspd_maxR = _HSPD_MAX;
        _hspd_maxL = min(_HSPD, _hspd_maxL);
        _hspd_maxR = max(_HSPD, _hspd_maxR);
        var _amount = 1;
        if (abs(_HSPD) > _HSPD_MAX && (!ogr || _C2))
        {
            if (!ogr)
            {
                hyper_hspd_friction += (_amount / 2);
            }
            if (_C2)
            {
                hyper_hspd_friction += _amount;
            }
            _amount = floor(hyper_hspd_friction);
            _amount *= -hspd_dir;
            hyper_hspd_friction = frac(hyper_hspd_friction);
        }
        else
        {
            _amount += _C2;
            _amount *= _HELD_DIR;
        }
        hspd = clamp(_HSPD + _amount, _hspd_maxL, _hspd_maxR);
        hspd &= 255;
        hspd_impel = _HELD_DIR;
    }
    else if (!ogr && hspd)
    {
        hspd += -hspd_dir;
        hspd &= 255;
    }
    if (!(cs & 3))
    {
        PC_update_1b();
    }
    PC_update_walk();
    if (Input.dHeld && !ogr && cs & 4)
    {
        PC_set_behavior(behavior_CROUCH);
    }
}
if (abs(_HSPD) <= _HSPD_MAX)
{
    hyper_hspd_friction = 0;
}
