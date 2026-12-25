if (!Input.Jump_pressed || !jump_tokens || g.pc_lock & 4 || g.pc_lock & 2)
{
    exit;
}
var _case = 0;
if (g.spells_active & 2)
{
    _case = 2;
}
if (!(cs & 4) && ogr == 1)
{
    _case = 0;
}
var _CARRY = argument0;
if (g.mod_PCJumpDirBalancing)
{
    if ((abs8b(hspd) + _CARRY) >= HSPD_JUMP_HIGH)
    {
        _case++;
    }
}
else if (byte(hspd + _CARRY + HSPD_JUMP_HIGH) >= (HSPD_JUMP_HIGH << 1))
{
    _case++;
}
switch (_case)
{
    case 0:
        vspd = VSPD_JUMP1;
        vspd_grav = GRAVITY_JUMP1;
        break;
    case 1:
        vspd = VSPD_JUMP1;
        vspd_grav = GRAVITY_JUMP1_RUN;
        break;
    case 2:
        vspd = VSPD_JUMP2;
        vspd_grav = GRAVITY_JUMP2;
        break;
    case 3:
        vspd = VSPD_JUMP2;
        vspd_grav = GRAVITY_JUMP2_RUN;
        break;
}
if (!is_undefined(cs_btm_inst) && instance_exists(cs_btm_inst) && cs_btm_inst.solid_type && cs_btm_inst.hspd)
{
    var _hspd = cs_btm_inst.hspd;
    _hspd = max(abs8b(_hspd) - 4, min(_hspd, 4));
    _hspd = (_hspd * byte_dir(cs_btm_inst.hspd)) & 255;
    hspd += _hspd;
    hspd &= 255;
    hspd = byte_to_int(hspd);
    hspd = clamp(hspd, -hspd_max, hspd_max);
    hspd &= 255;
    hspd_dir = byte_dir(hspd);
}
attack_phase = 0;
landing_timer = 0;
Cucco_counter2 = 17;
if (!ogr)
{
    if (Input.Attack_held)
    {
        StabFrenzy_charge_counter = 128;
    }
    else
    {
        StabFrenzy_charge_counter = 0;
    }
}
jump_tokens--;
ogr = 1;
