if (!is_undefined(colliding_elevator) && instance_exists(colliding_elevator))
{
    with (colliding_elevator)
    {
        Elevator_update_1();
    }
    exit;
}
var _cs4_COPY = cs & 4;
var _vspd_COPY = vspd;
var _ogr_COPY = ogr;
var _C1 = !HoldItem_timer && !g.EnterRoom_control_timer;
if (cs & 4)
{
    var _is_landing = 0;
    if (ogr && vspd < 128)
    {
        _is_landing = 1;
        landing_timer = LANDING_DURATION * (vspd >= TERMINAL_VELOCITY);
        ogr = 0;
        vspd = 0;
        attack_phase = 0;
        if (!is_undefined(cs_btm_inst) && instance_exists(cs_btm_inst) && cs_btm_inst.solid_type && cs_btm_inst.hspd)
        {
            var _HSPD = cs_btm_inst.hspd;
            _HSPD = max(abs8b(_HSPD) - 4, min(_HSPD, 4));
            _HSPD = (_HSPD * byte_dir(cs_btm_inst.hspd)) & 255;
            hspd += byte_negate(_HSPD);
            hspd &= 255;
            hspd = byte_to_int(hspd);
            hspd = clamp(hspd, -hspd_max, hspd_max);
            hspd &= 255;
            hspd_dir = byte_dir(hspd);
        }
    }
    if (_vspd_COPY < 128)
    {
        jump_tokens = 1;
        if (g.DoubleJump_state && f.items & 134217728)
        {
            jump_tokens++;
        }
        solid_clip_correction(_is_landing);
        if (_C1)
        {
            PC_set_jump(_is_landing);
        }
    }
}
else if (!ogr)
{
    ogr = 2;
    jump_tokens = 0;
    if (g.DoubleJump_state && f.items & 134217728)
    {
        jump_tokens++;
    }
}
else if (_C1)
{
    if (ogr == 2 || ogr == 1)
    {
        PC_set_jump(0);
    }
}
var _C2 = (_ogr_COPY && _vspd_COPY & 128) || ogr == 1 || !_cs4_COPY;
var _QUAL_DOWNTHRUST = Input.dHeld && f.skills & 1 && !(g.pc_lock & 64) && !Disguise_enabled && (!is_cucco || f.Cucco_skills & f.CuccoSkill_THRUST_D);
if (_C2)
{
    var _grav_add = GRAVITY2;
    if (Input.Jump_held && vspd & 128 && _C1)
    {
        _grav_add = GRAVITY1;
    }
    if (vspd & 128 && cs & 8)
    {
        if (vspd != 255)
        {
            vspd = 255;
            vspd_grav = 0;
        }
        vspd_grav += _grav_add;
        vspd += (vspd_grav > 255);
        vspd_grav &= 255;
        vspd &= 255;
    }
    else
    {
        var _term_vel = TERMINAL_VELOCITY;
        if (is_cucco)
        {
            _term_vel = 3;
        }
        if (is_cucco && vspd < 128)
        {
            _grav_add = GRAVITY1;
            if (stun_timer)
            {
            }
            if (Input.Jump_held && !stun_timer && !_QUAL_DOWNTHRUST && (!Disguise_enabled || global.Halloween1_enabled) && _C1 && !(g.pc_lock & 8))
            {
                Cucco_is_slowfalling = 1;
                if (vspd > 1 && vspd_prev > 1 && vspd_prev < 128)
                {
                    vspd = vspd_prev - 1;
                }
                else
                {
                    vspd = !vspd_prev;
                }
            }
            else
            {
                Cucco_counter2 = 17;
            }
        }
        if (is_cucco && !stun_timer && Input.Jump_released && Cucco_is_slowfalling_prev)
        {
            if (vspd_prev)
            {
                vspd = 0;
                vspd_grav = 256 - _grav_add;
            }
            else
            {
                vspd = 1;
                vspd_grav = 0;
            }
        }
        vspd_prev = vspd;
        if (!(g.pc_lock & 4))
        {
            updateY2(_grav_add, _term_vel);
        }
        if (y_change != 0 && vspd < 128)
        {
            if (!(g.view_lock & 12) && cam_yt_range())
            {
                updateCSPoints();
                if (csBtmColliding_1a())
                {
                    var _Y = y;
                    y_change += solid_clip_correction(1);
                    set_xy(id, x, _Y);
                }
            }
        }
    }
}
if (!ogr)
{
    drop_y = y;
}
if (_C1 && _C2)
{
    if (ogr != 2)
    {
        if (vspd & 128)
        {
            if (Input.Up_held && f.skills & 2 && !(g.pc_lock & 128) && !Disguise_enabled && (!is_cucco || f.Cucco_skills & f.CuccoSkill_THRUST_U))
            {
                PC_set_behavior(behavior_STAB_UP);
            }
            else
            {
                PC_set_behavior(behavior_CROUCH);
            }
        }
        else
        {
            PC_set_behavior(behavior_WALK3);
        }
    }
    if (_QUAL_DOWNTHRUST)
    {
        PC_set_behavior(behavior_STAB_DOWN);
    }
}
