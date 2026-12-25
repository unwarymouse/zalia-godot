update_body_hb_1a();
if (global.pc.SwordHB_collidable && global.pc.attack_bits & 15 && collide_pc_sword(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r))
{
    if (!(cs & 32))
    {
        cs |= 32;
        with (global.pc)
        {
            if (attack_bits & 3)
            {
                g.control1_timer = Pushback_DURATION;
                if ((xScale && !(cs & 2)) || (!xScale && !(cs & 1)))
                {
                    hspd = byte(12 * -xScale);
                }
            }
            else if (behavior == behavior_STAB_DOWN)
            {
                vspd = round(abs8b(vspd) * 1.4);
                vspd = clamp(vspd, 8, 12);
                vspd = byte(-vspd);
            }
            else if (attack_bits & 8)
            {
                vspd = 0;
            }
        }
        if ((Attack_id == Attack1_ID && BattleState != BattleState_Attack1_IDLE) || (Attack_id != Attack1_ID && global.pc.behavior == global.pc.behavior_STAB_DOWN))
        {
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
            aud_play_sound(get_audio_theme_track("_Stab"), 0, 0, 0.5);
            aud_play_sound(Audio.SND_STEP_1A);
        }
        else
        {
            stun_timer = STUN_DURATION1;
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            ds_grid_set_post(dg_AttackRounds, Attack_round - 1, 3, ds_grid_get(dg_AttackRounds, Attack_round - 1, 3) - 1);
            if (!ds_grid_get(dg_AttackRounds, Attack_round - 1, 3))
            {
                Attack_id = Attack1_ID;
                timer = 0;
                BattleState = BattleState_Attack1_INIT;
            }
        }
    }
}
else
{
    cs &= -33;
}
