if (ReactionAnim_timer)
{
    ReactionAnim_timer--;
}
updateX();
updateY();
GO_update_cs();
if (hspd)
{
    if (csRgt1X >= (XC_MAX + ww_))
    {
        cs |= 1;
    }
    if (csLft1X < (XC_MIN - ww_))
    {
        cs |= 2;
    }
}
if (vspd)
{
    if (csBtm1Y >= (YC_MAX + ww_))
    {
        cs |= 4;
    }
    if (csTop1Y < (YC_MIN - ww_))
    {
        cs |= 8;
    }
}
if (cs & 3 && hspd && hspd_dir == sign_(cs & 1))
{
    hspd_dir = -hspd_dir;
    hspd = (abs8b(hspd) * hspd_dir) & 255;
    facing_dir = hspd_dir;
}
if (cs & 12 && vspd && vspd_dir == sign_(cs & 4))
{
    vspd_dir = -vspd_dir;
    vspd = (abs8b(vspd) * vspd_dir) & 255;
}
var _PC_VSPD = global.pc.vspd;
if (!hspd && !(g.counter1 & 63))
{
    facing_dir = dir_to_pc_(id);
}
GO_update_cam_vars();
update_EF11();
update_body_hb_1a();
PC_update_sword_hb();
if (global.pc.SwordHB_collidable && collide_pc_sword(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r))
{
    cs |= 32;
}
switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        if (cs & 32)
        {
            var _reacted = 0;
            if (global.pc.behavior == global.pc.behavior_STAB_DOWN)
            {
                if (_PC_VSPD && _PC_VSPD < 128)
                {
                    var _HB_W = 8;
                    if (ver != 2 || global.pc.SwordHB_w < _HB_W || collideRect((global.pc.SwordHB_x + global.pc.SwordHB_w_) - (_HB_W >> 1), global.pc.SwordHB_y, _HB_W, global.pc.SwordHB_h, id))
                    {
                        if (ver == 2)
                        {
                            global.pc.vspd = 250;
                        }
                        else
                        {
                            BounceVelocity = round(abs8b(_PC_VSPD) * BounceVelocity_BASE);
                            if (pc_is_cucco())
                            {
                                BounceVelocity += 3;
                            }
                            BounceVelocity = -max(BounceVelocity_MIN, BounceVelocity);
                            BounceVelocity &= 255;
                            global.pc.vspd = BounceVelocity;
                        }
                        _reacted = 1;
                    }
                }
            }
            else if (global.pc.behavior == global.pc.behavior_STAB_UP)
            {
            }
            else if (isVal(global.pc.behavior, global.pc.behavior_STAB_STAND, global.pc.behavior_STAB_CROUCH))
            {
                g.control1_timer = global.pc.Pushback_DURATION;
                pushback_pc(x, hspd_PUSHBACK);
                _reacted = 1;
            }
            if (_reacted)
            {
                ReactionAnim_timer = ReactionAnim_DUR1;
                aud_play_sound(get_audio_theme_track("_ElevatorMove"));
                aud_play_sound(get_audio_theme_track("_Stab"));
                aud_play_sound(Audio.SND_STEP_1A);
                if (ver == 2)
                {
                    timer = 12;
                    sub_state = sub_state_COOLDOWN0;
                }
            }
        }
        break;
    case sub_state_COOLDOWN0:
        if (timer)
        {
            break;
        }
        timer = 128;
        sub_state = sub_state_COOLDOWN1;
        break;
    case sub_state_COOLDOWN1:
        if (timer)
        {
            break;
        }
        timer = 16;
        sub_state = sub_state_COOLDOWN2;
        break;
    case sub_state_COOLDOWN2:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_IDLE;
        break;
}
cs &= -33;
BounceVelocity = 0;
